import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/features/trip/models/trip_photo.dart';

void main() {
  group('TripPhoto serialization', () {
    test('round-trips via toMap and fromMap with Timestamp fields', () {
      final taken = DateTime(2026, 11, 12, 9, 30, 15);
      final created = DateTime(2026, 11, 12, 10, 0, 0);
      final updated = DateTime(2026, 11, 12, 10, 5, 0);

      final photo = TripPhoto.create(
        id: 'ph_1',
        tripId: 'trip_1',
        placeKey: 'anitabi:100',
        stopId: 'stop_1',
        dayId: 'day_1',
        driveFileId: 'drive_abc',
        caption: 'Evening light on Uji Bridge',
        uploadedBy: 'alice',
        uploadedByName: 'Alice',
        takenAt: taken,
        createdAt: created,
        updatedAt: updated,
      );

      expect(photo.url, 'https://drive.google.com/uc?export=download&id=drive_abc');
      final map = photo.toMap();
      expect(map['createdAt'], isA<Timestamp>());
      expect(map['updatedAt'], isA<Timestamp>());
      expect(map['takenAt'], isA<Timestamp>());

      final decoded = TripPhoto.fromMap(map);
      expect(decoded, equals(photo));
      expect(decoded.displayTime, equals(taken));
    });

    test('fromMap supports DateTime, epoch milliseconds, ISO strings, and optional nulls', () {
      final createdMs = DateTime(2026, 11, 1, 12, 0).millisecondsSinceEpoch;
      final decoded = TripPhoto.fromMap({
        'id': 'ph_2',
        'tripId': 'trip_1',
        'driveFileId': 'drive_xyz',
        'uploadedBy': 'bob',
        'createdAt': createdMs,
        'updatedAt': '2026-11-01T13:00:00.000',
      });

      expect(decoded.id, 'ph_2');
      expect(decoded.url, 'https://drive.google.com/uc?export=download&id=drive_xyz');
      expect(decoded.placeKey, isNull);
      expect(decoded.stopId, isNull);
      expect(decoded.dayId, isNull);
      expect(decoded.takenAt, isNull);
      expect(decoded.displayTime, DateTime.fromMillisecondsSinceEpoch(createdMs));
    });
  });

  group('TripPhoto grouping and stop filtering', () {
    TripPhoto makePhoto(
      String id, {
      String? placeKey,
      String? stopId,
      DateTime? takenAt,
      required DateTime createdAt,
    }) => TripPhoto.create(
      id: id,
      tripId: 't1',
      placeKey: placeKey,
      stopId: stopId,
      driveFileId: 'file_$id',
      uploadedBy: 'alice',
      takenAt: takenAt,
      createdAt: createdAt,
    );

    test('groupTripPhotosByDay orders days newest first and photos within day newest first', () {
      final photos = [
        makePhoto('d1_early', createdAt: DateTime(2026, 11, 10, 8, 0)),
        makePhoto('d2_late', takenAt: DateTime(2026, 11, 11, 17, 0), createdAt: DateTime(2026, 11, 10, 9, 0)),
        makePhoto('d1_late', createdAt: DateTime(2026, 11, 10, 15, 0)),
        makePhoto('d2_early', takenAt: DateTime(2026, 11, 11, 9, 0), createdAt: DateTime(2026, 11, 11, 9, 0)),
      ];

      final grouped = groupTripPhotosByDay(photos);
      expect(grouped.map((g) => g.$1).toList(), [
        DateTime(2026, 11, 11),
        DateTime(2026, 11, 10),
      ]);
      expect(grouped[0].$2.map((p) => p.id).toList(), ['d2_late', 'd2_early']);
      expect(grouped[1].$2.map((p) => p.id).toList(), ['d1_late', 'd1_early']);
    });

    test('groupTripPhotosByPlace orders places by newest photo first', () {
      final photos = [
        makePhoto('p1_old', placeKey: 'p1', createdAt: DateTime(2026, 11, 10, 9, 0)),
        makePhoto('p2_new', placeKey: 'p2', createdAt: DateTime(2026, 11, 12, 9, 0)),
        makePhoto('p1_mid', placeKey: 'p1', createdAt: DateTime(2026, 11, 11, 9, 0)),
      ];

      final grouped = groupTripPhotosByPlace(photos);
      expect(grouped.map((g) => g.$1).toList(), ['p2', 'p1']);
      expect(grouped[1].$2.map((p) => p.id).toList(), ['p1_mid', 'p1_old']);
    });

    test('filterTripPhotosForStop matches stopId and placeKey fallback only when stopId is null', () {
      final photos = [
        makePhoto('match_stop', placeKey: 'place_a', stopId: 'stop_1', createdAt: DateTime(2026, 11, 10, 12, 0)),
        makePhoto('match_place_fallback', placeKey: 'place_a', stopId: null, createdAt: DateTime(2026, 11, 10, 14, 0)),
        makePhoto('other_stop_same_place', placeKey: 'place_a', stopId: 'stop_2', createdAt: DateTime(2026, 11, 10, 16, 0)),
        makePhoto('other_place', placeKey: 'place_b', stopId: null, createdAt: DateTime(2026, 11, 10, 18, 0)),
      ];

      final filtered = filterTripPhotosForStop(photos, stopId: 'stop_1', placeKey: 'place_a');
      expect(filtered.map((p) => p.id).toList(), ['match_place_fallback', 'match_stop']);
    });
  });
}
