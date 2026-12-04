import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/core/database/database.dart';
import 'package:trip_planner/features/sync/services/sync_engine_service_v2.dart';
import 'package:trip_planner/features/trip/repositories/trip_repository.dart';

import 'sync_engine_v2_test.dart' show FakeFirestoreSyncV2Service;

void main() {
  test('another account signing in on the same phone does not detach the first account\'s shared trip', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final cloud = FakeFirestoreSyncV2Service();
    final earlier = DateTime(2026, 11, 1, 10);

    // Alice's own shared trip, synced, as it sits in the phone's database and in the cloud.
    await db.into(db.trips).insert(TripsCompanion.insert(
        id: 'uji',
        title: 'Uji',
        ownerId: 'user_alice',
        sharing: const Value('group'),
        updatedAt: Value(earlier),
        syncStatus: const Value(0)));
    cloud.trips['uji'] = {
      'id': 'uji',
      'title': 'Uji',
      'ownerId': 'user_alice',
      'sharing': 'group',
      'dayCount': 1,
      'members': ['user_alice', 'user_carol'],
      'updatedAt': earlier,
    };

    // Alice signs out and Bob signs in. Bob's trip query doesn't include Alice's trip.
    final bob = SyncEngineServiceV2(localDb: db, firestoreSync: cloud, currentUserId: 'user_bob');
    bob.startSync();
    cloud.emitUserTrips([]);
    await Future.delayed(const Duration(milliseconds: 200));
    bob.stopSync();
    var trip = await (db.select(db.trips)..where((t) => t.id.equals('uji'))).getSingle();

    expect(trip.sharing, equals('group'));
    expect(trip.ownerId, equals('user_alice'));

    // Alice signs back in. Her query returns her trip as the cloud has it.
    final alice = SyncEngineServiceV2(localDb: db, firestoreSync: cloud, currentUserId: 'user_alice');
    alice.startSync();
    cloud.emitUserTrips([Map.of(cloud.trips['uji']!)]);
    await Future.delayed(const Duration(milliseconds: 200));
    trip = await (db.select(db.trips)..where((t) => t.id.equals('uji'))).getSingle();

    expect(trip.sharing, equals('group'));
    expect(trip.ownerId, equals('user_alice'));

    // Alice renames her trip.
    await DriftTripRepository(db).updateTrip(
        const TripsCompanion(id: Value('uji'), title: Value('Uji, day 2'), updatedBy: Value('user_alice')));
    await Future.delayed(const Duration(milliseconds: 800));
    alice.stopSync();
    final remote = cloud.trips['uji']!;

    expect(trip.sharing, equals('group'));
    expect(remote['sharing'], equals('group'));
    expect(remote['ownerId'], equals('user_alice'));
  });

  test('another account signing in does not claim or push first account dirty offline tombstones', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final cloud = FakeFirestoreSyncV2Service();
    final earlier = DateTime(2026, 11, 1, 10);

    await db.into(db.trips).insert(TripsCompanion.insert(
        id: 'alice_trip',
        title: 'Alice Trip',
        ownerId: 'user_alice',
        sharing: const Value('group'),
        updatedAt: Value(earlier),
        syncStatus: const Value(0)));
    await db.into(db.stops).insert(StopsCompanion.insert(
        id: 'alice_deleted_stop',
        tripId: 'alice_trip',
        placeKey: 'anitabi:1',
        name: 'Alice Spot',
        lat: 35.0,
        lng: 135.0,
        addedBy: 'user_alice',
        updatedAt: Value(earlier),
        updatedBy: const Value('user_alice'),
        deletedAt: Value(earlier),
        syncStatus: const Value(1)));

    final bob = SyncEngineServiceV2(localDb: db, firestoreSync: cloud, currentUserId: 'user_bob');
    bob.startSync();
    cloud.emitUserTrips([]);
    await Future.delayed(const Duration(milliseconds: 500));
    bob.stopSync();

    final stopAfterBob = await (db.select(db.stops)..where((s) => s.id.equals('alice_deleted_stop'))).getSingle();
    expect(stopAfterBob.updatedBy, equals('user_alice'));
    expect(stopAfterBob.syncStatus, equals(1));
    expect(cloud.tripStops.containsKey('alice_trip'), isFalse);
  });

  test('owner signing back in reclaims shared trip even if another account local private copy has newer updatedAt', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final cloud = FakeFirestoreSyncV2Service();
    final t1 = DateTime(2026, 11, 1, 10);
    final tNewerLocal = DateTime(2026, 11, 5, 12);

    // Local DB has leftover private copy stamped with user_bob and a newer timestamp
    await db.into(db.trips).insert(TripsCompanion.insert(
        id: 'shared_by_alice',
        title: 'Alice Trip (Bob local)',
        ownerId: 'user_bob',
        sharing: const Value('private'),
        updatedAt: Value(tNewerLocal),
        syncStatus: const Value(0)));

    final alice = SyncEngineServiceV2(localDb: db, firestoreSync: cloud, currentUserId: 'user_alice');
    alice.startSync();
    cloud.emitUserTrips([
      {
        'id': 'shared_by_alice',
        'title': 'Alice Shared Trip',
        'ownerId': 'user_alice',
        'sharing': 'group',
        'dayCount': 1,
        'members': ['user_alice', 'user_carol'],
        'updatedAt': t1,
      }
    ]);
    await Future.delayed(const Duration(milliseconds: 200));
    alice.stopSync();

    final reclaimed = await (db.select(db.trips)..where((t) => t.id.equals('shared_by_alice'))).getSingle();
    expect(reclaimed.ownerId, equals('user_alice'));
    expect(reclaimed.sharing, equals('group'));
    expect(reclaimed.title, equals('Alice Shared Trip'));
  });

  test('cached snapshot without currentUserId in members does not poison known server trips', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final cloud = FakeFirestoreSyncV2Service();
    final t1 = DateTime(2026, 11, 1, 10);

    await db.into(db.trips).insert(TripsCompanion.insert(
        id: 'alice_trip',
        title: 'Alice Trip',
        ownerId: 'user_alice',
        sharing: const Value('group'),
        updatedAt: Value(t1),
        syncStatus: const Value(0)));

    final bob = SyncEngineServiceV2(localDb: db, firestoreSync: cloud, currentUserId: 'user_bob');
    bob.startSync();
    // Stale cache doc lacking user_bob in members
    cloud.emitUserTrips([
      {
        'id': 'alice_trip',
        'title': 'Alice Trip',
        'ownerId': 'user_alice',
        'sharing': 'group',
        'members': ['user_alice'],
        'updatedAt': t1,
      }
    ], isFromCache: true);
    await Future.delayed(const Duration(milliseconds: 100));
    // Subsequent server snapshot without alice_trip must NOT convert Alice's trip
    cloud.emitUserTrips([], isFromCache: false);
    await Future.delayed(const Duration(milliseconds: 150));
    bob.stopSync();

    final tripAfter = await (db.select(db.trips)..where((t) => t.id.equals('alice_trip'))).getSingle();
    expect(tripAfter.ownerId, equals('user_alice'));
    expect(tripAfter.sharing, equals('group'));
  });
}
