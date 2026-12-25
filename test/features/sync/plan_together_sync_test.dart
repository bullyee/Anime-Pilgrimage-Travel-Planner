import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/core/database/database.dart';
import 'package:trip_planner/features/sync/services/drive_cleanup_journal.dart';
import 'package:trip_planner/features/sync/services/firestore_sync_v2_service.dart';
import 'package:trip_planner/features/sync/services/sync_engine_service_v2.dart';
import 'package:trip_planner/features/trip/models/trip_photo.dart';
import 'package:trip_planner/features/trip/repositories/trip_repository.dart';

import 'sync_engine_v2_test.dart' show FakeFirestoreSyncV2Service;

class _DeferredPhotosFakeCloud extends FakeFirestoreSyncV2Service {
  @override
  Stream<TripPhotosSnapshot> watchTripPhotosSnapshot(String tripId) =>
      photoSnapshotControllers.putIfAbsent(tripId, () => StreamController.broadcast()).stream;
}

class _PausingDriveCleanupJournal extends InMemoryDriveCleanupJournal {
  Completer<void>? readStarted;
  Completer<void>? releaseRead;

  @override
  Future<DriveCleanupState> read() async {
    final started = readStarted;
    final gate = releaseRead;
    if (started != null && !started.isCompleted) {
      started.complete();
    }
    if (gate != null) {
      await gate.future;
    }
    return super.read();
  }
}

class _CountingQueryInterceptor extends QueryInterceptor {
  int selects = 0;
  int inserts = 0;
  int updates = 0;
  int deletes = 0;
  int batched = 0;

  int get totalCalls => selects + inserts + updates + deletes + batched;

  void reset() {
    selects = 0;
    inserts = 0;
    updates = 0;
    deletes = 0;
    batched = 0;
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(QueryExecutor executor, String statement, List<Object?> args) {
    selects++;
    return super.runSelect(executor, statement, args);
  }

  @override
  Future<int> runInsert(QueryExecutor executor, String statement, List<Object?> args) {
    inserts++;
    return super.runInsert(executor, statement, args);
  }

  @override
  Future<int> runUpdate(QueryExecutor executor, String statement, List<Object?> args) {
    updates++;
    return super.runUpdate(executor, statement, args);
  }

  @override
  Future<int> runDelete(QueryExecutor executor, String statement, List<Object?> args) {
    deletes++;
    return super.runDelete(executor, statement, args);
  }

  @override
  Future<void> runBatched(QueryExecutor executor, BatchedStatements statements) {
    batched++;
    return super.runBatched(executor, statements);
  }
}

/// The cloud half of v0.4.0's trash and activity log: tombstones get a TTL,
/// activity entries go up with their change and come down from others, and a
/// device that missed a purged tombstone hides the row anyway.
void main() {
  late AppDatabase db;
  late FakeFirestoreSyncV2Service cloud;
  late SyncEngineServiceV2 engine;
  const me = 'user_alice';

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    cloud = FakeFirestoreSyncV2Service();
    engine = SyncEngineServiceV2(localDb: db, firestoreSync: cloud, currentUserId: me);
  });

  tearDown(() async {
    engine.stopSync();
    await db.close();
  });

  Future<void> settle([int ms = 600]) => Future.delayed(Duration(milliseconds: ms));

  Future<void> sharedTrip(String id, {String owner = me, int syncStatus = 0}) async {
    await db.into(db.trips).insert(TripsCompanion.insert(
          id: id,
          title: 'Uji',
          ownerId: owner,
          sharing: const Value('group'),
          dayCount: const Value(2),
          updatedAt: Value(DateTime.now()),
          syncStatus: Value(syncStatus),
        ));
  }

  Future<void> stop(String id, String tripId, {required DateTime updatedAt, int syncStatus = 0, DateTime? deletedAt}) async {
    await db.into(db.stops).insert(StopsCompanion.insert(
          id: id,
          tripId: tripId,
          placeKey: 'anitabi:$id',
          name: 'Stop $id',
          lat: 34.9,
          lng: 135.8,
          addedBy: me,
          updatedAt: Value(updatedAt),
          updatedBy: const Value('user_bob'),
          deletedAt: Value(deletedAt),
          syncStatus: Value(syncStatus),
        ));
  }

  group('tombstone TTL', () {
    test('a live row has no expireAt, a deleted one expires 30 days from the push', () {
      final now = DateTime(2026, 11, 16, 12);
      expect(FirestoreSyncV2Service.tombstoneExpiry(null, now: now), isNull);
      final expiry = FirestoreSyncV2Service.tombstoneExpiry(DateTime(2026, 11, 1), now: now)!;
      expect(expiry, isA<Timestamp>());
      expect(expiry.toDate(), now.add(const Duration(days: 30)));
    });
  });

  group('activity entries', () {
    test('go up in the same push as the change, then count as synced', () async {
      await sharedTrip('t1');
      await stop('s1', 't1', updatedAt: DateTime.now());
      cloud.trips['t1'] = {'id': 't1'};
      engine.startSync();

      await DriftTripRepository(db, null, me).deleteStop('s1');
      await settle(1500);

      final pushed = cloud.tripActivity['t1']!.values.toList();
      expect(pushed, hasLength(1));
      expect(pushed.single['summary'], 'removed Stop s1');
      expect(pushed.single['actorId'], me);
      expect(cloud.tripStops['t1']!['s1']!['deletedAt'], isNotNull);

      final local = await db.select(db.tripActivities).getSingle();
      expect(local.syncStatus, 0);
    });

    test('an entry merged while its push is in flight goes up again under a new id', () async {
      await sharedTrip('t1');
      await stop('s1', 't1', updatedAt: DateTime.now());
      cloud.trips['t1'] = {'id': 't1'};
      final repo = DriftTripRepository(db, null, me);
      var editedMidFlight = false;
      cloud.onBeforeCommit = () async {
        if (editedMidFlight) return;
        editedMidFlight = true;
        await repo.updateStop(const StopsCompanion(id: Value('s1'), note: Value('Meet here')));
      };
      engine.startSync();

      await repo.updateStop(const StopsCompanion(id: Value('s1'), note: Value('Meet')));
      await settle(2000);

      // The log is append-only in Firestore: the merged entry is a second
      // document, never a rewrite of the first.
      final pushed = cloud.tripActivity['t1']!;
      expect(pushed, hasLength(2));
      final local = await db.select(db.tripActivities).getSingle();
      expect(local.syncStatus, 0);
      expect(pushed.keys, contains(local.id));
    });

    test("only the signed-in user's entries go up", () async {
      await sharedTrip('t1');
      await stop('s1', 't1', updatedAt: DateTime.now());
      cloud.trips['t1'] = {'id': 't1'};
      // Left behind by another account on this device.
      await db.into(db.tripActivities).insert(TripActivitiesCompanion.insert(
            id: 'theirs',
            tripId: 't1',
            actorId: 'user_bob',
            action: 'add_stop',
            entityType: 'stop',
            entityId: 's9',
            summary: 'added Kosei',
            createdAt: DateTime.now(),
            syncStatus: const Value(1),
          ));
      engine.startSync();

      await DriftTripRepository(db, null, me).deleteStop('s1');
      await settle(1500);

      expect(cloud.tripActivity['t1']!.values.map((e) => e['actorId']), [me]);
      final theirs = await (db.select(db.tripActivities)..where((a) => a.id.equals('theirs'))).getSingle();
      expect(theirs.syncStatus, 1);
    });

    test("other members' entries come down into the local log; old ones are skipped", () async {
      await sharedTrip('t1', owner: 'user_bob');
      engine.startSync();
      cloud.emitUserTrips([
        {'id': 't1', 'title': 'Uji', 'ownerId': 'user_bob', 'sharing': 'group', 'dayCount': 2, 'updatedAt': DateTime.now()},
      ]);
      await settle(200);

      cloud.emitActivity('t1', [
        {
          'id': 'a1',
          'tripId': 't1',
          'actorId': 'user_bob',
          'action': 'move_stop',
          'entityType': 'stop',
          'entityId': 's1',
          'summary': 'moved Uji Bridge to Day 2',
          'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 1))),
        },
        {
          'id': 'a_old',
          'tripId': 't1',
          'actorId': 'user_bob',
          'action': 'add_stop',
          'entityType': 'stop',
          'entityId': 's2',
          'summary': 'added Daikichiyama',
          'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 40))),
        },
      ]);
      await settle(200);

      final rows = await db.select(db.tripActivities).get();
      expect(rows.map((r) => r.id), ['a1']);
      expect(rows.single.summary, 'moved Uji Bridge to Day 2');
      expect(rows.single.syncStatus, 0);
    });
  });

  group('a trip arriving', () {
    Map<String, dynamic> tripDoc() =>
        {'id': 't1', 'title': 'Uji', 'ownerId': 'user_bob', 'sharing': 'group', 'dayCount': 2, 'updatedAt': DateTime.now()};
    Map<String, dynamic> stopDoc(String id) => {
          'id': id,
          'tripId': 't1',
          'placeKey': 'anitabi:$id',
          'name': 'Stop $id',
          'lat': 34.9,
          'lng': 135.8,
          'addedBy': 'user_bob',
          'updatedAt': DateTime.now(),
        };

    test('a just-joined trip is arriving until the server sent its days, stops and schedule', () async {
      await sharedTrip('t1', owner: 'user_bob');
      final changes = <bool>[];
      final sub = engine.arrivingStream.listen((trips) => changes.add(trips.contains('t1')));
      engine.startSync();
      cloud.emitUserTrips([tripDoc()]);
      await settle(200);
      expect(engine.isTripArriving('t1'), isTrue);

      // The cache says nothing about what the server has.
      cloud.emitDays('t1', RemoteDocList(const [], isFromCache: true));
      cloud.emitDays('t1', RemoteDocList(const [], isFromCache: false));
      cloud.emitStops('t1', RemoteDocList([stopDoc('s1'), stopDoc('s2'), stopDoc('s3')], isFromCache: false));
      await settle(200);
      expect(engine.isTripArriving('t1'), isTrue);
      expect(await db.select(db.stops).get(), hasLength(3));

      cloud.emitScheduleItems('t1', RemoteDocList(const [], isFromCache: false));
      await settle(200);
      expect(engine.isTripArriving('t1'), isFalse);
      expect(changes, [true, false]);
      await sub.cancel();
    });

    test("a trip whose days are already here isn't arriving", () async {
      await sharedTrip('t1', owner: 'user_bob');
      await db.into(db.tripDays).insert(TripDaysCompanion.insert(id: 'd1', tripId: 't1', sortKey: 'a0'));
      engine.startSync();
      cloud.emitUserTrips([tripDoc()]);
      await settle(200);
      expect(engine.isTripArriving('t1'), isFalse);
    });

    test('schedule items that come before their days and stops land once those do', () async {
      await sharedTrip('t1', owner: 'user_bob');
      engine.startSync();
      cloud.emitUserTrips([tripDoc()]);
      await settle(200);

      final now = DateTime.now();
      cloud.emitScheduleItems('t1', RemoteDocList([
        for (var i = 0; i < 3; i++)
          {'id': 'i$i', 'tripId': 't1', 'dayId': 'd1', 'stopId': 's$i', 'sortKey': 'a$i', 'updatedAt': now},
      ], isFromCache: false));
      await settle(200);
      expect(await db.select(db.scheduleItems).get(), isEmpty);

      cloud.emitDays('t1', RemoteDocList([
        {'id': 'd1', 'tripId': 't1', 'sortKey': 'a0', 'updatedAt': now},
      ], isFromCache: false));
      cloud.emitStops('t1', RemoteDocList([for (var i = 0; i < 3; i++) stopDoc('s$i')], isFromCache: false));
      await settle(300);

      // No new trip snapshot came; each stop that landed let its items in.
      expect((await db.select(db.scheduleItems).get()).map((i) => i.id).toSet(), {'i0', 'i1', 'i2'});
      expect(engine.isTripArriving('t1'), isFalse);
    });

    test('on the web, a trip already here is checked against the server too', () async {
      await sharedTrip('t1', owner: 'user_bob');
      await db.into(db.tripDays).insert(TripDaysCompanion.insert(id: 'd1', tripId: 't1', sortKey: 'a0'));
      engine.stopSync();
      engine = SyncEngineServiceV2(localDb: db, firestoreSync: cloud, currentUserId: me, confirmEveryTrip: true);
      engine.startSync();
      cloud.emitUserTrips([tripDoc()]);
      await settle(200);
      expect(engine.isTripArriving('t1'), isTrue);

      cloud.emitDays('t1', RemoteDocList(const [], isFromCache: false));
      cloud.emitStops('t1', RemoteDocList(const [], isFromCache: false));
      cloud.emitScheduleItems('t1', RemoteDocList(const [], isFromCache: false));
      await settle(300);
      expect(engine.isTripArriving('t1'), isFalse);
    });

    test("a snapshot's stops land together", () async {
      await sharedTrip('t1', owner: 'user_bob');
      engine.startSync();
      cloud.emitUserTrips([tripDoc()]);
      await settle(200);

      final counts = <int>[];
      final sub = (db.select(db.stops)..where((s) => s.tripId.equals('t1'))).watch().listen((rows) => counts.add(rows.length));
      await settle(50);
      cloud.emitStops('t1', RemoteDocList([for (var i = 0; i < 5; i++) stopDoc('s$i')], isFromCache: false));
      await settle(300);
      expect(counts, [0, 5]);
      await sub.cancel();
    });
  });

  group("tombstones in someone else's name", () {
    test('a deleted row waiting on this device goes up in its user\'s name; others are left alone', () async {
      await sharedTrip('t1');
      final now = DateTime.now();
      // Deleted before the trip was shared (or by an older build): someone
      // else's updatedBy, so the rules would refuse its expireAt.
      await stop('waiting', 't1', updatedAt: now, syncStatus: 1, deletedAt: now);
      // Bob's own deletion, already in the cloud.
      await stop('bobs', 't1', updatedAt: now, deletedAt: now);
      // A live row Bob edited, waiting to go up: not a tombstone.
      await stop('live', 't1', updatedAt: now, syncStatus: 1);
      cloud.trips['t1'] = {'id': 't1'};
      engine.startSync();
      await settle(1500);

      expect(cloud.tripStops['t1']!['waiting']!['updatedBy'], me);
      expect(cloud.tripStops['t1']!['live']!['updatedBy'], 'user_bob');
      final rows = {for (final r in await db.select(db.stops).get()) r.id: r};
      expect(rows['waiting']!.updatedBy, me);
      expect(rows['waiting']!.syncStatus, 0);
      expect(rows['bobs']!.updatedBy, 'user_bob');
      expect(rows['live']!.updatedBy, 'user_bob');
    });
  });

  group('an entry the rules refuse', () {
    test("doesn't hold the trip back: the changes and the other entries go up, it stays on this phone", () async {
      await sharedTrip('t1');
      await stop('s1', 't1', updatedAt: DateTime.now());
      await stop('s2', 't1', updatedAt: DateTime.now());
      cloud.trips['t1'] = {'id': 't1'};
      final repo = DriftTripRepository(db, null, me);
      await repo.deleteStop('s1');
      await repo.deleteStop('s2');
      final entries = await db.select(db.tripActivities).get();
      expect(entries, hasLength(2));
      final refused = entries.first.id;
      cloud.refusedActivityIds.add(refused);

      engine.startSync();
      await settle(1500);

      expect(cloud.tripStops['t1']!['s1']!['deletedAt'], isNotNull);
      expect(cloud.tripStops['t1']!['s2']!['deletedAt'], isNotNull);
      expect(cloud.tripActivity['t1']!.keys, [entries.last.id]);
      final local = await db.select(db.tripActivities).get();
      expect(local.map((a) => a.syncStatus), everyElement(0));
      expect(local.map((a) => a.id), containsAll([refused, entries.last.id]));
      expect(engine.getTripSyncStatus('t1'), TripSyncStatus.synced);
    });

    test('transient unauthenticated error during per-entry activity fallback stays retryable instead of being dropped',
        () async {
      await sharedTrip('t1');
      await stop('s1', 't1', updatedAt: DateTime.now());
      await stop('s2', 't1', updatedAt: DateTime.now());
      cloud.trips['t1'] = {'id': 't1'};
      final repo = DriftTripRepository(db, null, me);
      await repo.deleteStop('s1');
      await repo.deleteStop('s2');
      final entries = await db.select(db.tripActivities).get();
      expect(entries, hasLength(2));
      final refused = entries.first.id;
      final valid = entries.last.id;
      cloud.refusedActivityIds.add(refused);

      var transientThrown = false;
      cloud.onBeforeCommit = () async {
        // Attempt 1: combined batch fails on refused. Attempt 2: changeOps alone.
        // Attempt 3: refused single fails. Attempt 4: valid single hits transient unauthenticated.
        if (!transientThrown && cloud.commitAttemptCount == 4) {
          transientThrown = true;
          throw Exception('[cloud_firestore/unauthenticated] token expired');
        }
      };

      engine.startSync();
      await settle(2500);

      expect(transientThrown, isTrue);
      expect(cloud.tripActivity['t1']?.keys, [valid]);
      final local = await db.select(db.tripActivities).get();
      expect(local.map((a) => a.syncStatus), everyElement(0));
      expect(engine.getTripSyncStatus('t1'), TripSyncStatus.synced);
    });
  });

  group('tombstones purged while away', () {
    test('a server snapshot without an old clean stop hides it; recent, dirty and cached cases are left alone', () async {
      final old = DateTime.now().subtract(const Duration(days: 45));
      await sharedTrip('t1', owner: 'user_bob');
      await stop('gone', 't1', updatedAt: old);
      await stop('recent', 't1', updatedAt: DateTime.now().subtract(const Duration(days: 3)));
      await stop('dirty', 't1', updatedAt: old, syncStatus: 1);
      await stop('kept', 't1', updatedAt: old);

      // Offline for pushes, so 'dirty' still has its local change when the snapshot arrives.
      cloud.failCommit = true;
      engine.startSync();
      cloud.emitUserTrips([
        {'id': 't1', 'title': 'Uji', 'ownerId': 'user_bob', 'sharing': 'group', 'dayCount': 2, 'updatedAt': DateTime.now()},
      ]);
      await settle(200);

      Map<String, dynamic> doc(String id) => {
            'id': id,
            'tripId': 't1',
            'placeKey': 'anitabi:$id',
            'name': 'Stop $id',
            'lat': 34.9,
            'lng': 135.8,
            'addedBy': me,
            'updatedAt': old,
          };

      // From the cache: says nothing about what the server has.
      cloud.emitStops('t1', RemoteDocList([doc('kept')], isFromCache: true));
      await settle(200);
      expect((await (db.select(db.stops)..where((s) => s.id.equals('gone'))).getSingle()).deletedAt, isNull);

      // From the server: 'gone' was purged there.
      cloud.emitStops('t1', RemoteDocList([doc('kept')], isFromCache: false));
      await settle(200);

      Future<Stop> row(String id) => (db.select(db.stops)..where((s) => s.id.equals(id))).getSingle();
      expect((await row('gone')).deletedAt, isNotNull);
      expect((await row('gone')).syncStatus, 0, reason: 'never pushed back');
      expect((await row('recent')).deletedAt, isNull, reason: 'changed within 29 days, so it would still be on the server');
      expect((await row('dirty')).deletedAt, isNull, reason: 'local edits are pushed, not dropped');
      expect((await row('kept')).deletedAt, isNull);
    });

    test('a plain list (older callers) never hides anything', () async {
      final old = DateTime.now().subtract(const Duration(days: 45));
      await sharedTrip('t1', owner: 'user_bob');
      await stop('gone', 't1', updatedAt: old);
      engine.startSync();
      cloud.emitUserTrips([
        {'id': 't1', 'title': 'Uji', 'ownerId': 'user_bob', 'sharing': 'group', 'dayCount': 2, 'updatedAt': DateTime.now()},
      ]);
      await settle(200);
      cloud.emitStops('t1', []);
      await settle(200);
      expect((await (db.select(db.stops)..where((s) => s.id.equals('gone'))).getSingle()).deletedAt, isNull);
    });
  });

  group('batch snapshot ingestion cost', () {
    test('50 stops with shared labels/frames and 50 pre-emitted items land in constant SQLite calls', () async {
      final previousWarnSetting = driftRuntimeOptions.dontWarnAboutMultipleDatabases;
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      addTearDown(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = previousWarnSetting);

      final counter = _CountingQueryInterceptor();
      final countedDb = AppDatabase.forTesting(NativeDatabase.memory().interceptWith(counter));
      final countedCloud = FakeFirestoreSyncV2Service();
      final countedEngine = SyncEngineServiceV2(localDb: countedDb, firestoreSync: countedCloud, currentUserId: me);
      addTearDown(() async {
        countedEngine.stopSync();
        await countedDb.close();
      });

      final now = DateTime.now();
      await countedDb.into(countedDb.trips).insert(TripsCompanion.insert(
            id: 't1',
            title: 'Big Trip',
            ownerId: 'user_bob',
            sharing: const Value('group'),
            dayCount: const Value(5),
            updatedAt: Value(now),
          ));

      countedEngine.startSync();
      countedCloud.emitUserTrips([
        {'id': 't1', 'title': 'Big Trip', 'ownerId': 'user_bob', 'sharing': 'group', 'dayCount': 5, 'updatedAt': now},
      ]);
      await settle(200);
      counter.reset();

      // Schedule items arrive BEFORE their days and stops (worst-case pending flush order).
      final itemDocs = RemoteDocList([
        for (var i = 0; i < 50; i++)
          {
            'id': 'item_$i',
            'tripId': 't1',
            'dayId': 'day_${i % 5}',
            'stopId': 'stop_$i',
            'sortKey': 'a$i',
            'updatedAt': now,
          },
      ], isFromCache: false);
      final dayDocs = RemoteDocList([
        for (var d = 0; d < 5; d++)
          {
            'id': 'day_$d',
            'tripId': 't1',
            'sortKey': 'a$d',
            'updatedAt': now,
          },
      ], isFromCache: false);
      final stopDocs = RemoteDocList([
        for (var i = 0; i < 50; i++)
          {
            'id': 'stop_$i',
            'tripId': 't1',
            'placeKey': 'anitabi:$i',
            'name': 'Stop $i',
            'lat': 34.9,
            'lng': 135.8,
            'addedBy': 'user_bob',
            'updatedAt': now,
            'labels': [
              {'id': 'sender_anime_1', 'kind': 'anime', 'name': 'Sound! Euphonium', 'bangumiId': '115908'},
            ],
            'referenceImages': [
              {
                'id': 'ref_$i',
                'remoteUrl': 'https://example.com/frame_$i.jpg',
                'animeLabelId': 'sender_anime_1',
              },
            ],
          },
      ], isFromCache: false);

      countedCloud.emitScheduleItems('t1', itemDocs);
      countedCloud.emitDays('t1', dayDocs);
      countedCloud.emitStops('t1', stopDocs);
      await settle(400);

      expect(countedEngine.isTripArriving('t1'), isFalse);
      expect(await countedDb.select(countedDb.tripDays).get(), hasLength(5));
      expect(await countedDb.select(countedDb.stops).get(), hasLength(50));
      expect(await countedDb.select(countedDb.labels).get(), hasLength(1));
      expect(await countedDb.select(countedDb.stopLabels).get(), hasLength(50));
      final refs = await countedDb.select(countedDb.newReferenceImages).get();
      expect(refs, hasLength(50));
      expect(refs.map((r) => r.animeLabelId).every((id) => id != null), isTrue);
      expect(await countedDb.select(countedDb.scheduleItems).get(), hasLength(50));
      expect(
        counter.totalCalls,
        lessThan(60),
        reason: 'batched ingestion must avoid O(N) per-row queries and O(N^2) pending flushes',
      );

      // Re-emitting unchanged 50 stops must short-circuit via LWW without touching labels or frames.
      counter.reset();
      countedCloud.emitStops('t1', stopDocs);
      await settle(250);
      expect(counter.totalCalls, lessThan(10));
    });

    test('owner soft-deleting keeps Firestore photos for 30-day restore window, deletes only after expiry, and non-owner never deletes', () async {
      engine.startSync();
      final now = DateTime.now();
      final expired = now.subtract(const Duration(days: 31));
      await sharedTrip('t_del', owner: me);
      await cloud.recordTripPhoto(
        TripPhoto.create(id: 'ph1', tripId: 't_del', driveFileId: 'df1', uploadedBy: me, createdAt: now),
      );

      // Collaborator-owned expired deleted trip received from remote does NOT call deleteAllTripPhotos.
      await sharedTrip('t_bob', owner: 'user_bob');
      await cloud.recordTripPhoto(
        TripPhoto.create(id: 'ph_bob', tripId: 't_bob', driveFileId: 'df2', uploadedBy: 'user_bob', createdAt: now),
      );
      cloud.emitUserTrips([
        {
          'id': 't_bob',
          'title': 'Bob trip',
          'ownerId': 'user_bob',
          'sharing': 'group',
          'dayCount': 1,
          'updatedAt': now,
          'deletedAt': expired,
        },
      ]);
      await settle(150);
      expect(cloud.deleteAllTripPhotosCalls, isEmpty);
      expect(cloud.tripPhotos['t_bob'], hasLength(1));

      // Owner soft-deletes own trip within 30-day restore window -> Firestore photos MUST be kept for restore.
      await (db.update(db.trips)..where((t) => t.id.equals('t_del'))).write(
        TripsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          updatedBy: const Value(me),
          syncStatus: const Value(1),
        ),
      );
      await settle(450);
      expect(cloud.deleteAllTripPhotosCalls, isEmpty);
      expect(cloud.tripPhotos['t_del'], hasLength(1));

      // Once deletedAt is older than 30 days, owner's push purges Firestore photos.
      await (db.update(db.trips)..where((t) => t.id.equals('t_del'))).write(
        TripsCompanion(
          deletedAt: Value(expired),
          updatedAt: Value(now.add(const Duration(seconds: 1))),
          updatedBy: const Value(me),
          syncStatus: const Value(1),
        ),
      );
      await settle(450);
      expect(cloud.deleteAllTripPhotosCalls, contains('t_del'));
      expect(cloud.tripPhotos['t_del'], isNull);
    });

    test('reconciles local shared photo state when owner removes member photo on server, ignoring cache snapshots', () async {
      engine.startSync();
      final now = DateTime.now();
      await db.into(db.places).insert(
            PlacesCompanion.insert(placeKey: 'pl_sync', name: 'Uji', lat: 34.89, lng: 135.80),
          );
      await sharedTrip('t_shared', owner: 'user_alice');
      final sharedPhoto = TripPhoto.create(
        id: 'ph_mine',
        tripId: 't_shared',
        placeKey: 'pl_sync',
        driveFileId: 'df_mine',
        uploadedBy: me,
        createdAt: now,
      );
      await cloud.recordTripPhoto(sharedPhoto);
      await db.into(db.photos).insert(
            PhotosCompanion.insert(
              id: 'ph_mine',
              placeKey: 'pl_sync',
              tripId: const Value('t_shared'),
              localPath: '/local/mine.jpg',
              remoteUrl: Value(sharedPhoto.url),
              isShared: const Value(true),
            ),
          );

      cloud.emitUserTrips([
        {
          'id': 't_shared',
          'title': 'Shared Uji',
          'ownerId': 'user_alice',
          'sharing': 'group',
          'members': ['user_alice', me],
          'dayCount': 1,
          'updatedAt': now,
        },
      ]);
      await settle(150);

      // Cached empty snapshot must NOT clear local shared state.
      cloud.emitPhotosSnapshot('t_shared', const [], isFromCache: true);
      await settle(150);
      var row = await (db.select(db.photos)..where((p) => p.id.equals('ph_mine'))).getSingle();
      expect(row.isShared, isTrue);
      expect(row.remoteUrl, sharedPhoto.url);

      // Server-confirmed removal by owner resets local isShared/remoteUrl.
      await cloud.deleteTripPhoto(tripId: 't_shared', photoId: 'ph_mine');
      await settle(150);
      row = await (db.select(db.photos)..where((p) => p.id.equals('ph_mine'))).getSingle();
      expect(row.isShared, isFalse);
      expect(row.remoteUrl, isNull);
      expect(row.localPath, '/local/mine.jpg');
    });

    test('bidirectional photo reconciliation recovers from stale snapshot S0 and scopes resets to current user journal', () async {
      final journal = InMemoryDriveCleanupJournal();
      await journal.recordPhotoFile('df_mine', 't_shared');
      engine.stopSync();
      engine = SyncEngineServiceV2(
        localDb: db,
        firestoreSync: cloud,
        currentUserId: me,
        cleanupJournal: journal,
      );
      engine.startSync();

      final now = DateTime.now();
      await db.into(db.places).insert(
            PlacesCompanion.insert(placeKey: 'pl_sync', name: 'Uji', lat: 34.89, lng: 135.80),
          );
      await sharedTrip('t_shared', owner: 'user_alice');
      final myPhoto = TripPhoto.create(
        id: 'ph_mine',
        tripId: 't_shared',
        placeKey: 'pl_sync',
        driveFileId: 'df_mine',
        uploadedBy: me,
        createdAt: now,
      );
      await db.into(db.photos).insert(
            PhotosCompanion.insert(
              id: 'ph_mine',
              placeKey: 'pl_sync',
              tripId: const Value('t_shared'),
              localPath: '/local/mine.jpg',
              remoteUrl: Value(myPhoto.url),
              isShared: const Value(true),
            ),
          );
      // Account A's shared photo on the same shared device (not in `me`'s journal).
      await db.into(db.photos).insert(
            PhotosCompanion.insert(
              id: 'ph_alice_local',
              placeKey: 'pl_sync',
              tripId: const Value('t_shared'),
              localPath: '/local/alice.jpg',
              remoteUrl: Value(TripPhoto.downloadUrlForFileId('df_alice_other')),
              isShared: const Value(true),
            ),
          );

      cloud.emitUserTrips([
        {
          'id': 't_shared',
          'title': 'Shared Uji',
          'ownerId': 'user_alice',
          'sharing': 'group',
          'members': ['user_alice', me],
          'dayCount': 1,
          'updatedAt': now,
        },
      ]);
      await settle(150);

      // Stale snapshot S0 without ph_mine arrives while shareLocalPhoto just wrote db.photos:
      // `ph_mine` temporarily clears, while Account A's `ph_alice_local` is untouched.
      cloud.emitPhotosSnapshot('t_shared', const [], isFromCache: false);
      await settle(150);
      var myRow = await (db.select(db.photos)..where((p) => p.id.equals('ph_mine'))).getSingle();
      final aliceRow = await (db.select(db.photos)..where((p) => p.id.equals('ph_alice_local'))).getSingle();
      expect(myRow.isShared, isFalse);
      expect(aliceRow.isShared, isTrue);

      // Subsequent snapshot S1 containing ph_mine restores local isShared/remoteUrl.
      await cloud.recordTripPhoto(myPhoto);
      await settle(150);
      myRow = await (db.select(db.photos)..where((p) => p.id.equals('ph_mine'))).getSingle();
      expect(myRow.isShared, isTrue);
      expect(myRow.remoteUrl, myPhoto.url);
    });

    test('collaborator soft-delete sets 30-day photo retention and unshare clears it', () async {
      final journal = InMemoryDriveCleanupJournal();
      final fixedNow = DateTime(2026, 12, 1, 12, 0);
      engine.stopSync();
      engine = SyncEngineServiceV2(
        localDb: db,
        firestoreSync: cloud,
        currentUserId: me,
        cleanupJournal: journal,
        now: () => fixedNow,
      );
      engine.startSync();

      await sharedTrip('t_collab', owner: 'user_bob');
      final deletedAt = fixedNow.subtract(const Duration(days: 2));
      cloud.emitUserTrips([
        {
          'id': 't_collab',
          'title': 'Collab',
          'ownerId': 'user_bob',
          'sharing': 'group',
          'members': ['user_bob', me],
          'dayCount': 1,
          'updatedAt': fixedNow,
          'deletedAt': deletedAt,
        },
      ]);
      await settle(150);
      expect(
        (await journal.read()).retainedPhotoTripsUntilMs['t_collab'],
        deletedAt.add(SyncEngineServiceV2.deletedTripPhotoRetention).millisecondsSinceEpoch,
      );

      // Unsharing clears the retention window.
      await sharedTrip('t_unshare', owner: 'user_bob');
      await journal.retainTripPhotosUntil('t_unshare', fixedNow.add(const Duration(days: 10)));
      cloud.emitUserTrips([
        {
          'id': 't_unshare',
          'title': 'Unshare',
          'ownerId': 'user_bob',
          'sharing': 'private',
          'members': ['user_bob'],
          'dayCount': 1,
          'updatedAt': fixedNow,
        },
      ]);
      await settle(150);
      expect((await journal.read()).retainedPhotoTripsUntilMs.containsKey('t_unshare'), isFalse);
    });

    test('restoring a soft-deleted trip keeps photo retention until server photo snapshot reconciles', () async {
      final journal = InMemoryDriveCleanupJournal();
      final fixedNow = DateTime(2026, 12, 1, 12, 0);
      final deferredCloud = _DeferredPhotosFakeCloud();
      addTearDown(() async {
        for (final c in deferredCloud.photoSnapshotControllers.values) {
          await c.close();
        }
      });
      engine.stopSync();
      engine = SyncEngineServiceV2(
        localDb: db,
        firestoreSync: deferredCloud,
        currentUserId: me,
        cleanupJournal: journal,
        now: () => fixedNow,
      );
      engine.startSync();

      await db.into(db.places).insertOnConflictUpdate(
            PlacesCompanion.insert(
              placeKey: 'anitabi:p1',
              name: 'Place 1',
              lat: 34.89,
              lng: 135.80,
            ),
          );
      await sharedTrip('t_restore', owner: 'user_bob');
      final myPhoto = TripPhoto.create(
        id: 'ph_restore_mine',
        tripId: 't_restore',
        driveFileId: 'df_restore_mine',
        uploadedBy: me,
        placeKey: 'anitabi:p1',
      );
      await db.into(db.photos).insert(
        PhotosCompanion.insert(
          id: 'ph_restore_mine',
          placeKey: 'anitabi:p1',
          localPath: '/tmp/ph_restore_mine.jpg',
          tripId: const Value('t_restore'),
          isShared: const Value(true),
          remoteUrl: Value(myPhoto.url),
        ),
      );
      await journal.recordPhotoFile('df_restore_mine', 't_restore');

      // 1. Owner soft-deletes the trip: local photo resets to private, retention window set.
      final deletedAt = fixedNow.subtract(const Duration(days: 1));
      deferredCloud.emitUserTrips([
        {
          'id': 't_restore',
          'title': 'Restore Trip',
          'ownerId': 'user_bob',
          'sharing': 'group',
          'members': ['user_bob', me],
          'dayCount': 1,
          'updatedAt': fixedNow,
          'deletedAt': deletedAt,
        },
      ]);
      await settle(150);
      var localPhoto = await (db.select(db.photos)..where((p) => p.id.equals('ph_restore_mine'))).getSingle();
      expect(localPhoto.isShared, isFalse);
      expect((await journal.read()).retainedPhotoTripsUntilMs.containsKey('t_restore'), isTrue);

      // 2. Owner restores the trip (and a cached empty photo snapshot arrives):
      // retention must stay intact until a server-confirmed photo snapshot reconciles.
      deferredCloud.emitUserTrips([
        {
          'id': 't_restore',
          'title': 'Restore Trip',
          'ownerId': 'user_bob',
          'sharing': 'group',
          'members': ['user_bob', me],
          'dayCount': 1,
          'updatedAt': fixedNow.add(const Duration(minutes: 5)),
        },
      ]);
      await settle(150);
      deferredCloud.emitPhotosSnapshot('t_restore', const [], isFromCache: true);
      await settle(100);
      expect(
        (await journal.read()).retainedPhotoTripsUntilMs.containsKey('t_restore'),
        isTrue,
        reason: 'Retention must not clear before _reconcileRemoteTripPhotos restores isShared=true',
      );

      // 3. Server photo snapshot arrives: local photo is restored to shared and retention clears.
      deferredCloud.emitPhotosSnapshot('t_restore', [myPhoto], isFromCache: false);
      await settle(150);
      localPhoto = await (db.select(db.photos)..where((p) => p.id.equals('ph_restore_mine'))).getSingle();
      expect(localPhoto.isShared, isTrue);
      expect(localPhoto.remoteUrl, myPhoto.url);
      expect((await journal.read()).retainedPhotoTripsUntilMs.containsKey('t_restore'), isFalse);
    });

    test('in-flight photo reconcile does not clear 30-day hold or restore isShared if trip soft-delete arrives concurrently', () async {
      final journal = _PausingDriveCleanupJournal();
      final fixedNow = DateTime(2026, 12, 1, 12, 0);
      final deferredCloud = _DeferredPhotosFakeCloud();
      addTearDown(() async {
        for (final c in deferredCloud.photoSnapshotControllers.values) {
          await c.close();
        }
      });
      engine.stopSync();
      engine = SyncEngineServiceV2(
        localDb: db,
        firestoreSync: deferredCloud,
        currentUserId: me,
        cleanupJournal: journal,
        now: () => fixedNow,
      );
      engine.startSync();

      await db.into(db.places).insertOnConflictUpdate(
            PlacesCompanion.insert(
              placeKey: 'anitabi:p_race',
              name: 'Place Race',
              lat: 34.89,
              lng: 135.80,
            ),
          );
      await sharedTrip('t_race', owner: 'user_bob');
      final myPhoto = TripPhoto.create(
        id: 'ph_race_mine',
        tripId: 't_race',
        driveFileId: 'df_race_mine',
        uploadedBy: me,
        placeKey: 'anitabi:p_race',
      );
      await db.into(db.photos).insert(
        PhotosCompanion.insert(
          id: 'ph_race_mine',
          placeKey: 'anitabi:p_race',
          localPath: '/tmp/ph_race_mine.jpg',
          tripId: const Value('t_race'),
          isShared: const Value(true),
          remoteUrl: Value(myPhoto.url),
        ),
      );
      await journal.recordPhotoFile('df_race_mine', 't_race');

      // Start watching the active shared trip.
      deferredCloud.emitUserTrips([
        {
          'id': 't_race',
          'title': 'Race Trip',
          'ownerId': 'user_bob',
          'sharing': 'group',
          'members': ['user_bob', me],
          'dayCount': 1,
          'updatedAt': fixedNow,
        },
      ]);
      await settle(100);

      // Pause journal.read() while a server photo snapshot starts reconciling.
      journal.readStarted = Completer<void>();
      journal.releaseRead = Completer<void>();
      deferredCloud.emitPhotosSnapshot('t_race', [myPhoto], isFromCache: false);
      await journal.readStarted!.future;

      // Clear the pause gate so _convertCollaboratorTripToPrivate can also read()
      // when the trip soft-delete arrives, and emit the soft-delete before
      // _reconcileRemoteTripPhotos finishes.
      final readGate = journal.releaseRead!;
      journal.readStarted = null;
      journal.releaseRead = null;

      final deletedAt = fixedNow.subtract(const Duration(days: 1));
      deferredCloud.emitUserTrips([
        {
          'id': 't_race',
          'title': 'Race Trip',
          'ownerId': 'user_bob',
          'sharing': 'group',
          'members': ['user_bob', me],
          'dayCount': 1,
          'updatedAt': fixedNow.add(const Duration(minutes: 1)),
          'deletedAt': deletedAt,
        },
      ]);
      await settle(50);

      // Resume the paused reconcile and let both chains finish.
      readGate.complete();
      await settle(150);

      final localTrip = await (db.select(db.trips)..where((t) => t.id.equals('t_race'))).getSingle();
      final localPhoto = await (db.select(db.photos)..where((p) => p.id.equals('ph_race_mine'))).getSingle();
      expect(localTrip.sharing, 'private');
      expect(localPhoto.isShared, isFalse);
      expect(
        (await journal.read()).retainedPhotoTripsUntilMs['t_race'],
        deletedAt.add(SyncEngineServiceV2.deletedTripPhotoRetention).millisecondsSinceEpoch,
      );
    });
  });

  group('owner purges expired rows from Firestore', () {
    final fixedNow = DateTime(2026, 12, 1, 12, 0);

    Map<String, dynamic> tripDoc({String owner = me, String sharing = 'group', DateTime? deletedAt}) => {
          'id': 't1',
          'title': 'Uji',
          'ownerId': owner,
          'sharing': sharing,
          'dayCount': 2,
          'updatedAt': fixedNow,
          'deletedAt': ?deletedAt,
        };

    Map<String, dynamic> dayDoc(String id, {DateTime? deletedAt, Object? expireAt}) => {
          'id': id,
          'tripId': 't1',
          'sortKey': 'a0',
          'updatedAt': fixedNow.subtract(const Duration(days: 40)),
          if (deletedAt != null) 'deletedAt': Timestamp.fromDate(deletedAt),
          'expireAt': ?expireAt,
        };

    Map<String, dynamic> stopDoc(String id, {DateTime? deletedAt, Object? expireAt, DateTime? updatedAt}) => {
          'id': id,
          'tripId': 't1',
          'placeKey': 'anitabi:$id',
          'name': 'Stop $id',
          'lat': 34.9,
          'lng': 135.8,
          'addedBy': me,
          'updatedAt': updatedAt ?? fixedNow.subtract(const Duration(days: 40)),
          if (deletedAt != null) 'deletedAt': Timestamp.fromDate(deletedAt),
          'expireAt': ?expireAt,
        };

    Map<String, dynamic> itemDoc(String id, String dayId, String stopId, {DateTime? deletedAt, Object? expireAt}) => {
          'id': id,
          'tripId': 't1',
          'dayId': dayId,
          'stopId': stopId,
          'sortKey': 'a0',
          'updatedAt': fixedNow.subtract(const Duration(days: 40)),
          if (deletedAt != null) 'deletedAt': Timestamp.fromDate(deletedAt),
          'expireAt': ?expireAt,
        };

    test('owner purges expired tombstones across days, stops and schedule_items while skipping ineligible docs', () async {
      await sharedTrip('t1', owner: me);
      engine.stopSync();
      engine = SyncEngineServiceV2(
        localDb: db,
        firestoreSync: cloud,
        currentUserId: me,
        now: () => fixedNow,
      );
      engine.startSync();
      cloud.emitUserTrips([tripDoc(owner: me)]);
      await settle(200);

      final expiredAt = Timestamp.fromDate(fixedNow.subtract(const Duration(hours: 2)));
      final withinBufferAt = Timestamp.fromDate(fixedNow.subtract(const Duration(minutes: 30)));
      final futureAt = Timestamp.fromDate(fixedNow.add(const Duration(days: 10)));
      final oldDeletedAt = fixedNow.subtract(const Duration(days: 35));

      cloud.emitDays('t1', RemoteDocList([
        dayDoc('d_exp', deletedAt: oldDeletedAt, expireAt: expiredAt),
        dayDoc('d_live'),
      ], isFromCache: false));

      cloud.emitStops('t1', RemoteDocList([
        stopDoc('s_exp', deletedAt: oldDeletedAt, expireAt: expiredAt),
        stopDoc('s_buf', deletedAt: oldDeletedAt, expireAt: withinBufferAt),
        stopDoc('s_future', deletedAt: oldDeletedAt, expireAt: futureAt),
        stopDoc('s_no_exp', deletedAt: oldDeletedAt),
        stopDoc('s_int_exp', deletedAt: oldDeletedAt, expireAt: 0),
        stopDoc('s_live_spoof', expireAt: expiredAt),
      ], isFromCache: false));

      cloud.emitScheduleItems('t1', RemoteDocList([
        itemDoc('i_exp', 'd_live', 's_live_spoof', deletedAt: oldDeletedAt, expireAt: expiredAt),
        itemDoc('i_live', 'd_live', 's_live_spoof'),
      ], isFromCache: false));

      await settle(300);

      expect(
        cloud.deletedLog,
        unorderedEquals([
          't1:days:d_exp',
          't1:stops:s_exp',
          't1:schedule_items:i_exp',
        ]),
      );
    });

    test('non-owner never purges tombstones or queries expired activity', () async {
      await sharedTrip('t1', owner: 'user_bob');
      engine.stopSync();
      engine = SyncEngineServiceV2(
        localDb: db,
        firestoreSync: cloud,
        currentUserId: me,
        now: () => fixedNow,
      );
      engine.startSync();
      cloud.emitUserTrips([tripDoc(owner: 'user_bob')]);
      await settle(200);

      final expiredAt = Timestamp.fromDate(fixedNow.subtract(const Duration(days: 5)));
      final oldDeletedAt = fixedNow.subtract(const Duration(days: 35));

      cloud.emitDays('t1', RemoteDocList([dayDoc('d_exp', deletedAt: oldDeletedAt, expireAt: expiredAt)], isFromCache: false));
      cloud.emitStops('t1', RemoteDocList([stopDoc('s_exp', deletedAt: oldDeletedAt, expireAt: expiredAt)], isFromCache: false));
      cloud.emitScheduleItems('t1', RemoteDocList([itemDoc('i_exp', 'd_exp', 's_exp', deletedAt: oldDeletedAt, expireAt: expiredAt)], isFromCache: false));
      cloud.emitActivity('t1', RemoteDocList([
        {
          'id': 'a_exp',
          'tripId': 't1',
          'actorId': 'user_bob',
          'action': 'remove_stop',
          'entityType': 'stop',
          'entityId': 's_exp',
          'summary': 'removed',
          'createdAt': Timestamp.fromDate(oldDeletedAt),
          'expireAt': expiredAt,
        },
      ], isFromCache: false));

      await settle(300);
      expect(cloud.activityPurgeQueryCount, 0);
      expect(cloud.deletedLog, isEmpty);
    });

    test('cached snapshots never trigger purge; server snapshots do', () async {
      await sharedTrip('t1', owner: me);
      engine.stopSync();
      engine = SyncEngineServiceV2(
        localDb: db,
        firestoreSync: cloud,
        currentUserId: me,
        now: () => fixedNow,
      );
      engine.startSync();

      final expiredAt = Timestamp.fromDate(fixedNow.subtract(const Duration(days: 5)));
      final oldDeletedAt = fixedNow.subtract(const Duration(days: 35));

      cloud.emitUserTrips([tripDoc(owner: me)], isFromCache: true);
      await settle(200);
      cloud.emitStops('t1', RemoteDocList([stopDoc('s_exp', deletedAt: oldDeletedAt, expireAt: expiredAt)], isFromCache: true));
      await settle(200);

      expect(cloud.activityPurgeQueryCount, 0);
      expect(cloud.deletedLog, isEmpty);

      cloud.emitUserTrips([tripDoc(owner: me)], isFromCache: false);
      cloud.emitStops('t1', RemoteDocList([stopDoc('s_exp', deletedAt: oldDeletedAt, expireAt: expiredAt)], isFromCache: false));
      await settle(200);

      expect(cloud.activityPurgeQueryCount, 1);
      expect(cloud.deletedLog, ['t1:stops:s_exp']);
    });

    test('activity purge queries beyond the newest-200 stream and runs once per session', () async {
      await sharedTrip('t1', owner: me);
      cloud.tripActivity['t1'] = {
        'a_old_1': {'id': 'a_old_1', 'expireAt': Timestamp.fromDate(fixedNow.subtract(const Duration(days: 5)))},
        'a_old_2': {'id': 'a_old_2', 'expireAt': Timestamp.fromDate(fixedNow.subtract(const Duration(days: 2)))},
        'a_fresh': {'id': 'a_fresh', 'expireAt': Timestamp.fromDate(fixedNow.add(const Duration(days: 5)))},
      };

      engine.stopSync();
      engine = SyncEngineServiceV2(
        localDb: db,
        firestoreSync: cloud,
        currentUserId: me,
        now: () => fixedNow,
      );
      engine.startSync();
      cloud.emitUserTrips([tripDoc(owner: me)], isFromCache: false);
      await settle(250);
      // Repeated server userTrips snapshot must not re-query activity.
      cloud.emitUserTrips([tripDoc(owner: me)], isFromCache: false);
      await settle(250);

      expect(cloud.activityPurgeQueryCount, 1);
      expect(cloud.deletedLog, unorderedEquals(['t1:activity:a_old_1', 't1:activity:a_old_2']));
      expect(cloud.tripActivity['t1']!.keys, ['a_fresh']);
    });

    test('one refused delete falls back to single deletes, skips retries, and leaves TripSyncStatus synced', () async {
      await sharedTrip('t1', owner: me);
      cloud.refusedDeleteKeys.add('t1:stops:s_restored');
      engine.stopSync();
      engine = SyncEngineServiceV2(
        localDb: db,
        firestoreSync: cloud,
        currentUserId: me,
        now: () => fixedNow,
      );
      engine.startSync();
      cloud.emitUserTrips([tripDoc(owner: me)], isFromCache: false);
      await settle(200);

      final expiredAt = Timestamp.fromDate(fixedNow.subtract(const Duration(days: 5)));
      final oldDeletedAt = fixedNow.subtract(const Duration(days: 35));
      final docs = RemoteDocList([
        stopDoc('s_ok_1', deletedAt: oldDeletedAt, expireAt: expiredAt),
        stopDoc('s_restored', deletedAt: oldDeletedAt, expireAt: expiredAt),
        stopDoc('s_ok_2', deletedAt: oldDeletedAt, expireAt: expiredAt),
      ], isFromCache: false);

      cloud.emitStops('t1', docs);
      await settle(300);

      expect(cloud.deletedLog, unorderedEquals(['t1:stops:s_ok_1', 't1:stops:s_ok_2']));
      expect(engine.getTripSyncStatus('t1'), TripSyncStatus.synced);

      final commitsAfterFirst = cloud.commitAttemptCount;
      // Re-emitting the snapshot with s_restored still present must not retry it.
      cloud.emitStops('t1', RemoteDocList([
        stopDoc('s_restored', deletedAt: oldDeletedAt, expireAt: expiredAt),
      ], isFromCache: false));
      await settle(200);
      expect(cloud.commitAttemptCount, commitsAfterFirst);
    });

    test('systemic permission-denied aborts single-delete fallback after 2 consecutive errors', () async {
      await sharedTrip('t1', owner: me);
      for (var i = 0; i < 5; i++) {
        cloud.refusedDeleteKeys.add('t1:stops:s_$i');
      }
      engine.stopSync();
      engine = SyncEngineServiceV2(
        localDb: db,
        firestoreSync: cloud,
        currentUserId: me,
        now: () => fixedNow,
      );
      engine.startSync();
      cloud.emitUserTrips([tripDoc(owner: me)], isFromCache: false);
      await settle(200);
      cloud.commitAttemptCount = 0;

      final expiredAt = Timestamp.fromDate(fixedNow.subtract(const Duration(days: 5)));
      final oldDeletedAt = fixedNow.subtract(const Duration(days: 35));
      cloud.emitStops('t1', RemoteDocList([
        for (var i = 0; i < 5; i++) stopDoc('s_$i', deletedAt: oldDeletedAt, expireAt: expiredAt),
      ], isFromCache: false));
      await settle(300);

      // 1 whole-batch attempt + 2 consecutive single-doc attempts, then aborts.
      expect(cloud.commitAttemptCount, 3);
      expect(cloud.deletedLog, isEmpty);
      expect(engine.getTripSyncStatus('t1'), TripSyncStatus.synced);
    });

    test('transient offline failure does not set error status and retries on next server snapshot', () async {
      await sharedTrip('t1', owner: me);
      cloud.failCommit = true;
      engine.stopSync();
      engine = SyncEngineServiceV2(
        localDb: db,
        firestoreSync: cloud,
        currentUserId: me,
        now: () => fixedNow,
      );
      engine.startSync();
      cloud.emitUserTrips([tripDoc(owner: me)], isFromCache: false);
      await settle(200);

      final expiredAt = Timestamp.fromDate(fixedNow.subtract(const Duration(days: 5)));
      final oldDeletedAt = fixedNow.subtract(const Duration(days: 35));
      final docs = RemoteDocList([
        stopDoc('s_retry', deletedAt: oldDeletedAt, expireAt: expiredAt),
      ], isFromCache: false);

      cloud.emitStops('t1', docs);
      await settle(250);
      expect(cloud.deletedLog, isEmpty);
      expect(engine.getTripSyncStatus('t1'), isNot(TripSyncStatus.error));

      cloud.failCommit = false;
      cloud.emitStops('t1', docs);
      await settle(250);
      expect(cloud.deletedLog, ['t1:stops:s_retry']);
    });

    test('after owner purges an expired stop, a reconnecting member hides it without ghost rows', () async {
      final old = fixedNow.subtract(const Duration(days: 40));
      final expiredAt = Timestamp.fromDate(fixedNow.subtract(const Duration(days: 5)));
      cloud.trips['t1'] = tripDoc(owner: me);
      cloud.tripStops['t1'] = {
        's_kept': stopDoc('s_kept', updatedAt: old),
        's_purged': stopDoc('s_purged', deletedAt: old, expireAt: expiredAt, updatedAt: old),
      };

      // Owner connects and purges s_purged from cloud.
      await sharedTrip('t1', owner: me);
      engine.stopSync();
      engine = SyncEngineServiceV2(
        localDb: db,
        firestoreSync: cloud,
        currentUserId: me,
        now: () => fixedNow,
      );
      engine.startSync();
      cloud.emitUserTrips([tripDoc(owner: me)], isFromCache: false);
      await settle(150);
      cloud.emitStops('t1', RemoteDocList(cloud.tripStops['t1']!.values.toList(), isFromCache: false));
      await settle(250);
      expect(cloud.tripStops['t1']!.keys, ['s_kept']);

      // Offline collaborator Bob missed the tombstone and reconnects to the post-purge cloud.
      final previousWarnSetting = driftRuntimeOptions.dontWarnAboutMultipleDatabases;
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      addTearDown(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = previousWarnSetting);

      final bobDb = AppDatabase.forTesting(NativeDatabase.memory());
      final bobEngine = SyncEngineServiceV2(
        localDb: bobDb,
        firestoreSync: cloud,
        currentUserId: 'user_bob',
        now: () => fixedNow,
      );
      addTearDown(() async {
        bobEngine.stopSync();
        await bobDb.close();
      });

      await bobDb.into(bobDb.trips).insert(TripsCompanion.insert(
            id: 't1',
            title: 'Uji',
            ownerId: me,
            sharing: const Value('group'),
            dayCount: const Value(2),
            updatedAt: Value(old),
          ));
      for (final id in ['s_kept', 's_purged']) {
        await bobDb.into(bobDb.stops).insert(StopsCompanion.insert(
              id: id,
              tripId: 't1',
              placeKey: 'anitabi:$id',
              name: 'Stop $id',
              lat: 34.9,
              lng: 135.8,
              addedBy: me,
              updatedAt: Value(old),
              updatedBy: const Value(me),
              syncStatus: const Value(0),
            ));
      }

      bobEngine.startSync();
      cloud.emitUserTrips([tripDoc(owner: me)], isFromCache: false);
      await settle(150);
      cloud.emitStops('t1', RemoteDocList(cloud.tripStops['t1']!.values.toList(), isFromCache: false));
      await settle(250);

      final bobStops = {for (final s in await bobDb.select(bobDb.stops).get()) s.id: s};
      expect(bobStops['s_kept']!.deletedAt, isNull);
      expect(bobStops['s_purged']!.deletedAt, isNotNull);
      expect(bobStops['s_purged']!.updatedBy, isNull);
      expect(bobStops['s_purged']!.syncStatus, 0);
    });

    test('transient offline error during activity purge allows retry on subsequent server snapshot', () async {
      await sharedTrip('t1', owner: me);
      cloud.tripActivity['t1'] = {
        'a_old': {'id': 'a_old', 'expireAt': Timestamp.fromDate(fixedNow.subtract(const Duration(days: 5)))},
      };
      cloud.failCommit = true;
      engine.stopSync();
      engine = SyncEngineServiceV2(
        localDb: db,
        firestoreSync: cloud,
        currentUserId: me,
        now: () => fixedNow,
      );
      engine.startSync();
      cloud.emitUserTrips([tripDoc(owner: me)], isFromCache: false);
      await settle(250);

      expect(cloud.activityPurgeQueryCount, 1);
      expect(cloud.deletedLog, isEmpty);

      // Reconnect and emit next server snapshot: query + delete must retry and succeed
      cloud.failCommit = false;
      cloud.emitUserTrips([tripDoc(owner: me)], isFromCache: false);
      await settle(250);

      expect(cloud.activityPurgeQueryCount, 2);
      expect(cloud.deletedLog, ['t1:activity:a_old']);
    });

    test('systemic abort releases remaining untried keys so later snapshots can still purge them', () async {
      await sharedTrip('t1', owner: me);
      cloud.refusedDeleteKeys.addAll(['t1:stops:s_0', 't1:stops:s_1']);
      engine.stopSync();
      engine = SyncEngineServiceV2(
        localDb: db,
        firestoreSync: cloud,
        currentUserId: me,
        now: () => fixedNow,
      );
      engine.startSync();
      cloud.emitUserTrips([tripDoc(owner: me)], isFromCache: false);
      await settle(200);

      final expiredAt = Timestamp.fromDate(fixedNow.subtract(const Duration(days: 5)));
      final oldDeletedAt = fixedNow.subtract(const Duration(days: 35));
      cloud.emitStops('t1', RemoteDocList([
        stopDoc('s_0', deletedAt: oldDeletedAt, expireAt: expiredAt),
        stopDoc('s_1', deletedAt: oldDeletedAt, expireAt: expiredAt),
        stopDoc('s_2', deletedAt: oldDeletedAt, expireAt: expiredAt),
      ], isFromCache: false));
      await settle(300);

      expect(cloud.deletedLog, isEmpty);

      // Re-emitting s_2 later succeeds because s_2 was never attempted during the early abort.
      cloud.emitStops('t1', RemoteDocList([
        stopDoc('s_2', deletedAt: oldDeletedAt, expireAt: expiredAt),
      ], isFromCache: false));
      await settle(200);

      expect(cloud.deletedLog, ['t1:stops:s_2']);
    });
  });
}
