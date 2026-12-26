import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp, WriteBatch;
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/core/database/database.dart';
import 'package:trip_planner/features/sync/services/firestore_sync_v2_service.dart';
import 'package:trip_planner/features/sync/services/sync_engine_service_v2.dart';
import 'package:trip_planner/features/trip/models/trip_photo.dart';

class FakeFirestoreSyncV2Service implements FirestoreSyncV2Service {
  final Map<String, Map<String, dynamic>> trips = {};
  final Map<String, Map<String, Map<String, dynamic>>> tripDays = {};
  final Map<String, Map<String, Map<String, dynamic>>> tripStops = {};
  final Map<String, Map<String, Map<String, dynamic>>> tripScheduleItems = {};
  final Map<String, Map<String, Map<String, dynamic>>> tripActivity = {};
  final Map<String, StreamController<List<Map<String, dynamic>>>> activityControllers = {};
  final Map<String, Map<String, TripPhoto>> tripPhotos = {};
  final Map<String, StreamController<List<TripPhoto>>> photoControllers = {};
  final Map<String, StreamController<TripPhotosSnapshot>> photoSnapshotControllers = {};
  final List<String> deleteAllTripPhotosCalls = [];

  final StreamController<UserTripsSnapshot> userTripsController =
      StreamController<UserTripsSnapshot>.broadcast();
  final Map<String, StreamController<List<Map<String, dynamic>>>> daysControllers = {};
  final Map<String, StreamController<List<Map<String, dynamic>>>> stopsControllers = {};
  final Map<String, StreamController<List<Map<String, dynamic>>>> itemsControllers = {};

  bool failCommit = false;
  Object? commitError;

  /// Activity entry ids the "rules" refuse: a batch holding one fails whole,
  /// with permission-denied, as Firestore does.
  final Set<String> refusedActivityIds = {};

  /// Subcollection doc keys (`$tripId:$subcollection:$docId`) whose deletion is
  /// refused by simulated Firestore rules.
  final Set<String> refusedDeleteKeys = {};
  int activityPurgeQueryCount = 0;
  int commitAttemptCount = 0;
  int watchDaysCalls = 0;
  int watchStopsCalls = 0;
  int watchItemsCalls = 0;
  int watchPhotosCalls = 0;
  Stream<List<Map<String, dynamic>>> Function(String tripId)? onWatchDays;
  Stream<TripPhotosSnapshot> Function(String tripId)? onWatchPhotosSnapshot;
  final List<String> deletedLog = [];
  Future<void> Function()? onBeforeCommit;

  void emitUserTrips(List<Map<String, dynamic>> data, {bool isFromCache = false}) {
    userTripsController.add(UserTripsSnapshot(trips: data, isFromCache: isFromCache));
  }

  void emitDays(String tripId, List<Map<String, dynamic>> days) {
    daysControllers.putIfAbsent(tripId, () => StreamController.broadcast()).add(days);
  }

  void emitStops(String tripId, List<Map<String, dynamic>> stops) {
    stopsControllers.putIfAbsent(tripId, () => StreamController.broadcast()).add(stops);
  }

  void emitScheduleItems(String tripId, List<Map<String, dynamic>> items) {
    itemsControllers.putIfAbsent(tripId, () => StreamController.broadcast()).add(items);
  }

  void emitActivity(String tripId, List<Map<String, dynamic>> entries) {
    activityControllers.putIfAbsent(tripId, () => StreamController.broadcast()).add(entries);
  }

  @override
  void buildActivityBatchOperation(WriteBatch batch, TripActivity entry) {
    final fakeBatch = batch as _FakeV2WriteBatch;
    fakeBatch.activityIds.add(entry.id);
    fakeBatch.addOp(() {
      tripActivity.putIfAbsent(entry.tripId, () => {})[entry.id] = {
        'id': entry.id,
        'tripId': entry.tripId,
        'actorId': entry.actorId,
        'action': entry.action,
        'entityType': entry.entityType,
        'entityId': entry.entityId,
        'summary': entry.summary,
        'createdAt': entry.createdAt,
        'expireAt': Timestamp.fromDate(entry.createdAt.add(FirestoreSyncV2Service.tombstoneLifetime)),
      };
    });
  }

  @override
  void buildSubcollectionDeleteOperation(
    WriteBatch batch,
    String tripId,
    String subcollection,
    String docId,
  ) {
    final fakeBatch = batch as _FakeV2WriteBatch;
    final key = '$tripId:$subcollection:$docId';
    fakeBatch.deleteKeys.add(key);
    fakeBatch.addOp(() {
      deletedLog.add(key);
      switch (subcollection) {
        case 'days':
          tripDays[tripId]?.remove(docId);
        case 'stops':
          tripStops[tripId]?.remove(docId);
        case 'schedule_items':
          tripScheduleItems[tripId]?.remove(docId);
        case 'activity':
          tripActivity[tripId]?.remove(docId);
      }
    });
  }

  @override
  Future<List<String>> fetchExpiredActivityIds(
    String tripId, {
    required DateTime before,
    int limit = 200,
  }) async {
    activityPurgeQueryCount++;
    final entries = tripActivity[tripId] ?? const <String, Map<String, dynamic>>{};
    final out = <String>[];
    for (final MapEntry(:key, :value) in entries.entries) {
      final rawExp = value['expireAt'];
      final exp = rawExp is Timestamp ? rawExp.toDate() : (rawExp is DateTime ? rawExp : null);
      if (exp != null && !exp.isAfter(before)) {
        out.add(key);
        if (out.length >= limit) break;
      }
    }
    return out;
  }

  @override
  Stream<List<Map<String, dynamic>>> watchTripActivity(String tripId, {int limit = 200}) {
    return activityControllers.putIfAbsent(tripId, () => StreamController.broadcast()).stream;
  }

  @override
  Future<bool> tripExists(String tripId) async => trips.containsKey(tripId);

  @override
  Future<void> initializeCloudTrip(Trip trip, String currentUserId) async {
    trips[trip.id] = {
      'id': trip.id,
      'title': trip.title,
      'description': trip.description,
      'ownerId': trip.ownerId,
      'sharing': trip.sharing,
      'startDate': trip.startDate,
      'dayCount': trip.dayCount,
      'members': [currentUserId],
      'updatedAt': trip.updatedAt,
      'updatedBy': trip.updatedBy,
      'deletedAt': trip.deletedAt,
    };
  }

  @override
  WriteBatch createBatch() => _FakeV2WriteBatch(this);

  @override
  Future<void> commitBatch(WriteBatch batch) async {
    commitAttemptCount++;
    if (onBeforeCommit != null) {
      await onBeforeCommit!();
    }
    if (commitError != null) {
      throw commitError!;
    }
    if (failCommit) {
      throw Exception('Simulated Firestore network timeout / offline failure');
    }
    final fakeBatch = batch as _FakeV2WriteBatch;
    if (fakeBatch.activityIds.any(refusedActivityIds.contains) ||
        fakeBatch.deleteKeys.any(refusedDeleteKeys.contains)) {
      throw Exception('[cloud_firestore/permission-denied] The caller does not have permission');
    }
    fakeBatch.execute();
  }

  @override
  void buildTripBatchOperations(WriteBatch batch, Trip trip) {
    final fakeBatch = batch as _FakeV2WriteBatch;
    fakeBatch.addOp(() {
      trips.putIfAbsent(trip.id, () => {})['id'] = trip.id;
      trips[trip.id]!['title'] = trip.title;
      trips[trip.id]!['description'] = trip.description;
      trips[trip.id]!['ownerId'] = trip.ownerId;
      trips[trip.id]!['sharing'] = trip.sharing;
      trips[trip.id]!['startDate'] = trip.startDate;
      trips[trip.id]!['dayCount'] = trip.dayCount;
      trips[trip.id]!['updatedAt'] = trip.updatedAt;
      trips[trip.id]!['updatedBy'] = trip.updatedBy;
      trips[trip.id]!['deletedAt'] = trip.deletedAt;
    });
  }

  @override
  void buildDayBatchOperations(WriteBatch batch, TripDay day) {
    final fakeBatch = batch as _FakeV2WriteBatch;
    fakeBatch.addOp(() {
      tripDays.putIfAbsent(day.tripId, () => {})[day.id] = {
        'id': day.id,
        'tripId': day.tripId,
        'sortKey': day.sortKey,
        'title': day.title,
        'pinnedDate': day.pinnedDate,
        'updatedAt': day.updatedAt,
        'updatedBy': day.updatedBy,
        'deletedAt': day.deletedAt,
      };
    });
  }

  @override
  void buildStopBatchOperations(
    WriteBatch batch,
    Stop stop, {
    List<Label>? labels,
    List<NewReferenceImage>? referenceImages,
  }) {
    final fakeBatch = batch as _FakeV2WriteBatch;
    fakeBatch.addOp(() {
      final shots = mergeFrameShots(tripStops[stop.tripId]?[stop.id]?['frameShots'] as Map?, stop, referenceImages);
      tripStops.putIfAbsent(stop.tripId, () => {})[stop.id] = {
        if (shots.isNotEmpty) 'frameShots': shots,
        'mergedInto': stop.mergedInto,
        'id': stop.id,
        'tripId': stop.tripId,
        'placeKey': stop.placeKey,
        'name': stop.name,
        'lat': stop.lat,
        'lng': stop.lng,
        'description': stop.description,
        'address': stop.address,
        'businessHours': stop.businessHours,
        'contactInfo': stop.contactInfo,
        'accessTips': stop.accessTips,
        'links': stop.links,
        'coverRemoteUrl': stop.coverRemoteUrl,
        'source': stop.source,
        'sourceUrl': stop.sourceUrl,
        'area': stop.area,
        'note': stop.note,
        'addedBy': stop.addedBy,
        'updatedAt': stop.updatedAt,
        'updatedBy': stop.updatedBy,
        'deletedAt': stop.deletedAt,
        'labels': labels
            ?.map((l) => {
                  'id': l.id,
                  'kind': l.kind,
                  'name': l.name,
                  'bangumiId': l.bangumiId,
                })
            .toList(),
        'referenceImages': referenceImages
            ?.where((img) => img.remoteUrl != null && img.remoteUrl!.isNotEmpty)
            .map((img) => {
                  'id': img.id,
                  'remoteUrl': img.remoteUrl,
                  'animeLabelId': img.animeLabelId,
                  'episode': img.episode,
                  'timestampS': img.timestampS,
                  'source': img.source,
                  'sourceUrl': img.sourceUrl,
                })
            .toList(),
      };
    });
  }

  @override
  void buildScheduleItemBatchOperations(WriteBatch batch, ScheduleItem item) {
    final fakeBatch = batch as _FakeV2WriteBatch;
    fakeBatch.addOp(() {
      tripScheduleItems.putIfAbsent(item.tripId, () => {})[item.id] = {
        'id': item.id,
        'tripId': item.tripId,
        'stopId': item.stopId,
        'dayId': item.dayId,
        'sortKey': item.sortKey,
        'stayMinutes': item.stayMinutes,
        'transitMinutes': item.transitMinutes,
        'fixedTime': item.fixedTime,
        'status': item.status,
        'updatedAt': item.updatedAt,
        'updatedBy': item.updatedBy,
        'deletedAt': item.deletedAt,
      };
    });
  }

  @override
  Stream<UserTripsSnapshot> watchUserTrips(String userId) {
    return userTripsController.stream;
  }

  @override
  Stream<Map<String, dynamic>?> watchTrip(String tripId) {
    return Stream.value(trips[tripId]);
  }

  @override
  Stream<List<Map<String, dynamic>>> watchTripDays(String tripId) {
    watchDaysCalls++;
    final override = onWatchDays;
    if (override != null) return override(tripId);
    return daysControllers
        .putIfAbsent(tripId, () => StreamController.broadcast())
        .stream;
  }

  @override
  Stream<List<Map<String, dynamic>>> watchTripStops(String tripId) {
    watchStopsCalls++;
    return stopsControllers
        .putIfAbsent(tripId, () => StreamController.broadcast())
        .stream;
  }

  @override
  Stream<List<Map<String, dynamic>>> watchTripScheduleItems(String tripId) {
    watchItemsCalls++;
    return itemsControllers
        .putIfAbsent(tripId, () => StreamController.broadcast())
        .stream;
  }

  void _emitPhotos(String tripId, {bool isFromCache = false}) {
    final list = (tripPhotos[tripId]?.values ?? const <TripPhoto>[]).toList()
      ..sort((a, b) => b.displayTime.compareTo(a.displayTime));
    photoControllers.putIfAbsent(tripId, () => StreamController.broadcast()).add(list);
    photoSnapshotControllers
        .putIfAbsent(tripId, () => StreamController.broadcast())
        .add(TripPhotosSnapshot(photos: list, isFromCache: isFromCache));
  }

  void emitPhotosSnapshot(String tripId, List<TripPhoto> photos, {bool isFromCache = false}) {
    photoSnapshotControllers
        .putIfAbsent(tripId, () => StreamController.broadcast())
        .add(TripPhotosSnapshot(photos: photos, isFromCache: isFromCache));
  }

  @override
  Future<void> recordTripPhoto(TripPhoto photo) async {
    tripPhotos.putIfAbsent(photo.tripId, () => {})[photo.id] = photo;
    _emitPhotos(photo.tripId);
  }

  @override
  Future<void> updateTripPhoto(TripPhoto photo) => recordTripPhoto(photo);

  @override
  Future<void> deleteTripPhoto({required String tripId, required String photoId}) async {
    tripPhotos[tripId]?.remove(photoId);
    _emitPhotos(tripId);
  }

  @override
  Future<int> deleteAllTripPhotos(String tripId) async {
    deleteAllTripPhotosCalls.add(tripId);
    final removed = tripPhotos.remove(tripId)?.length ?? 0;
    _emitPhotos(tripId);
    return removed;
  }

  @override
  Stream<List<TripPhoto>> watchTripPhotos(String tripId) async* {
    final initial = (tripPhotos[tripId]?.values ?? const <TripPhoto>[]).toList()
      ..sort((a, b) => b.displayTime.compareTo(a.displayTime));
    yield initial;
    yield* photoControllers.putIfAbsent(tripId, () => StreamController.broadcast()).stream;
  }

  @override
  Stream<TripPhotosSnapshot> watchTripPhotosSnapshot(String tripId) async* {
    watchPhotosCalls++;
    final override = onWatchPhotosSnapshot;
    if (override != null) {
      yield* override(tripId);
      return;
    }
    final initial = (tripPhotos[tripId]?.values ?? const <TripPhoto>[]).toList()
      ..sort((a, b) => b.displayTime.compareTo(a.displayTime));
    yield TripPhotosSnapshot(photos: initial, isFromCache: false);
    yield* photoSnapshotControllers.putIfAbsent(tripId, () => StreamController.broadcast()).stream;
  }
}

class _FakeV2WriteBatch implements WriteBatch {
  final FakeFirestoreSyncV2Service service;
  final List<void Function()> operations = [];
  final List<String> activityIds = [];
  final List<String> deleteKeys = [];

  _FakeV2WriteBatch(this.service);

  void addOp(void Function() op) => operations.add(op);

  void execute() {
    for (final op in operations) {
      op();
    }
  }

  @override
  Future<void> commit() async => execute();

  @override
  void delete(dynamic document) {}

  @override
  void set<T>(dynamic document, T data, [dynamic options]) {}

  @override
  void update(dynamic document, Map<Object, Object?> data) {}
}

/// A stop doc's `frameShots` after a push of [stop] with [referenceImages],
/// the way Firestore's merge does it: entries the push leaves out stay, a
/// null value is a delete (an entry can end up empty), and a deleted stop's
/// map goes.
Map<String, Map<String, Object?>> mergeFrameShots(Map? old, Stop stop, List<NewReferenceImage>? referenceImages) {
  final shots = <String, Map<String, Object?>>{
    for (final MapEntry(:key, :value) in (old ?? const {}).entries) key as String: Map<String, Object?>.from(value as Map),
  };
  if (stop.deletedAt != null || referenceImages == null) return stop.deletedAt != null ? {} : shots;
  for (final MapEntry(key: id, value: patch) in frameShotsPatch(referenceImages).entries) {
    final entry = shots.putIfAbsent(id, () => {});
    for (final MapEntry(:key, :value) in patch.entries) {
      if (value == null) {
        entry.remove(key);
      } else {
        entry[key] = value;
      }
    }
  }
  return shots;
}

void main() {
  late AppDatabase db;
  late FakeFirestoreSyncV2Service fakeFirestore;
  late SyncEngineServiceV2 syncEngine;
  const currentUserId = 'user_alice';

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    fakeFirestore = FakeFirestoreSyncV2Service();
    syncEngine = SyncEngineServiceV2(
      localDb: db,
      firestoreSync: fakeFirestore,
      currentUserId: currentUserId,
    );
  });

  tearDown(() async {
    syncEngine.stopSync();
    await db.close();
  });

  group('SyncEngineServiceV2 - Upstream Push', () {
    test('pushes dirty trips, days, stops, and schedule items to Firestore', () async {
      syncEngine.startSync();

      final now = DateTime.now();

      // Create a shared group trip
      await db.into(db.trips).insert(
            TripsCompanion.insert(
              id: 'trip_1',
              title: 'Kyoto Pilgrimage',
              ownerId: currentUserId,
              sharing: const Value('group'),
              startDate: const Value('2026-11-10'),
              dayCount: const Value(2),
              createdAt: Value(now),
              updatedAt: Value(now),
              syncStatus: const Value(1), // Dirty
            ),
          );

      // Create Day Block
      await db.into(db.tripDays).insert(
            TripDaysCompanion.insert(
              id: 'day_1',
              tripId: 'trip_1',
              sortKey: 'a0',
              title: const Value('Day 1 Arashiyama'),
              updatedAt: Value(now),
              syncStatus: const Value(1), // Dirty
            ),
          );

      // Create Stop with Label
      await db.into(db.labels).insert(
            LabelsCompanion.insert(
              id: 'label_k-on',
              kind: 'anime',
              name: 'K-ON!',
              bangumiId: const Value('1234'),
            ),
          );

      await db.into(db.stops).insert(
            StopsCompanion.insert(
              id: 'stop_1',
              tripId: 'trip_1',
              placeKey: 'anitabi:42',
              name: 'Former Toyosato Elementary School',
              lat: 35.201,
              lng: 136.234,
              area: const Value('Toyosato'),
              note: const Value('Meet at the front gate at 09:00'),
              addedBy: currentUserId,
              updatedAt: Value(now),
              syncStatus: const Value(1), // Dirty
            ),
          );

      await db.into(db.stopLabels).insert(
            StopLabelsCompanion.insert(
              stopId: 'stop_1',
              labelId: 'label_k-on',
            ),
          );

      // Create Schedule Item
      await db.into(db.scheduleItems).insert(
            ScheduleItemsCompanion.insert(
              id: 'item_1',
              tripId: 'trip_1',
              stopId: 'stop_1',
              dayId: 'day_1',
              sortKey: 'a0',
              stayMinutes: const Value(90),
              updatedAt: Value(now),
              syncStatus: const Value(1), // Dirty
            ),
          );

      for (var i = 0; i < 30; i++) {
        if (fakeFirestore.trips.containsKey('trip_1')) break;
        await Future.delayed(const Duration(milliseconds: 50));
      }

      // Verify FakeFirestore received the records
      expect(fakeFirestore.trips.containsKey('trip_1'), isTrue);
      expect(fakeFirestore.trips['trip_1']!['title'], 'Kyoto Pilgrimage');

      expect(fakeFirestore.tripDays['trip_1']?['day_1'], isNotNull);
      expect(fakeFirestore.tripDays['trip_1']!['day_1']!['title'], 'Day 1 Arashiyama');

      expect(fakeFirestore.tripStops['trip_1']?['stop_1'], isNotNull);
      final remoteStop = fakeFirestore.tripStops['trip_1']!['stop_1']!;
      expect(remoteStop['name'], 'Former Toyosato Elementary School');
      expect(remoteStop['area'], 'Toyosato');
      expect(remoteStop['note'], 'Meet at the front gate at 09:00');
      final remoteLabels = remoteStop['labels'] as List;
      expect(remoteLabels.length, 1);
      expect(remoteLabels.first['name'], 'K-ON!');

      expect(fakeFirestore.tripScheduleItems['trip_1']?['item_1'], isNotNull);
      expect(fakeFirestore.tripScheduleItems['trip_1']!['item_1']!['stayMinutes'], 90);

      // Verify local records are marked syncStatus = 0 (synced)
      final localTrip = await (db.select(db.trips)..where((t) => t.id.equals('trip_1'))).getSingle();
      expect(localTrip.syncStatus, 0);

      final localDay = await (db.select(db.tripDays)..where((d) => d.id.equals('day_1'))).getSingle();
      expect(localDay.syncStatus, 0);

      final localStop = await (db.select(db.stops)..where((s) => s.id.equals('stop_1'))).getSingle();
      expect(localStop.syncStatus, 0);

      final localItem = await (db.select(db.scheduleItems)..where((i) => i.id.equals('item_1'))).getSingle();
      expect(localItem.syncStatus, 0);

      expect(syncEngine.getTripSyncStatus('trip_1'), TripSyncStatus.synced);
    });

    test('concurrent local edit during commitBatch is not lost and triggers a follow-up push', () async {
      final t1 = DateTime(2026, 11, 1, 10, 0, 0);
      final t2 = DateTime(2026, 11, 1, 10, 0, 5);

      await db.into(db.trips).insert(
            TripsCompanion.insert(
              id: 'trip_concurrent',
              title: 'Initial Title',
              ownerId: currentUserId,
              sharing: const Value('group'),
              updatedAt: Value(t1),
              syncStatus: const Value(1),
            ),
          );

      // Simulate user editing the trip while the first commitBatch is in flight
      var editedMidFlight = false;
      fakeFirestore.onBeforeCommit = () async {
        if (!editedMidFlight) {
          editedMidFlight = true;
          await (db.update(db.trips)..where((t) => t.id.equals('trip_concurrent'))).write(
            TripsCompanion(
              title: const Value('Updated Mid-Flight Title'),
              updatedAt: Value(t2),
              syncStatus: const Value(1),
            ),
          );
        }
      };

      syncEngine.startSync();
      for (var i = 0; i < 30; i++) {
        if (fakeFirestore.trips['trip_concurrent']?['title'] == 'Updated Mid-Flight Title') break;
        await Future.delayed(const Duration(milliseconds: 50));
      }

      expect(fakeFirestore.trips['trip_concurrent']!['title'], equals('Updated Mid-Flight Title'));
      final localTrip = await (db.select(db.trips)..where((t) => t.id.equals('trip_concurrent'))).getSingle();
      expect(localTrip.syncStatus, equals(0));
    });

    test('retains dirty status and marks trip offline on network commit failure', () async {
      fakeFirestore.failCommit = true;
      syncEngine.startSync();

      await db.into(db.trips).insert(
            TripsCompanion.insert(
              id: 'trip_offline',
              title: 'Offline Trip',
              ownerId: currentUserId,
              sharing: const Value('group'),
              syncStatus: const Value(1),
            ),
          );

      for (var i = 0; i < 30; i++) {
        if (syncEngine.getTripSyncStatus('trip_offline') == TripSyncStatus.offline) break;
        await Future.delayed(const Duration(milliseconds: 50));
      }

      final localTrip = await (db.select(db.trips)..where((t) => t.id.equals('trip_offline'))).getSingle();
      expect(localTrip.syncStatus, 1); // Still dirty
      expect(syncEngine.getTripSyncStatus('trip_offline'), TripSyncStatus.offline);
    });
  });

  group('SyncEngineServiceV2 - Downstream Pull', () {
    test('applies remote trip and pulls subcollections with natural key label matching', () async {
      syncEngine.startSync();

      final now = DateTime.now();

      // Emit remote trip from cloud
      fakeFirestore.emitUserTrips([
        {
          'id': 'trip_remote',
          'title': 'Remote Shonan Trip',
          'description': 'Slam Dunk & Bunny Girl',
          'ownerId': 'user_bob',
          'sharing': 'group',
          'dayCount': 3,
          'updatedAt': now,
        }
      ]);

      await Future.delayed(const Duration(milliseconds: 100));

      final localTrip = await (db.select(db.trips)..where((t) => t.id.equals('trip_remote'))).getSingleOrNull();
      expect(localTrip, isNotNull);
      expect(localTrip!.title, 'Remote Shonan Trip');
      expect(localTrip.ownerId, 'user_bob');

      // Emit remote schedule item BEFORE day and stop to verify out-of-order FK buffering
      fakeFirestore.emitScheduleItems('trip_remote', [
        {
          'id': 'remote_item_1',
          'tripId': 'trip_remote',
          'stopId': 'remote_stop_1',
          'dayId': 'remote_day_1',
          'sortKey': 'a0',
          'stayMinutes': 45,
          'fixedTime': 600, // 10:00
          'updatedAt': now,
        }
      ]);

      await Future.delayed(const Duration(milliseconds: 50));

      // Emit remote day
      fakeFirestore.emitDays('trip_remote', [
        {
          'id': 'remote_day_1',
          'tripId': 'trip_remote',
          'sortKey': 'a0',
          'title': 'Kamakura Coast',
          'updatedAt': now,
        }
      ]);

      // Emit remote stop with both anime label (Bangumi natural key), region label, and reference image
      fakeFirestore.emitStops('trip_remote', [
        {
          'id': 'remote_stop_1',
          'tripId': 'trip_remote',
          'placeKey': 'anitabi:100',
          'name': 'Kamakurakokomae Station',
          'lat': 35.306,
          'lng': 139.502,
          'area': 'Enoden Line',
          'note': 'Remote note for Alice',
          'addedBy': 'user_bob',
          'updatedAt': now,
          'labels': [
            {'kind': 'anime', 'name': 'Slam Dunk', 'bangumiId': '999'},
            {'kind': 'region', 'name': 'Kamakura', 'bangumiId': null},
          ],
          'referenceImages': [
            {
              'id': 'ref_shonan_1',
              'remoteUrl': 'https://image.anitabi.cn/points/100/1.jpg',
              'episode': 'OP',
              'timestampS': 55,
            }
          ],
        }
      ]);

      await Future.delayed(const Duration(milliseconds: 200));

      final localDay = await (db.select(db.tripDays)..where((d) => d.id.equals('remote_day_1'))).getSingleOrNull();
      expect(localDay, isNotNull);
      expect(localDay!.title, 'Kamakura Coast');

      final localStop = await (db.select(db.stops)..where((s) => s.id.equals('remote_stop_1'))).getSingleOrNull();
      expect(localStop, isNotNull);
      expect(localStop!.name, 'Kamakurakokomae Station');
      expect(localStop.area, 'Enoden Line');
      expect(localStop.note, 'Remote note for Alice');

      // Verify labels were naturally matched or created locally
      final labels = await db.select(db.labels).get();
      expect(labels.any((l) => l.kind == 'anime' && l.bangumiId == '999'), isTrue);
      expect(labels.any((l) => l.kind == 'region' && l.name == 'Kamakura'), isTrue);

      final stopLabels = await (db.select(db.stopLabels)..where((sl) => sl.stopId.equals('remote_stop_1'))).get();
      expect(stopLabels.length, 2);

      // Verify stop reference image was synced
      final stopRefs = await (db.select(db.newReferenceImages)..where((r) => r.stopId.equals('remote_stop_1'))).get();
      expect(stopRefs.length, 1);
      expect(stopRefs.single.remoteUrl, 'https://image.anitabi.cn/points/100/1.jpg');

      // Verify buffered schedule item was flushed once day and stop arrived
      final localItem = await (db.select(db.scheduleItems)..where((i) => i.id.equals('remote_item_1'))).getSingleOrNull();
      expect(localItem, isNotNull);
      expect(localItem!.stayMinutes, 45);
      expect(localItem.fixedTime, 600);
    });

    test('when owner deletes or unshares a trip, collaborator keeps a private unsynced copy', () async {
      syncEngine.startSync();
      final t1 = DateTime(2026, 11, 1, 10, 0);
      final t2 = DateTime(2026, 11, 1, 11, 0);

      // Collaborator (user_alice) receives a shared trip owned by user_bob
      fakeFirestore.emitUserTrips([
        {
          'id': 'trip_bob',
          'title': 'Bob Shared Trip',
          'ownerId': 'user_bob',
          'sharing': 'group',
          'dayCount': 1,
          'updatedAt': t1,
        }
      ]);
      await Future.delayed(const Duration(milliseconds: 100));

      // Now user_bob deletes the trip in the cloud
      fakeFirestore.emitUserTrips([
        {
          'id': 'trip_bob',
          'title': 'Bob Shared Trip',
          'ownerId': 'user_bob',
          'sharing': 'group',
          'dayCount': 1,
          'updatedAt': t2,
          'deletedAt': t2,
        }
      ]);
      await Future.delayed(const Duration(milliseconds: 100));

      final localTrip = await (db.select(db.trips)..where((t) => t.id.equals('trip_bob'))).getSingle();
      expect(localTrip.deletedAt, isNull);
      expect(localTrip.sharing, equals('private'));
      expect(localTrip.ownerId, equals(currentUserId));
      expect(localTrip.syncStatus, equals(0));
    });

    test('when a collaborator loses access (dropped from members query), local copy becomes private', () async {
      syncEngine.startSync();
      final t1 = DateTime(2026, 11, 1, 10, 0);

      // Collaborator (user_alice) receives a shared trip owned by user_bob
      fakeFirestore.emitUserTrips([
        {
          'id': 'trip_bob_kicked',
          'title': 'Bob Shared Trip',
          'ownerId': 'user_bob',
          'sharing': 'group',
          'dayCount': 1,
          'updatedAt': t1,
        }
      ]);
      await Future.delayed(const Duration(milliseconds: 100));

      var localTrip = await (db.select(db.trips)..where((t) => t.id.equals('trip_bob_kicked'))).getSingle();
      expect(localTrip.sharing, equals('group'));
      expect(localTrip.ownerId, equals('user_bob'));

      // Bob removes Alice from members or unshares: the trip drops out of query results
      fakeFirestore.emitUserTrips([]);
      await Future.delayed(const Duration(milliseconds: 100));

      localTrip = await (db.select(db.trips)..where((t) => t.id.equals('trip_bob_kicked'))).getSingle();
      expect(localTrip.sharing, equals('private'));
      expect(localTrip.ownerId, equals(currentUserId));
      expect(localTrip.syncStatus, equals(0));
    });

    test('cache snapshot with missing trips does not convert collaborator trips to private', () async {
      syncEngine.startSync();
      final t1 = DateTime(2026, 11, 1, 10, 0);

      // Collaborator receives shared trip from server
      fakeFirestore.emitUserTrips([
        {
          'id': 'trip_cache_test',
          'title': 'Cache Test Trip',
          'ownerId': 'user_bob',
          'sharing': 'group',
          'dayCount': 1,
          'updatedAt': t1,
        }
      ], isFromCache: false);
      await Future.delayed(const Duration(milliseconds: 100));

      var localTrip = await (db.select(db.trips)..where((t) => t.id.equals('trip_cache_test'))).getSingle();
      expect(localTrip.sharing, equals('group'));

      // Empty cache snapshot arrives (e.g. offline cache warm-up miss)
      fakeFirestore.emitUserTrips([], isFromCache: true);
      await Future.delayed(const Duration(milliseconds: 100));

      // Must NOT be converted to private!
      localTrip = await (db.select(db.trips)..where((t) => t.id.equals('trip_cache_test'))).getSingle();
      expect(localTrip.sharing, equals('group'));
      expect(localTrip.ownerId, equals('user_bob'));
    });

    test('respects Last-Write-Wins (LWW) and does not overwrite newer local updates', () async {
      syncEngine.startSync();

      final oldTimestamp = DateTime(2026, 10, 1, 10, 0);
      final newTimestamp = DateTime(2026, 11, 1, 12, 0);

      // Local has a newer version of the trip
      await db.into(db.trips).insert(
            TripsCompanion.insert(
              id: 'trip_lww',
              title: 'Local Newer Title',
              ownerId: currentUserId,
              sharing: const Value('group'),
              updatedAt: Value(newTimestamp),
              syncStatus: const Value(0),
            ),
          );

      // Cloud delivers an older version
      fakeFirestore.emitUserTrips([
        {
          'id': 'trip_lww',
          'title': 'Stale Remote Title',
          'ownerId': currentUserId,
          'sharing': 'group',
          'updatedAt': oldTimestamp,
        }
      ]);

      await Future.delayed(const Duration(milliseconds: 100));

      final localTrip = await (db.select(db.trips)..where((t) => t.id.equals('trip_lww'))).getSingle();
      expect(localTrip.title, 'Local Newer Title'); // Local was preserved!
    });
  });

  group('SyncEngineServiceV2 - shareTrip', () {
    test('converts private trip to shared group and initializes cloud document without uploading personal photos', () async {
      final now = DateTime.now();

      // Create private trip with day, stop, schedule item
      await db.into(db.trips).insert(
            TripsCompanion.insert(
              id: 'trip_private',
              title: 'Secret Pilgrimage',
              ownerId: currentUserId,
              sharing: const Value('private'),
              updatedAt: Value(now),
              syncStatus: const Value(0),
            ),
          );

      await db.into(db.tripDays).insert(
            TripDaysCompanion.insert(
              id: 'day_p',
              tripId: 'trip_private',
              sortKey: 'a0',
              syncStatus: const Value(0),
            ),
          );

      await db.into(db.stops).insert(
            StopsCompanion.insert(
              id: 'stop_p',
              tripId: 'trip_private',
              placeKey: 'anitabi:77',
              name: 'Private Shrine Spot',
              lat: 35.0,
              lng: 135.0,
              addedBy: currentUserId,
              syncStatus: const Value(0),
            ),
          );

      await db.into(db.scheduleItems).insert(
            ScheduleItemsCompanion.insert(
              id: 'item_p',
              tripId: 'trip_private',
              stopId: 'stop_p',
              dayId: 'day_p',
              sortKey: 'a0',
              syncStatus: const Value(0),
            ),
          );

      // Create personal photo in personal layer
      await db.into(db.places).insert(
            PlacesCompanion.insert(
              placeKey: 'anitabi:77',
              name: 'Private Shrine Spot',
              lat: 35.0,
              lng: 135.0,
            ),
          );

      await db.into(db.photos).insert(
            PhotosCompanion.insert(
              id: 'personal_photo_1',
              placeKey: 'anitabi:77',
              localPath: '/local/storage/shrine.jpg',
              tripId: const Value('trip_private'),
            ),
          );

      syncEngine.startSync();
      await syncEngine.shareTrip('trip_private');

      // Wait for debounced push to complete
      for (var i = 0; i < 20; i++) {
        if (fakeFirestore.trips.containsKey('trip_private')) break;
        await Future.delayed(const Duration(milliseconds: 100));
      }

      final updatedTrip = await (db.select(db.trips)..where((t) => t.id.equals('trip_private'))).getSingle();
      expect(updatedTrip.sharing, 'group');
      expect(fakeFirestore.trips.containsKey('trip_private'), isTrue);
      expect(fakeFirestore.trips['trip_private']!['sharing'], 'group');

      expect(fakeFirestore.tripDays['trip_private']?['day_p'], isNotNull);
      expect(fakeFirestore.tripStops['trip_private']?['stop_p'], isNotNull);
      expect(fakeFirestore.tripScheduleItems['trip_private']?['item_p'], isNotNull);

      // Personal photos are never uploaded or referenced in cloud trip
      expect(fakeFirestore.trips['trip_private']!.containsKey('photos'), isFalse);
    });

    test('re-joining a shared group trip reconnects a leftover private local copy and resumes subcollection sync', () async {
      syncEngine.startSync();

      final t1 = DateTime(2026, 11, 1, 10, 0);
      final t2 = DateTime(2026, 11, 2, 12, 0);

      // 1. User previously had this trip converted to private after leaving/unsharing
      await db.into(db.trips).insert(
            TripsCompanion.insert(
              id: 'trip_rejoin_test',
              title: 'Old Private Leftover',
              ownerId: currentUserId,
              sharing: const Value('private'),
              updatedAt: Value(t1),
              syncStatus: const Value(0),
            ),
          );

      // Verify it starts as private
      var localTrip = await (db.select(db.trips)..where((t) => t.id.equals('trip_rejoin_test'))).getSingle();
      expect(localTrip.sharing, equals('private'));

      // 2. User re-joins via invite: server emits group trip with currentUserId in members list
      fakeFirestore.emitUserTrips([
        {
          'id': 'trip_rejoin_test',
          'title': 'Bob Shared Trip Rejoined',
          'ownerId': 'user_bob',
          'sharing': 'group',
          'dayCount': 2,
          'members': ['user_bob', currentUserId],
          'updatedAt': t2,
        }
      ], isFromCache: false);

      // Allow async chain to process trip and attach subcollection watchers
      await Future.delayed(const Duration(milliseconds: 100));

      // 3. Server also emits new subcollection days for the rejoined trip
      fakeFirestore.emitDays('trip_rejoin_test', [
        {
          'id': 'day_rejoined_1',
          'tripId': 'trip_rejoin_test',
          'sortKey': 'a0',
          'date': '2026-11-05',
          'updatedAt': t2,
        }
      ]);

      await Future.delayed(const Duration(milliseconds: 150));

      // 4. Assert: Local trip must now be reconnected to group and owned by user_bob
      localTrip = await (db.select(db.trips)..where((t) => t.id.equals('trip_rejoin_test'))).getSingle();
      expect(localTrip.sharing, equals('group'));
      expect(localTrip.ownerId, equals('user_bob'));
      expect(localTrip.title, equals('Bob Shared Trip Rejoined'));

      // 5. Assert: Subcollection sync was resumed and the day was applied
      final localDays = await (db.select(db.tripDays)..where((d) => d.tripId.equals('trip_rejoin_test'))).get();
      expect(localDays.length, equals(1));
      expect(localDays.first.id, equals('day_rejoined_1'));
    });

    test('re-joining a shared group trip forks the leftover private copy if it has dirty changes made while away', () async {
      syncEngine.startSync();

      final t1 = DateTime(2026, 11, 1, 10, 0);
      final t2 = DateTime(2026, 11, 2, 12, 0);

      // 1. User previously had this trip converted to private after leaving
      await db.into(db.trips).insert(
            TripsCompanion.insert(
              id: 'trip_fork_test',
              title: 'Kyoto Journey',
              ownerId: currentUserId,
              sharing: const Value('private'),
              updatedAt: Value(t1),
              syncStatus: const Value(0),
            ),
          );

      // User modified a stop while away (dirty: syncStatus = 1)
      await db.into(db.stops).insert(
            StopsCompanion.insert(
              id: 'stop_modified_away',
              tripId: 'trip_fork_test',
              placeKey: 'anitabi:uji_bridge',
              name: 'Uji Bridge',
              lat: 34.89,
              lng: 135.80,
              note: const Value('My private note written while away'),
              addedBy: currentUserId,
              updatedAt: Value(t1),
              syncStatus: const Value(1),
            ),
          );

      // User also added a new spot while away (dirty: syncStatus = 1)
      await db.into(db.stops).insert(
            StopsCompanion.insert(
              id: 'stop_added_away',
              tripId: 'trip_fork_test',
              placeKey: 'anitabi:byodoin',
              name: 'Byodoin Temple',
              lat: 34.88,
              lng: 135.81,
              note: const Value('Extra spot I wanted to visit'),
              addedBy: currentUserId,
              updatedAt: Value(t1),
              syncStatus: const Value(1),
            ),
          );

      // 2. User re-joins via invite: server emits group trip owned by Bob
      fakeFirestore.emitUserTrips([
        {
          'id': 'trip_fork_test',
          'title': 'Kyoto Journey Shared',
          'ownerId': 'user_bob',
          'sharing': 'group',
          'dayCount': 1,
          'members': ['user_bob', currentUserId],
          'updatedAt': t2,
        }
      ], isFromCache: false);

      // Allow async chain to process trip, fork the dirty copy, and attach subcollection watchers
      await Future.delayed(const Duration(milliseconds: 150));

      // Server emits Bob's cloud stops for the shared trip
      fakeFirestore.emitStops('trip_fork_test', [
        {
          'id': 'stop_shared_1',
          'tripId': 'trip_fork_test',
          'placeKey': 'anitabi:uji_bridge',
          'name': 'Uji Bridge (Official)',
          'lat': 34.89,
          'lng': 135.80,
          'note': 'Official group note from Bob',
          'addedBy': 'user_bob',
          'updatedAt': t2,
        }
      ]);

      await Future.delayed(const Duration(milliseconds: 250));

      // 3. Assert: The shared group trip exists with clean cloud state
      final sharedTrip = await (db.select(db.trips)..where((t) => t.id.equals('trip_fork_test'))).getSingle();
      expect(sharedTrip.sharing, equals('group'));
      expect(sharedTrip.ownerId, equals('user_bob'));
      expect(sharedTrip.title, equals('Kyoto Journey Shared'));

      // The shared trip has only the cloud's stops; local dirty edits were NOT pushed or mixed into it
      final sharedStops = await (db.select(db.stops)..where((s) => s.tripId.equals('trip_fork_test'))).get();
      expect(sharedStops.length, equals(1));
      expect(sharedStops.first.id, equals('stop_shared_1'));
      expect(sharedStops.first.note, equals('Official group note from Bob'));

      // 4. Assert: The user's private copy was forked into a separate private trip with zero data loss
      final allTrips = await db.select(db.trips).get();
      final forkedTrip = allTrips.firstWhere((t) => t.id != 'trip_fork_test');
      expect(forkedTrip.title, equals('Kyoto Journey (your copy)'));
      expect(forkedTrip.sharing, equals('private'));
      expect(forkedTrip.ownerId, equals(currentUserId));

      // The forked trip contains both of the user's private stops
      final forkedStops = await (db.select(db.stops)..where((s) => s.tripId.equals(forkedTrip.id))).get();
      expect(forkedStops.length, equals(2));
      final modifiedStop = forkedStops.firstWhere((s) => s.placeKey == 'anitabi:uji_bridge');
      expect(modifiedStop.note, equals('My private note written while away'));
      final addedStop = forkedStops.firstWhere((s) => s.placeKey == 'anitabi:byodoin');
      expect(addedStop.name, equals('Byodoin Temple'));
    });
  });

  // The downstream trips listener serializes snapshots through a Future chain.
  // A single exception escaping one link would leave the chain errored, and
  // every later `.then` would be skipped: downstream sync dies silently until
  // the app restarts. These tests feed malformed remote docs to make sure one
  // bad document can never stop later snapshots from being applied.
  group('SyncEngineServiceV2 - Downstream chain resilience', () {
    Future<Trip?> pollTrip(String id) async {
      for (var i = 0; i < 40; i++) {
        final t = await (db.select(db.trips)..where((t) => t.id.equals(id))).getSingleOrNull();
        if (t != null) return t;
        await Future.delayed(const Duration(milliseconds: 25));
      }
      return null;
    }

    Map<String, dynamic> validTrip(String id) => {
          'id': id,
          'title': 'Valid $id',
          'ownerId': 'user_bob',
          'sharing': 'group',
          'dayCount': 1,
          'updatedAt': DateTime(2026, 11, 1, 10),
        };

    test('a snapshot with a non-string trip id does not stop later snapshots', () async {
      syncEngine.startSync();

      // Malformed doc: `id` is an int, not a String.
      fakeFirestore.emitUserTrips([
        {'id': 123, 'title': 'Corrupt', 'ownerId': 'user_bob', 'sharing': 'group'},
      ]);
      await Future.delayed(const Duration(milliseconds: 50));

      fakeFirestore.emitUserTrips([validTrip('trip_after_corrupt')]);

      expect(await pollTrip('trip_after_corrupt'), isNotNull,
          reason: 'downstream chain must survive a malformed snapshot');
    });

    test('a malformed doc does not block valid docs in the same snapshot', () async {
      syncEngine.startSync();

      fakeFirestore.emitUserTrips([
        {'id': 456, 'title': 'Corrupt', 'ownerId': 'user_bob', 'sharing': 'group'},
        validTrip('trip_same_snapshot'),
      ]);

      expect(await pollTrip('trip_same_snapshot'), isNotNull);
    });

    test('docs with a missing or empty id are skipped and later snapshots still apply', () async {
      syncEngine.startSync();

      fakeFirestore.emitUserTrips([
        {'title': 'No id at all', 'ownerId': 'user_bob', 'sharing': 'group'},
        {'id': '', 'title': 'Empty id', 'ownerId': 'user_bob', 'sharing': 'group'},
      ]);
      await Future.delayed(const Duration(milliseconds: 50));

      fakeFirestore.emitUserTrips([validTrip('trip_after_missing_id')]);
      expect(await pollTrip('trip_after_missing_id'), isNotNull);

      final all = await db.select(db.trips).get();
      expect(all.map((t) => t.id), isNot(contains('')));
    });
  });

  group('SyncEngineServiceV2 - Stage 2 Security & Lifecycle Hardening', () {
    test('stale remote deletedAt snapshot does not overwrite a locally restored live trip', () async {
      syncEngine.startSync();
      final tOldDelete = DateTime(2026, 11, 1, 10);
      final tNewRestore = DateTime(2026, 11, 1, 12);

      await db.into(db.trips).insert(
            TripsCompanion.insert(
              id: 'trip_restored_local',
              title: 'Restored Trip',
              ownerId: currentUserId,
              sharing: const Value('group'),
              updatedAt: Value(tNewRestore),
              deletedAt: const Value(null),
              syncStatus: const Value(0),
            ),
          );

      fakeFirestore.emitUserTrips([
        {
          'id': 'trip_restored_local',
          'title': 'Restored Trip',
          'ownerId': currentUserId,
          'sharing': 'group',
          'updatedAt': tOldDelete,
          'deletedAt': tOldDelete,
        }
      ]);
      await Future.delayed(const Duration(milliseconds: 100));

      final trip = await (db.select(db.trips)..where((t) => t.id.equals('trip_restored_local'))).getSingle();
      expect(trip.deletedAt, isNull);
      expect(trip.updatedAt, tNewRestore);
    });

    test('convertCollaboratorTripToPrivate preserves historically deleted and merged rows while un-deleting trip-deleted rows', () async {
      syncEngine.startSync();
      final tCreate = DateTime(2026, 11, 1, 10);
      final tHistoricDelete = DateTime(2026, 11, 2, 10);
      final tOwnerTripDelete = DateTime(2026, 11, 3, 10);

      await db.into(db.trips).insert(
            TripsCompanion.insert(
              id: 'trip_col_copy',
              title: 'Collab Trip',
              ownerId: 'user_bob',
              sharing: const Value('group'),
              updatedAt: Value(tCreate),
              syncStatus: const Value(0),
            ),
          );
      await db.into(db.stops).insert(
            StopsCompanion.insert(
              id: 'stop_kept',
              tripId: 'trip_col_copy',
              placeKey: 'anitabi:1',
              name: 'Kept Stop',
              lat: 35.0,
              lng: 135.0,
              addedBy: 'user_bob',
              updatedAt: Value(tCreate),
            ),
          );
      await db.into(db.stops).insert(
            StopsCompanion.insert(
              id: 'stop_historic_trash',
              tripId: 'trip_col_copy',
              placeKey: 'anitabi:2',
              name: 'Historic Trash',
              lat: 35.0,
              lng: 135.0,
              addedBy: 'user_bob',
              updatedAt: Value(tHistoricDelete),
              deletedAt: Value(tHistoricDelete),
            ),
          );
      await db.into(db.stops).insert(
            StopsCompanion.insert(
              id: 'stop_merged_away',
              tripId: 'trip_col_copy',
              placeKey: 'anitabi:3',
              name: 'Merged Stop',
              lat: 35.0,
              lng: 135.0,
              addedBy: 'user_bob',
              mergedInto: const Value('stop_kept'),
              updatedAt: Value(tOwnerTripDelete),
              deletedAt: Value(tOwnerTripDelete),
            ),
          );
      await db.into(db.stops).insert(
            StopsCompanion.insert(
              id: 'stop_trip_deleted',
              tripId: 'trip_col_copy',
              placeKey: 'anitabi:4',
              name: 'Deleted With Trip',
              lat: 35.0,
              lng: 135.0,
              addedBy: 'user_bob',
              updatedAt: Value(tOwnerTripDelete),
              deletedAt: Value(tOwnerTripDelete),
            ),
          );

      fakeFirestore.emitUserTrips([
        {
          'id': 'trip_col_copy',
          'title': 'Collab Trip',
          'ownerId': 'user_bob',
          'sharing': 'group',
          'updatedAt': tOwnerTripDelete,
          'deletedAt': tOwnerTripDelete,
        }
      ]);
      await Future.delayed(const Duration(milliseconds: 120));

      final stops = {
        for (final s in await (db.select(db.stops)..where((s) => s.tripId.equals('trip_col_copy'))).get()) s.id: s,
      };
      expect(stops['stop_historic_trash']!.deletedAt, isNotNull);
      expect(stops['stop_merged_away']!.deletedAt, isNotNull);
      expect(stops['stop_trip_deleted']!.deletedAt, isNull);
    });

    test('pending remote subcollections are scoped by trusted tripId and cleared on stopSync', () async {
      syncEngine.startSync();
      final t1 = DateTime(2026, 11, 1, 10);

      // Start watching trip_a cleanly first
      fakeFirestore.emitUserTrips([
        {'id': 'trip_a', 'title': 'Trip A', 'ownerId': 'user_bob', 'sharing': 'group', 'updatedAt': t1},
      ]);
      await Future.delayed(const Duration(milliseconds: 80));

      // Inject a buffered item under trip_a stream whose body claims tripId = 'trip_b'
      // before day_a exists locally on trip_a.
      fakeFirestore.emitScheduleItems('trip_a', [
        {
          'id': 'item_cross',
          'tripId': 'trip_b',
          'dayId': 'day_missing',
          'stopId': 'stop_missing',
          'sortKey': 'a0',
          'updatedAt': t1,
        }
      ]);
      await Future.delayed(const Duration(milliseconds: 80));

      // Now trip_b arrives with day_missing and stop_missing — item_cross from trip_a MUST NOT leak into trip_b
      fakeFirestore.emitUserTrips([
        {'id': 'trip_a', 'title': 'Trip A', 'ownerId': 'user_bob', 'sharing': 'group', 'updatedAt': t1},
        {'id': 'trip_b', 'title': 'Trip B', 'ownerId': 'user_bob', 'sharing': 'group', 'updatedAt': t1},
      ]);
      await Future.delayed(const Duration(milliseconds: 80));
      fakeFirestore.emitDays('trip_b', [
        {'id': 'day_missing', 'tripId': 'trip_b', 'sortKey': 'a0', 'updatedAt': t1},
      ]);
      fakeFirestore.emitStops('trip_b', [
        {
          'id': 'stop_missing',
          'tripId': 'trip_b',
          'placeKey': 'anitabi:1',
          'name': 'B Spot',
          'lat': 35.0,
          'lng': 135.0,
          'addedBy': 'user_bob',
          'updatedAt': t1,
        }
      ]);
      await Future.delayed(const Duration(milliseconds: 120));

      final bItems = await (db.select(db.scheduleItems)..where((i) => i.tripId.equals('trip_b'))).get();
      expect(bItems, isEmpty);

      syncEngine.stopSync();
      expect(syncEngine.consecutiveOfflineFailures, 0);
    });

    test('offline push increments exponential backoff counter and permanent errors set error status without retrying', () async {
      fakeFirestore.failCommit = true;
      syncEngine.startSync();

      await db.into(db.trips).insert(
            TripsCompanion.insert(
              id: 'trip_backoff',
              title: 'Backoff Trip',
              ownerId: currentUserId,
              sharing: const Value('group'),
              syncStatus: const Value(1),
            ),
          );

      for (var i = 0; i < 30; i++) {
        if (syncEngine.getTripSyncStatus('trip_backoff') == TripSyncStatus.offline) break;
        await Future.delayed(const Duration(milliseconds: 50));
      }
      expect(syncEngine.getTripSyncStatus('trip_backoff'), TripSyncStatus.offline);
      expect(syncEngine.consecutiveOfflineFailures, greaterThanOrEqualTo(1));

      // Succeeding clears consecutiveOfflineFailures
      fakeFirestore.failCommit = false;
      for (var i = 0; i < 40; i++) {
        if (syncEngine.getTripSyncStatus('trip_backoff') == TripSyncStatus.synced) break;
        await Future.delayed(const Duration(milliseconds: 50));
      }
      expect(syncEngine.getTripSyncStatus('trip_backoff'), TripSyncStatus.synced);
      expect(syncEngine.consecutiveOfflineFailures, 0);

      // Truly permanent errors (permission-denied / invalid-argument) set TripSyncStatus.error without retry
      fakeFirestore.commitError = Exception('[cloud_firestore/permission-denied] rules denied');
      await (db.update(db.trips)..where((t) => t.id.equals('trip_backoff'))).write(
        TripsCompanion(
          title: const Value('Perm Error'),
          updatedAt: Value(DateTime.now()),
          syncStatus: const Value(1),
        ),
      );
      for (var i = 0; i < 30; i++) {
        if (syncEngine.getTripSyncStatus('trip_backoff') == TripSyncStatus.error) break;
        await Future.delayed(const Duration(milliseconds: 50));
      }
      expect(syncEngine.getTripSyncStatus('trip_backoff'), TripSyncStatus.error);
      expect(syncEngine.consecutiveOfflineFailures, 0);
    });

    test('treats unauthenticated, not-found, and failed-precondition as transient and retries to synced', () async {
      syncEngine.startSync();
      for (final code in ['unauthenticated', 'not-found', 'failed-precondition']) {
        final tripId = 'trip_transient_$code';
        fakeFirestore.commitError = Exception('[cloud_firestore/$code] transient');
        await db.into(db.trips).insert(
              TripsCompanion.insert(
                id: tripId,
                title: 'Transient $code',
                ownerId: currentUserId,
                sharing: const Value('group'),
                syncStatus: const Value(1),
              ),
            );

        for (var i = 0; i < 40; i++) {
          if (syncEngine.getTripSyncStatus(tripId) == TripSyncStatus.offline) break;
          await Future.delayed(const Duration(milliseconds: 50));
        }
        expect(syncEngine.getTripSyncStatus(tripId), TripSyncStatus.offline, reason: '$code should remain retryable');
        expect(syncEngine.consecutiveOfflineFailures, greaterThanOrEqualTo(1));

        fakeFirestore.commitError = null;
        for (var i = 0; i < 60; i++) {
          if (syncEngine.getTripSyncStatus(tripId) == TripSyncStatus.synced) break;
          await Future.delayed(const Duration(milliseconds: 50));
        }
        expect(syncEngine.getTripSyncStatus(tripId), TripSyncStatus.synced, reason: '$code should recover on retry');
        expect(syncEngine.consecutiveOfflineFailures, 0);
      }
    });

    test('days transient error clears dead watcher & arriving state, then watchUserTrips resubscribes days without duplicating siblings', () async {
      final engine = SyncEngineServiceV2(
        localDb: db,
        firestoreSync: fakeFirestore,
        currentUserId: currentUserId,
        subcollectionRetryBaseDelay: const Duration(seconds: 30),
      );
      addTearDown(engine.stopSync);
      engine.startSync();

      const tripId = 'trip_days_transient';
      final t1 = DateTime(2026, 12, 1, 10);
      fakeFirestore.emitUserTrips([
        {'id': tripId, 'title': 'Transient Days', 'ownerId': 'other_user', 'sharing': 'group', 'updatedAt': t1},
      ]);
      await Future.delayed(const Duration(milliseconds: 80));
      expect(fakeFirestore.watchDaysCalls, 1);
      expect(fakeFirestore.watchStopsCalls, 1);
      expect(fakeFirestore.watchItemsCalls, 1);
      expect(engine.isTripArriving(tripId), isTrue);

      // Simulate Firestore closing the days stream on unauthenticated error.
      fakeFirestore.daysControllers[tripId]!
          .addError(Exception('[cloud_firestore/unauthenticated] token refresh'));
      await fakeFirestore.daysControllers[tripId]!.close();
      fakeFirestore.emitStops(tripId, const []);
      fakeFirestore.emitScheduleItems(tripId, const []);
      await Future.delayed(const Duration(milliseconds: 80));

      expect(engine.isTripArriving(tripId), isFalse, reason: 'errored days part counts as finished for arrival');

      // Attach a fresh stream controller and emit watchUserTrips again.
      fakeFirestore.daysControllers[tripId] = StreamController.broadcast();
      fakeFirestore.emitUserTrips([
        {'id': tripId, 'title': 'Transient Days', 'ownerId': 'other_user', 'sharing': 'group', 'updatedAt': t1},
      ]);
      await Future.delayed(const Duration(milliseconds: 80));

      expect(fakeFirestore.watchDaysCalls, 2);
      expect(fakeFirestore.watchStopsCalls, 1, reason: 'healthy sibling stops listener stays single');
      expect(fakeFirestore.watchItemsCalls, 1, reason: 'healthy sibling items listener stays single');

      fakeFirestore.emitDays(tripId, [
        {'id': 'd1', 'tripId': tripId, 'sortKey': 'a0', 'title': 'Recovered Day', 'updatedAt': t1},
      ]);
      await Future.delayed(const Duration(milliseconds: 80));

      final rows = await (db.select(db.tripDays)..where((d) => d.tripId.equals(tripId))).get();
      expect(rows.map((d) => d.title).toList(), ['Recovered Day']);
    });

    test('non-days transient subcollection error auto-resubscribes on backoff even when trip list stays quiet', () async {
      final engine = SyncEngineServiceV2(
        localDb: db,
        firestoreSync: fakeFirestore,
        currentUserId: currentUserId,
        subcollectionRetryBaseDelay: const Duration(milliseconds: 50),
      );
      addTearDown(engine.stopSync);
      engine.startSync();

      const tripId = 'trip_stops_backoff';
      final t1 = DateTime(2026, 12, 1, 10);
      fakeFirestore.emitUserTrips([
        {'id': tripId, 'title': 'Quiet Backoff', 'ownerId': 'other_user', 'sharing': 'group', 'updatedAt': t1},
      ]);
      await Future.delayed(const Duration(milliseconds: 80));
      expect(fakeFirestore.watchStopsCalls, 1);

      // Prepare fresh stops stream before closing errored one so backoff attaches cleanly.
      final oldStops = fakeFirestore.stopsControllers[tripId]!;
      oldStops.addError(Exception('[cloud_firestore/unauthenticated] transient'));
      await oldStops.close();
      fakeFirestore.stopsControllers[tripId] = StreamController.broadcast();

      for (var i = 0; i < 30; i++) {
        if (fakeFirestore.watchStopsCalls >= 2) break;
        await Future.delayed(const Duration(milliseconds: 25));
      }
      expect(fakeFirestore.watchStopsCalls, 2);
      expect(fakeFirestore.watchDaysCalls, 1);

      fakeFirestore.emitStops(tripId, [
        {
          'id': 's1',
          'tripId': tripId,
          'placeKey': 'anitabi:9',
          'name': 'Recovered Stop',
          'lat': 35.0,
          'lng': 135.0,
          'addedBy': 'other_user',
          'updatedAt': t1,
        },
      ]);
      await Future.delayed(const Duration(milliseconds: 80));

      final stops = await (db.select(db.stops)..where((s) => s.tripId.equals(tripId))).get();
      expect(stops.map((s) => s.name).toList(), ['Recovered Stop']);
    });

    test('permanent subcollection error skips quiet retry and cancels retry timer on stopSync', () async {
      final engine = SyncEngineServiceV2(
        localDb: db,
        firestoreSync: fakeFirestore,
        currentUserId: currentUserId,
        subcollectionRetryBaseDelay: const Duration(milliseconds: 40),
      );
      addTearDown(engine.stopSync);
      engine.startSync();

      const tripPerm = 'trip_perm_error';
      final t1 = DateTime(2026, 12, 1, 10);
      fakeFirestore.emitUserTrips([
        {'id': tripPerm, 'title': 'Perm Trip', 'ownerId': 'other_user', 'sharing': 'group', 'updatedAt': t1},
      ]);
      await Future.delayed(const Duration(milliseconds: 60));
      final initialDaysCalls = fakeFirestore.watchDaysCalls;

      fakeFirestore.daysControllers[tripPerm]!
          .addError(Exception('[cloud_firestore/permission-denied] denied'));
      await fakeFirestore.daysControllers[tripPerm]!.close();
      fakeFirestore.emitStops(tripPerm, const []);
      fakeFirestore.emitScheduleItems(tripPerm, const []);
      await Future.delayed(const Duration(milliseconds: 120));

      expect(engine.isTripArriving(tripPerm), isFalse);
      expect(fakeFirestore.watchDaysCalls, initialDaysCalls, reason: 'permanent errors must not backoff-retry quietly');

      // Explicit watchUserTrips snapshot still re-subscribes if rules access is restored later.
      fakeFirestore.daysControllers[tripPerm] = StreamController.broadcast();
      fakeFirestore.emitUserTrips([
        {'id': tripPerm, 'title': 'Perm Trip', 'ownerId': 'other_user', 'sharing': 'group', 'updatedAt': t1},
      ]);
      await Future.delayed(const Duration(milliseconds: 60));
      expect(fakeFirestore.watchDaysCalls, initialDaysCalls + 1);

      // Stopping engine cancels any pending transient retry timer cleanly.
      fakeFirestore.daysControllers[tripPerm]!
          .addError(Exception('[cloud_firestore/unauthenticated] transient'));
      await fakeFirestore.daysControllers[tripPerm]!.close();
      await Future.delayed(const Duration(milliseconds: 10));
      final callsBeforeStop = fakeFirestore.watchDaysCalls;
      engine.stopSync();
      await Future.delayed(const Duration(milliseconds: 100));
      expect(fakeFirestore.watchDaysCalls, callsBeforeStop);
    });

    test('healthy sibling snapshots do not reset failing stream backoff, and early recovery clears stale retry timer', () async {
      final engine = SyncEngineServiceV2(
        localDb: db,
        firestoreSync: fakeFirestore,
        currentUserId: currentUserId,
        subcollectionRetryBaseDelay: const Duration(milliseconds: 80),
      );
      addTearDown(engine.stopSync);
      engine.startSync();

      const tripId = 'trip_per_stream_backoff';
      final t1 = DateTime(2026, 12, 1, 10);
      fakeFirestore.emitUserTrips([
        {'id': tripId, 'title': 'Per-stream Backoff', 'ownerId': 'other_user', 'sharing': 'group', 'updatedAt': t1},
      ]);
      await Future.delayed(const Duration(milliseconds: 40));
      expect(fakeFirestore.watchStopsCalls, 1);

      // Fail stops stream twice (attempt 0 -> 80ms, attempt 1 -> 160ms, attempt 2 -> 320ms)
      // while healthy days snapshots keep arriving in between.
      for (var round = 0; round < 2; round++) {
        final targetCalls = fakeFirestore.watchStopsCalls + 1;
        final erroredStops = fakeFirestore.stopsControllers[tripId]!;
        fakeFirestore.stopsControllers[tripId] = StreamController.broadcast();
        erroredStops.addError(Exception('[cloud_firestore/failed-precondition] transient'));
        await erroredStops.close();

        // Healthy sibling snapshot on days must not reset stops' retry attempt counter.
        fakeFirestore.emitDays(tripId, [
          {'id': 'd1', 'tripId': tripId, 'sortKey': 'a0', 'title': 'Healthy $round', 'updatedAt': t1},
        ]);

        for (var i = 0; i < 40; i++) {
          if (fakeFirestore.watchStopsCalls >= targetCalls) break;
          await Future.delayed(const Duration(milliseconds: 15));
        }
        expect(fakeFirestore.watchStopsCalls, targetCalls);
      }

      // Now stops is at attempt 2 (320ms delay). Emit another error so a 320ms timer is pending,
      // then recover early via watchUserTrips (which must cancel the 320ms timer).
      final thirdStops = fakeFirestore.stopsControllers[tripId]!;
      fakeFirestore.stopsControllers[tripId] = StreamController.broadcast();
      thirdStops.addError(Exception('[cloud_firestore/failed-precondition] transient'));
      await thirdStops.close();
      await Future.delayed(const Duration(milliseconds: 15));

      fakeFirestore.emitUserTrips([
        {'id': tripId, 'title': 'Per-stream Backoff', 'ownerId': 'other_user', 'sharing': 'group', 'updatedAt': t1},
      ]);
      await Future.delayed(const Duration(milliseconds: 40));
      final callsAfterEarlyRecovery = fakeFirestore.watchStopsCalls;

      // Fail stops immediately after early recovery; because the stale timer was cancelled,
      // the new failure schedules a fresh retry (instead of being ignored by an old timer).
      final fourthStops = fakeFirestore.stopsControllers[tripId]!;
      fakeFirestore.stopsControllers[tripId] = StreamController.broadcast();
      fourthStops.addError(Exception('[cloud_firestore/failed-precondition] transient'));
      await fourthStops.close();

      // Wait long enough for the 320ms backoff (even if not yet reset) to fire.
      for (var i = 0; i < 50; i++) {
        if (fakeFirestore.watchStopsCalls > callsAfterEarlyRecovery) break;
        await Future.delayed(const Duration(milliseconds: 15));
      }
      expect(fakeFirestore.watchStopsCalls, callsAfterEarlyRecovery + 1);
    });

    test('cached days snapshot before error does not reset retry backoff, while server snapshot does', () async {
      final engine = SyncEngineServiceV2(
        localDb: db,
        firestoreSync: fakeFirestore,
        currentUserId: currentUserId,
        subcollectionRetryBaseDelay: const Duration(milliseconds: 25),
      );
      addTearDown(engine.stopSync);

      var emitServerSnapshot = false;
      StreamController<List<Map<String, dynamic>>>? activeController;
      fakeFirestore.onWatchDays = (tripId) {
        final ctrl = StreamController<List<Map<String, dynamic>>>.broadcast();
        activeController = ctrl;
        scheduleMicrotask(() {
          if (ctrl.isClosed) return;
          if (emitServerSnapshot) {
            ctrl.add(RemoteDocList(const [], isFromCache: false));
          } else {
            ctrl.add(RemoteDocList(const [], isFromCache: true));
            ctrl.addError(Exception('[cloud_firestore/unauthenticated] transient'));
            ctrl.close();
          }
        });
        return ctrl.stream;
      };

      engine.startSync();
      const tripId = 'trip_days_cache_backoff';
      final t1 = DateTime(2026, 12, 1, 10);
      fakeFirestore.emitUserTrips([
        {'id': tripId, 'title': 'Cache Backoff Days', 'ownerId': 'other_user', 'sharing': 'group', 'updatedAt': t1},
      ]);

      // Over 450ms with 25ms base delay:
      // - growing backoff (25 -> 50 -> 100 -> 200 -> 400ms) yields ~5 calls
      // - broken cache reset (25ms forever) would yield ~15+ calls
      await Future.delayed(const Duration(milliseconds: 450));
      expect(fakeFirestore.watchDaysCalls, greaterThanOrEqualTo(3));
      expect(fakeFirestore.watchDaysCalls, lessThanOrEqualTo(6));

      // Now deliver a server snapshot (isFromCache: false), which must reset backoff to 25ms.
      emitServerSnapshot = true;
      fakeFirestore.emitUserTrips([
        {'id': tripId, 'title': 'Cache Backoff Days', 'ownerId': 'other_user', 'sharing': 'group', 'updatedAt': t1},
      ]);
      await Future.delayed(const Duration(milliseconds: 40));
      final callsBeforeError = fakeFirestore.watchDaysCalls;
      expect(activeController, isNotNull);

      final sw = Stopwatch()..start();
      activeController!.addError(Exception('[cloud_firestore/unauthenticated] transient'));
      await activeController!.close();
      for (var i = 0; i < 40; i++) {
        if (fakeFirestore.watchDaysCalls > callsBeforeError) break;
        await Future.delayed(const Duration(milliseconds: 10));
      }
      sw.stop();
      expect(fakeFirestore.watchDaysCalls, greaterThan(callsBeforeError));
      expect(sw.elapsedMilliseconds, lessThan(200), reason: 'server snapshot must reset backoff to base delay');
    });

    test('cached photos snapshot before error does not reset retry backoff, while server snapshot does', () async {
      final engine = SyncEngineServiceV2(
        localDb: db,
        firestoreSync: fakeFirestore,
        currentUserId: currentUserId,
        subcollectionRetryBaseDelay: const Duration(milliseconds: 25),
      );
      addTearDown(engine.stopSync);

      var emitServerSnapshot = false;
      StreamController<TripPhotosSnapshot>? activeController;
      fakeFirestore.onWatchPhotosSnapshot = (tripId) {
        final ctrl = StreamController<TripPhotosSnapshot>.broadcast();
        activeController = ctrl;
        scheduleMicrotask(() {
          if (ctrl.isClosed) return;
          if (emitServerSnapshot) {
            ctrl.add(const TripPhotosSnapshot(photos: [], isFromCache: false));
          } else {
            ctrl.add(const TripPhotosSnapshot(photos: [], isFromCache: true));
            ctrl.addError(Exception('[cloud_firestore/unauthenticated] transient'));
            ctrl.close();
          }
        });
        return ctrl.stream;
      };

      engine.startSync();
      const tripId = 'trip_photos_cache_backoff';
      final t1 = DateTime(2026, 12, 1, 10);
      fakeFirestore.emitUserTrips([
        {'id': tripId, 'title': 'Cache Backoff Photos', 'ownerId': 'other_user', 'sharing': 'group', 'updatedAt': t1},
      ]);

      await Future.delayed(const Duration(milliseconds: 450));
      expect(fakeFirestore.watchPhotosCalls, greaterThanOrEqualTo(3));
      expect(fakeFirestore.watchPhotosCalls, lessThanOrEqualTo(6));

      emitServerSnapshot = true;
      fakeFirestore.emitUserTrips([
        {'id': tripId, 'title': 'Cache Backoff Photos', 'ownerId': 'other_user', 'sharing': 'group', 'updatedAt': t1},
      ]);
      await Future.delayed(const Duration(milliseconds: 40));
      final callsBeforeError = fakeFirestore.watchPhotosCalls;
      expect(activeController, isNotNull);

      final sw = Stopwatch()..start();
      activeController!.addError(Exception('[cloud_firestore/unauthenticated] transient'));
      await activeController!.close();
      for (var i = 0; i < 40; i++) {
        if (fakeFirestore.watchPhotosCalls > callsBeforeError) break;
        await Future.delayed(const Duration(milliseconds: 10));
      }
      sw.stop();
      expect(fakeFirestore.watchPhotosCalls, greaterThan(callsBeforeError));
      expect(sw.elapsedMilliseconds, lessThan(200), reason: 'server snapshot must reset backoff to base delay');
    });
  });
}
