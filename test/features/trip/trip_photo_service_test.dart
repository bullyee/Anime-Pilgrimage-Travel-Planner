import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;
import 'package:trip_planner/core/database/database.dart';
import 'package:trip_planner/core/providers/database_provider.dart';
import 'package:trip_planner/features/auth/providers/auth_provider.dart';
import 'package:trip_planner/features/library/repositories/place_repository.dart';
import 'package:trip_planner/features/sync/providers/sync_v2_providers.dart';
import 'package:trip_planner/features/sync/services/drive_cleanup_journal.dart';
import 'package:trip_planner/features/sync/services/google_drive_frame_service.dart';
import 'package:trip_planner/features/trip/models/trip_photo.dart';
import 'package:trip_planner/features/trip/providers/trip_photo_providers.dart';
import 'package:trip_planner/features/trip/repositories/trip_repository.dart';
import 'package:trip_planner/features/trip/services/trip_activity_log.dart';
import 'package:trip_planner/features/trip/services/trip_photo_service.dart';

import '../sync/sync_engine_v2_test.dart';

class _RecordingFakeCloud extends FakeFirestoreSyncV2Service {
  bool failRecordPhoto = false;
  int recordPhotoCalls = 0;
  int deletePhotoCalls = 0;

  @override
  Future<void> recordTripPhoto(TripPhoto photo) async {
    recordPhotoCalls++;
    if (failRecordPhoto) {
      throw Exception('Simulated Firestore permission-denied / write failure');
    }
    await super.recordTripPhoto(photo);
  }

  @override
  Future<void> deleteTripPhoto({required String tripId, required String photoId}) async {
    deletePhotoCalls++;
    await super.deleteTripPhoto(tripId: tripId, photoId: photoId);
  }
}

class _FakeDriveBackend {
  final Set<String> files = {'drive_existing'};
  final List<String> deletedIds = [];
  final List<String> uploadedBodies = [];
  final List<Uint8List> uploadedRawRequests = [];
  int uploadCount = 0;
  bool failDelete = false;

  /// Extracts the binary image part from the multipart/related upload body.
  Uint8List uploadedImageBytesAt(int index) {
    final body = uploadedRawRequests[index];
    final marker = utf8.encode('\r\n\r\n');
    // Skip first \r\n\r\n (after JSON part headers), then JSON body, then second \r\n\r\n (after image headers).
    int findHeaderEnd(int start) {
      for (var i = start; i <= body.length - 4; i++) {
        if (body[i] == marker[0] &&
            body[i + 1] == marker[1] &&
            body[i + 2] == marker[2] &&
            body[i + 3] == marker[3]) {
          return i + 4;
        }
      }
      return -1;
    }

    final jsonStart = findHeaderEnd(0);
    final imgStart = findHeaderEnd(jsonStart);
    final closingBoundary = utf8.encode('\r\n--');
    var imgEnd = body.length;
    for (var i = body.length - closingBoundary.length; i >= imgStart; i--) {
      if (body[i] == closingBoundary[0] &&
          body[i + 1] == closingBoundary[1] &&
          body[i + 2] == closingBoundary[2] &&
          body[i + 3] == closingBoundary[3]) {
        imgEnd = i;
        break;
      }
    }
    return Uint8List.sublistView(body, imgStart, imgEnd);
  }

  late final MockClient client = MockClient((req) async {
    if (req.method == 'GET' && req.url.path == '/drive/v3/files') {
      final q = req.url.queryParameters['q'] ?? '';
      final isRoot = q.contains(GoogleDriveFrameService.appFolderName);
      final id = isRoot ? 'root_folder_1' : 'trip_folder_1';
      return http.Response(
        jsonEncode({
          'files': [
            {
              'id': id,
              'permissions': [
                {'type': 'anyone', 'role': 'reader'},
              ],
            },
          ],
        }),
        200,
      );
    }
    if (req.method == 'POST' && req.url.path == '/upload/drive/v3/files') {
      uploadCount++;
      final fileId = 'drive_photo_$uploadCount';
      files.add(fileId);
      uploadedRawRequests.add(Uint8List.fromList(req.bodyBytes));
      uploadedBodies.add(utf8.decode(req.bodyBytes, allowMalformed: true));
      return http.Response(
        jsonEncode({
          'id': fileId,
          'permissions': [
            {'type': 'anyone', 'role': 'reader'},
          ],
        }),
        200,
      );
    }
    if (req.method == 'DELETE' && req.url.path.startsWith('/drive/v3/files/')) {
      if (failDelete) {
        throw http.ClientException('Simulated offline Drive delete error');
      }
      final id = req.url.pathSegments.last;
      deletedIds.add(id);
      if (files.remove(id)) {
        return http.Response('', 204);
      }
      return http.Response('Not found', 404);
    }
    return http.Response('Unexpected ${req.method} ${req.url}', 404);
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  late AppDatabase db;
  late DriftPlaceRepository placeRepo;
  late DriftTripRepository tripRepo;
  late _RecordingFakeCloud cloud;
  late _FakeDriveBackend driveBackend;
  late InMemoryDriveCleanupJournal journal;
  late TripPhotoService service;
  late Map<String, Uint8List> fakeFiles;

  final sampleJpeg = Uint8List.fromList(img.encodeJpg(img.Image(width: 64, height: 48)));

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    placeRepo = DriftPlaceRepository(db);
    tripRepo = DriftTripRepository(db, null, 'alice', placeRepo);
    cloud = _RecordingFakeCloud();
    driveBackend = _FakeDriveBackend();
    journal = InMemoryDriveCleanupJournal();
    fakeFiles = {'/photos/shot_1.jpg': sampleJpeg};

    final driveService = GoogleDriveFrameService(
      client: driveBackend.client,
      getToken: ({bool interactive = true}) async => 'fake_token',
      retryDelays: const [],
      journal: journal,
    );

    service = TripPhotoService(
      db: db,
      firestoreSync: cloud,
      driveService: driveService,
      cleanupJournal: journal,
      readFile: (path) async => fakeFiles[path],
    );

    await db.into(db.places).insert(
          PlacesCompanion.insert(placeKey: 'pl_uji', name: 'Uji Bridge', lat: 34.89, lng: 135.80),
        );
  });

  tearDown(() async {
    await db.close();
  });

  Future<(Trip, Stop, TripDay)> seedSharedTrip({String ownerId = 'alice', String sharing = 'group'}) async {
    final trip = await tripRepo.createTrip(title: 'Kyoto', ownerId: ownerId, dayCount: 1);
    if (sharing == 'group') {
      await (db.update(db.trips)..where((t) => t.id.equals(trip.id)))
          .write(const TripsCompanion(sharing: Value('group')));
    }
    final days = await tripRepo.getDaysForTrip(trip.id);
    final stop = await tripRepo.addPlaceToTrip(tripId: trip.id, placeKey: 'pl_uji', addedBy: ownerId);
    return ((await tripRepo.getTrip(trip.id))!, stop, days.first);
  }

  Future<Photo> insertLocalPhoto(
    String id, {
    String? tripId,
    bool isShared = false,
    String? remoteUrl,
    String kind = 'edited',
    bool keepAsIs = true,
  }) async {
    final taken = DateTime(2026, 11, 20, 14, 15);
    await db.into(db.photos).insert(
          PhotosCompanion.insert(
            id: id,
            placeKey: 'pl_uji',
            tripId: Value(tripId),
            kind: Value(kind),
            localPath: '/photos/shot_1.jpg',
            remoteUrl: Value(remoteUrl),
            isShared: Value(isShared),
            keepAsIs: Value(keepAsIs),
            takenAt: Value(taken),
            createdAt: Value(DateTime(2026, 11, 20, 14, 20)),
          ),
        );
    return (await (db.select(db.photos)..where((p) => p.id.equals(id))).getSingle());
  }

  group('GoogleDriveFrameService.compressTripPhotoForDrive', () {
    test('downscales oversized image to max 2048px while preserving aspect ratio and baking EXIF', () async {
      final large = img.Image(width: 4000, height: 2000);
      // Mark EXIF orientation 6 (90 deg CW rotation): decoded width/height become 2000x4000 after bakeOrientation.
      large.exif.imageIfd.orientation = 6;
      final raw = Uint8List.fromList(img.encodeJpg(large, quality: 95));

      final compressed = await GoogleDriveFrameService.compressTripPhotoForDrive(raw);
      final out = img.decodeImage(compressed);
      expect(out, isNotNull);
      expect(out!.width, 1024);
      expect(out.height, 2048);
    });

    test('strips all EXIF metadata including GPS coordinates and camera Make while baking orientation', () async {
      final large = img.Image(width: 3000, height: 2000);
      large.exif.imageIfd.orientation = 6;
      large.exif.imageIfd['Make'] = 'ProbeCam';
      large.exif.gpsIfd.gpsLatitude = 34.89;
      large.exif.gpsIfd.gpsLatitudeRef = 'N';
      large.exif.gpsIfd.gpsLongitude = 135.80;
      large.exif.gpsIfd.gpsLongitudeRef = 'E';
      final raw = Uint8List.fromList(img.encodeJpg(large, quality: 95));

      final compressed = await GoogleDriveFrameService.compressTripPhotoForDrive(raw);
      final out = img.decodeImage(compressed);
      expect(out, isNotNull);
      expect(out!.width, 1365);
      expect(out.height, 2048);
      expect(out.exif.gpsIfd.isEmpty, isTrue);
      expect(out.exif.imageIfd['Make'], isNull);
      expect(out.exif.imageIfd.orientation, isNull);
    });

    test('throws FormatException on undecodable bytes', () async {
      await expectLater(
        GoogleDriveFrameService.compressTripPhotoForDrive(Uint8List.fromList([1, 2, 3, 4])),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('GoogleDriveFrameService.prepareTripPhotoForDrive', () {
    Uint8List injectJpegSegment(Uint8List jpeg, int marker, Uint8List payload) {
      final segLen = payload.length + 2;
      return Uint8List.fromList([
        jpeg[0],
        jpeg[1],
        0xFF,
        marker,
        (segLen >> 8) & 0xFF,
        segLen & 0xFF,
        ...payload,
        ...jpeg.sublist(2),
      ]);
    }

    Uint8List injectPngChunk(Uint8List png, String type, Uint8List payload) {
      // Insert right after IHDR (8-byte sig + 25-byte IHDR = offset 33).
      const insertAt = 33;
      final len = payload.length;
      final typeBytes = utf8.encode(type);
      return Uint8List.fromList([
        ...png.sublist(0, insertAt),
        (len >> 24) & 0xFF,
        (len >> 16) & 0xFF,
        (len >> 8) & 0xFF,
        len & 0xFF,
        ...typeBytes,
        ...payload,
        0, 0, 0, 0, // dummy CRC for test chunk
        ...png.sublist(insertAt),
      ]);
    }

    test('original mode preserves 3000x2000 JPEG resolution and Orientation 6 while stripping GPS, Make, XMP, and COM', () async {
      final large = img.Image(width: 3000, height: 2000);
      large.exif.imageIfd.orientation = 6;
      large.exif.imageIfd['Make'] = 'ProbeCam';
      large.exif.gpsIfd.gpsLatitude = 34.89;
      large.exif.gpsIfd.gpsLatitudeRef = 'N';
      large.exif.gpsIfd.gpsLongitude = 135.80;
      large.exif.gpsIfd.gpsLongitudeRef = 'E';
      var raw = Uint8List.fromList(img.encodeJpg(large, quality: 95));
      raw = injectJpegSegment(raw, 0xE1, Uint8List.fromList(utf8.encode('http://ns.adobe.com/xap/1.0/\x00<xmp>SecretGPS</xmp>')));
      raw = injectJpegSegment(raw, 0xFE, Uint8List.fromList(utf8.encode('SecretComment')));

      final prepared = await GoogleDriveFrameService.prepareTripPhotoForDrive(raw);
      final preparedText = utf8.decode(prepared, allowMalformed: true);
      expect(preparedText, isNot(contains('SecretGPS')));
      expect(preparedText, isNot(contains('SecretComment')));
      expect(preparedText, isNot(contains('ProbeCam')));

      final exif = img.decodeJpgExif(prepared);
      expect(exif, isNotNull);
      expect(exif!.gpsIfd.isEmpty, isTrue);
      expect(exif.imageIfd['Make'], isNull);
      expect(exif.imageIfd.orientation, 6);

      // Raw JPEG header remains 3000x2000; baking orientation yields 2000x3000 (never downscaled to 2048px).
      final info = img.findDecoderForData(prepared)!.startDecode(prepared)!;
      expect(info.width, 3000);
      expect(info.height, 2000);
      final baked = img.bakeOrientation(img.decodeImage(prepared)!);
      expect(baked.width, 2000);
      expect(baked.height, 3000);
    });

    test('original mode removes EXIF segment completely when JPEG has Orientation 1 and GPS/Make', () async {
      final large = img.Image(width: 2400, height: 1600);
      large.exif.imageIfd.orientation = 1;
      large.exif.imageIfd['Make'] = 'SecretCamera';
      large.exif.gpsIfd.gpsLatitude = 35.0;
      large.exif.gpsIfd.gpsLatitudeRef = 'N';
      final raw = Uint8List.fromList(img.encodeJpg(large, quality: 92));

      final prepared = await GoogleDriveFrameService.prepareTripPhotoForDrive(raw);
      expect(img.decodeJpgExif(prepared), isNull);
      final decoded = img.decodeImage(prepared)!;
      expect(decoded.width, 2400);
      expect(decoded.height, 1600);
    });

    test('original mode preserves PNG resolution and strips tEXt and eXIf chunks', () async {
      final pngImg = img.Image(width: 2500, height: 1500);
      var rawPng = Uint8List.fromList(img.encodePng(pngImg));
      rawPng = injectPngChunk(rawPng, 'tEXt', Uint8List.fromList(utf8.encode('Author\x00SecretAuthor')));
      rawPng = injectPngChunk(rawPng, 'eXIf', Uint8List.fromList(utf8.encode('SecretExifPayload')));

      final prepared = await GoogleDriveFrameService.prepareTripPhotoForDrive(rawPng);
      expect(prepared.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
      final text = utf8.decode(prepared, allowMalformed: true);
      expect(text, isNot(contains('SecretAuthor')));
      expect(text, isNot(contains('SecretExifPayload')));
      final decoded = img.decodePng(prepared)!;
      expect(decoded.width, 2500);
      expect(decoded.height, 1500);
    });

    test('opt-in downscaled mode downscales to 2048px, bakes orientation, and strips EXIF', () async {
      final large = img.Image(width: 3000, height: 2000);
      large.exif.imageIfd.orientation = 6;
      large.exif.imageIfd['Make'] = 'ProbeCam';
      large.exif.gpsIfd.gpsLatitude = 34.89;
      large.exif.gpsIfd.gpsLatitudeRef = 'N';
      final raw = Uint8List.fromList(img.encodeJpg(large, quality: 95));

      final prepared = await GoogleDriveFrameService.prepareTripPhotoForDrive(
        raw,
        quality: TripPhotoUploadQuality.downscaled,
      );
      final out = img.decodeImage(prepared)!;
      expect(out.width, 1365);
      expect(out.height, 2048);
      expect(out.exif.gpsIfd.isEmpty, isTrue);
      expect(out.exif.imageIfd['Make'], isNull);
      expect(out.exif.imageIfd.orientation, isNull);
    });

    test('throws FormatException on undecodable bytes in both modes', () async {
      final garbage = Uint8List.fromList([1, 2, 3, 4, 5, 6]);
      await expectLater(
        GoogleDriveFrameService.prepareTripPhotoForDrive(garbage, quality: TripPhotoUploadQuality.original),
        throwsA(isA<FormatException>()),
      );
      await expectLater(
        GoogleDriveFrameService.prepareTripPhotoForDrive(garbage, quality: TripPhotoUploadQuality.downscaled),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('TripPhotoService.shareLocalPhoto', () {
    test('uploads to Drive, writes Firestore doc, updates db.photos preserving columns, records journal & activity', () async {
      final (trip, stop, day) = await seedSharedTrip();
      final local = await insertLocalPhoto('local_ph_1', kind: 'edited', keepAsIs: true);

      final shared = await service.shareLocalPhoto(
        tripId: trip.id,
        localPhotoId: local.id,
        uploadedBy: 'alice',
        uploadedByName: 'Alice',
        stopId: stop.id,
        dayId: day.id,
        caption: '  Sunny bridge shot  ',
      );

      expect(driveBackend.uploadCount, 1);
      expect(driveBackend.uploadedBodies.single, contains('"photoId":"${local.id}"'));
      expect(driveBackend.uploadedBodies.single, contains('"tripId":"${trip.id}"'));
      expect(shared.driveFileId, 'drive_photo_1');
      expect(shared.url, 'https://drive.google.com/uc?export=download&id=drive_photo_1');
      expect(shared.caption, 'Sunny bridge shot');
      expect(shared.stopId, stop.id);
      expect(shared.dayId, day.id);

      expect(cloud.tripPhotos[trip.id]?[local.id], equals(shared));

      final updatedRow = await (db.select(db.photos)..where((p) => p.id.equals(local.id))).getSingle();
      expect(updatedRow.isShared, isTrue);
      expect(updatedRow.tripId, trip.id);
      expect(updatedRow.remoteUrl, shared.url);
      // Preserves unrelated local columns
      expect(updatedRow.localPath, local.localPath);
      expect(updatedRow.kind, 'edited');
      expect(updatedRow.keepAsIs, isTrue);
      expect(updatedRow.takenAt, local.takenAt);

      final jState = await journal.read();
      expect(jState.files['drive_photo_1'], trip.id);

      final acts = await (db.select(db.tripActivities)..where((a) => a.tripId.equals(trip.id))).get();
      expect(acts.any((a) => a.action == TripActivityAction.sharePhoto.value && a.entityId == local.id), isTrue);
    });

    test('re-sharing an already shared photo is idempotent and does not duplicate Drive upload', () async {
      final (trip, stop, _) = await seedSharedTrip();
      await insertLocalPhoto(
        'local_ph_dup',
        tripId: trip.id,
        isShared: true,
        remoteUrl: TripPhoto.downloadUrlForFileId('drive_existing'),
      );

      final shared = await service.shareLocalPhoto(
        tripId: trip.id,
        localPhotoId: 'local_ph_dup',
        uploadedBy: 'alice',
        stopId: stop.id,
        caption: 'Updated caption',
      );

      expect(driveBackend.uploadCount, 0);
      expect(shared.driveFileId, 'drive_existing');
      expect(shared.caption, 'Updated caption');
      expect(cloud.tripPhotos[trip.id]?['local_ph_dup']?.caption, 'Updated caption');
    });

    test('refuses sharing a photo already shared to another trip and preserves original trip state', () async {
      final (tripA, stopA, _) = await seedSharedTrip();
      final (tripB, stopB, _) = await seedSharedTrip();
      await insertLocalPhoto('ph_cross');

      final sharedA = await service.shareLocalPhoto(
        tripId: tripA.id,
        localPhotoId: 'ph_cross',
        uploadedBy: 'alice',
        stopId: stopA.id,
      );

      await expectLater(
        service.shareLocalPhoto(
          tripId: tripB.id,
          localPhotoId: 'ph_cross',
          uploadedBy: 'alice',
          stopId: stopB.id,
        ),
        throwsStateError,
      );

      expect(driveBackend.uploadCount, 1);
      expect(cloud.tripPhotos[tripA.id]?['ph_cross'], equals(sharedA));
      expect(cloud.tripPhotos[tripB.id], isNull);

      final row = await (db.select(db.photos)..where((p) => p.id.equals('ph_cross'))).getSingle();
      expect(row.tripId, tripA.id);
      expect(row.isShared, isTrue);
      expect(row.remoteUrl, sharedA.url);
    });

    test('refuses sharing a local photo belonging to another trip before uploading', () async {
      final (tripA, _, _) = await seedSharedTrip();
      final (tripB, stopB, _) = await seedSharedTrip();
      await insertLocalPhoto('ph_owned_by_a', tripId: tripA.id, isShared: false);

      await expectLater(
        service.shareLocalPhoto(
          tripId: tripB.id,
          localPhotoId: 'ph_owned_by_a',
          uploadedBy: 'alice',
          stopId: stopB.id,
        ),
        throwsStateError,
      );

      expect(driveBackend.uploadCount, 0);
      final row = await (db.select(db.photos)..where((p) => p.id.equals('ph_owned_by_a'))).getSingle();
      expect(row.tripId, tripA.id);
      expect(row.isShared, isFalse);
    });

    test('shareLocalPhoto keeps original resolution by default (with GPS stripped) and downscales when opted in', () async {
      final (trip, stop, _) = await seedSharedTrip();
      final large = img.Image(width: 3000, height: 2000);
      large.exif.imageIfd.orientation = 6;
      large.exif.imageIfd['Make'] = 'ProbeCam';
      large.exif.gpsIfd.gpsLatitude = 34.89;
      large.exif.gpsIfd.gpsLatitudeRef = 'N';
      final rawLarge = Uint8List.fromList(img.encodeJpg(large, quality: 95));

      fakeFiles['/photos/orig.jpg'] = rawLarge;
      fakeFiles['/photos/down.jpg'] = rawLarge;

      await db.into(db.photos).insert(
            PhotosCompanion.insert(
              id: 'ph_orig',
              placeKey: 'pl_uji',
              localPath: '/photos/orig.jpg',
            ),
          );
      await db.into(db.photos).insert(
            PhotosCompanion.insert(
              id: 'ph_down',
              placeKey: 'pl_uji',
              localPath: '/photos/down.jpg',
            ),
          );

      // Default quality: original resolution preserved, GPS/Make stripped.
      await service.shareLocalPhoto(
        tripId: trip.id,
        localPhotoId: 'ph_orig',
        uploadedBy: 'alice',
        stopId: stop.id,
      );
      final origUploaded = driveBackend.uploadedImageBytesAt(0);
      final origInfo = img.findDecoderForData(origUploaded)!.startDecode(origUploaded)!;
      expect(origInfo.width, 3000);
      expect(origInfo.height, 2000);
      final origExif = img.decodeJpgExif(origUploaded)!;
      expect(origExif.gpsIfd.isEmpty, isTrue);
      expect(origExif.imageIfd['Make'], isNull);
      expect(origExif.imageIfd.orientation, 6);

      // Explicit opt-in downscaled quality: resized to 2048px longest edge, orientation baked, EXIF stripped.
      await service.shareLocalPhoto(
        tripId: trip.id,
        localPhotoId: 'ph_down',
        uploadedBy: 'alice',
        stopId: stop.id,
        quality: TripPhotoUploadQuality.downscaled,
      );
      final downUploaded = driveBackend.uploadedImageBytesAt(1);
      final downDecoded = img.decodeImage(downUploaded)!;
      expect(downDecoded.width, 1365);
      expect(downDecoded.height, 2048);
      expect(downDecoded.exif.gpsIfd.isEmpty, isTrue);
    });

    test('rejects guest user, private trip, deleted trip, missing photo, and cross-trip stop BEFORE Drive upload', () async {
      final (sharedT, _, _) = await seedSharedTrip(sharing: 'group');
      final (privateT, _, _) = await seedSharedTrip(sharing: 'private');
      final (_, foreignStop, _) = await seedSharedTrip(sharing: 'group');
      await insertLocalPhoto('ph_ok');

      await expectLater(
        service.shareLocalPhoto(tripId: sharedT.id, localPhotoId: 'ph_ok', uploadedBy: 'guest_local_user'),
        throwsStateError,
      );
      await expectLater(
        service.shareLocalPhoto(tripId: privateT.id, localPhotoId: 'ph_ok', uploadedBy: 'alice'),
        throwsStateError,
      );
      await expectLater(
        service.shareLocalPhoto(tripId: sharedT.id, localPhotoId: 'missing_ph', uploadedBy: 'alice'),
        throwsStateError,
      );
      await expectLater(
        service.shareLocalPhoto(tripId: sharedT.id, localPhotoId: 'ph_ok', uploadedBy: 'alice', stopId: foreignStop.id),
        throwsStateError,
      );

      await tripRepo.deleteTrip(sharedT.id);
      await expectLater(
        service.shareLocalPhoto(tripId: sharedT.id, localPhotoId: 'ph_ok', uploadedBy: 'alice'),
        throwsStateError,
      );

      expect(driveBackend.uploadCount, 0);
    });

    test('rolls back newly uploaded Drive file if Firestore recordTripPhoto fails', () async {
      final (trip, stop, _) = await seedSharedTrip();
      final local = await insertLocalPhoto('ph_rollback');
      cloud.failRecordPhoto = true;

      await expectLater(
        service.shareLocalPhoto(tripId: trip.id, localPhotoId: local.id, uploadedBy: 'alice', stopId: stop.id),
        throwsException,
      );

      expect(driveBackend.uploadCount, 1);
      expect(driveBackend.deletedIds, ['drive_photo_1']);
      expect(driveBackend.files.contains('drive_photo_1'), isFalse);

      final row = await (db.select(db.photos)..where((p) => p.id.equals(local.id))).getSingle();
      expect(row.isShared, isFalse);
      expect(row.remoteUrl, isNull);
      expect((await journal.read()).files, isEmpty);
    });
  });

  group('TripPhotoService.removeSharedPhoto & deleteAllPhotosForTrip', () {
    test('sharer removes own photo: deletes Firestore doc, deletes Drive file, resets local row, forgets journal', () async {
      final (trip, stop, _) = await seedSharedTrip();
      final local = await insertLocalPhoto('ph_del');
      final shared = await service.shareLocalPhoto(
        tripId: trip.id,
        localPhotoId: local.id,
        uploadedBy: 'alice',
        stopId: stop.id,
      );

      final res = await service.removeSharedPhoto(photo: shared, currentUserId: 'alice');
      expect(res.driveFileDeleted, isTrue);
      expect(res.driveCleanupDeferred, isFalse);
      expect(cloud.tripPhotos[trip.id], isEmpty);
      expect(driveBackend.deletedIds, contains('drive_photo_1'));
      expect((await journal.read()).files.containsKey('drive_photo_1'), isFalse);

      final row = await (db.select(db.photos)..where((p) => p.id.equals(local.id))).getSingle();
      expect(row.isShared, isFalse);
      expect(row.remoteUrl, isNull);
      expect(row.localPath, '/photos/shot_1.jpg');

      final acts = await (db.select(db.tripActivities)..where((a) => a.tripId.equals(trip.id))).get();
      expect(acts.any((a) => a.action == TripActivityAction.removePhoto.value && a.entityId == local.id), isTrue);
    });

    test('defers Drive cleanup when offline during removal and retains journal entry', () async {
      final (trip, _, _) = await seedSharedTrip();
      final local = await insertLocalPhoto('ph_offline');
      final shared = await service.shareLocalPhoto(
        tripId: trip.id,
        localPhotoId: local.id,
        uploadedBy: 'alice',
      );

      driveBackend.failDelete = true;
      final res = await service.removeSharedPhoto(photo: shared, currentUserId: 'alice');

      expect(res.driveFileDeleted, isFalse);
      expect(res.driveCleanupDeferred, isTrue);
      expect(cloud.tripPhotos[trip.id], isEmpty);
      expect((await journal.read()).files['drive_photo_1'], trip.id);
    });

    test('trip owner removes member photo in Firestore without calling Drive delete on member file', () async {
      final (trip, _, _) = await seedSharedTrip(ownerId: 'alice');
      final bobsPhoto = TripPhoto.create(
        id: 'bob_ph_1',
        tripId: trip.id,
        driveFileId: 'drive_bob_1',
        uploadedBy: 'bob',
        uploadedByName: 'Bob',
      );
      await cloud.recordTripPhoto(bobsPhoto);

      final res = await service.removeSharedPhoto(photo: bobsPhoto, currentUserId: 'alice');
      expect(res.driveFileDeleted, isFalse);
      expect(res.driveCleanupDeferred, isFalse);
      expect(cloud.tripPhotos[trip.id], isEmpty);
      expect(driveBackend.deletedIds, isEmpty);
    });

    test('other collaborator cannot remove another member photo', () async {
      final (trip, _, _) = await seedSharedTrip(ownerId: 'alice');
      final alicesPhoto = TripPhoto.create(
        id: 'alice_ph_1',
        tripId: trip.id,
        driveFileId: 'drive_alice_1',
        uploadedBy: 'alice',
      );
      await cloud.recordTripPhoto(alicesPhoto);

      await expectLater(
        service.removeSharedPhoto(photo: alicesPhoto, currentUserId: 'bob'),
        throwsStateError,
      );
      expect(cloud.deletePhotoCalls, 0);
      expect(driveBackend.deletedIds, isEmpty);
    });

    test('removeSharedPhoto scopes local db.photos reset to matching tripId', () async {
      final (tripA, _, _) = await seedSharedTrip();
      final (tripB, _, _) = await seedSharedTrip();
      await insertLocalPhoto(
        'ph_scoped',
        tripId: tripB.id,
        isShared: true,
        remoteUrl: TripPhoto.downloadUrlForFileId('drive_b'),
      );
      final staleTripAPhoto = TripPhoto.create(
        id: 'ph_scoped',
        tripId: tripA.id,
        driveFileId: 'drive_b',
        uploadedBy: 'alice',
      );
      await cloud.recordTripPhoto(staleTripAPhoto);

      await service.removeSharedPhoto(photo: staleTripAPhoto, currentUserId: 'alice');

      final row = await (db.select(db.photos)..where((p) => p.id.equals('ph_scoped'))).getSingle();
      expect(row.isShared, isTrue);
      expect(row.remoteUrl, TripPhoto.downloadUrlForFileId('drive_b'));
    });

    test('deleteAllPhotosForTrip deletes cloud docs and clears local isShared/remoteUrl', () async {
      final (trip, _, _) = await seedSharedTrip();
      await insertLocalPhoto('ph_a');
      await service.shareLocalPhoto(tripId: trip.id, localPhotoId: 'ph_a', uploadedBy: 'alice');

      final count = await service.deleteAllPhotosForTrip(trip.id);
      expect(count, 1);
      expect(cloud.tripPhotos[trip.id], isNull);

      final row = await (db.select(db.photos)..where((p) => p.id.equals('ph_a'))).getSingle();
      expect(row.isShared, isFalse);
      expect(row.remoteUrl, isNull);
      expect(row.localPath, '/photos/shot_1.jpg');
    });
  });

  group('Trip photo Riverpod providers', () {
    test('tripPhotosProvider emits empty when signed out without touching Firestore', () async {
      final container = ProviderContainer(overrides: [
        databaseProvider.overrideWithValue(db),
        firestoreSyncV2ServiceProvider.overrideWithValue(cloud),
        authStateChangesProvider.overrideWith((ref) => Stream.value(null)),
      ]);
      addTearDown(container.dispose);

      final sub = container.listen(tripPhotosProvider('t1'), (_, _) {});
      addTearDown(sub.close);

      final list = await container.read(tripPhotosProvider('t1').future);
      expect(list, isEmpty);
    });

    test('tripPhotosByDayProvider, tripPhotosByPlaceProvider, and stopSharedPhotosProvider derive views', () async {
      await cloud.recordTripPhoto(
        TripPhoto.create(
          id: 'p1',
          tripId: 't1',
          placeKey: 'pl_a',
          stopId: 's1',
          driveFileId: 'df1',
          uploadedBy: 'alice',
          takenAt: DateTime(2026, 11, 10, 9, 0),
          createdAt: DateTime(2026, 11, 10, 9, 0),
        ),
      );
      await cloud.recordTripPhoto(
        TripPhoto.create(
          id: 'p2',
          tripId: 't1',
          placeKey: 'pl_b',
          stopId: 's2',
          driveFileId: 'df2',
          uploadedBy: 'alice',
          takenAt: DateTime(2026, 11, 11, 12, 0),
          createdAt: DateTime(2026, 11, 11, 12, 0),
        ),
      );

      final container = ProviderContainer(overrides: [
        databaseProvider.overrideWithValue(db),
        firestoreSyncV2ServiceProvider.overrideWithValue(cloud),
        currentUserIdProvider.overrideWithValue('alice'),
        tripPhotosProvider('t1').overrideWith((ref) => cloud.watchTripPhotos('t1')),
      ]);
      addTearDown(container.dispose);

      final s1 = container.listen(tripPhotosByDayProvider('t1'), (_, _) {});
      final s2 = container.listen(tripPhotosByPlaceProvider('t1'), (_, _) {});
      final s3 = container.listen(stopSharedPhotosProvider((tripId: 't1', stopId: 's1', placeKey: 'pl_a')), (_, _) {});
      addTearDown(() {
        s1.close();
        s2.close();
        s3.close();
      });

      final photos = await container.read(tripPhotosProvider('t1').future);
      expect(photos.map((p) => p.id).toList(), ['p2', 'p1']);
      expect(container.read(tripPhotosByDayProvider('t1')).valueOrNull?.length, 2);
      expect(container.read(tripPhotosByPlaceProvider('t1')).valueOrNull?.map((g) => g.$1).toList(), ['pl_b', 'pl_a']);
      expect(
        container.read(stopSharedPhotosProvider((tripId: 't1', stopId: 's1', placeKey: 'pl_a'))).valueOrNull?.map((p) => p.id).toList(),
        ['p1'],
      );
    });
  });
}
