import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;
import 'package:trip_planner/core/l10n/l10n.dart';
import 'package:trip_planner/features/auth/providers/auth_provider.dart';
import 'package:trip_planner/features/sync/providers/drive_cleanup_providers.dart';
import 'package:trip_planner/features/sync/providers/drive_upload_quality_provider.dart';
import 'package:trip_planner/features/sync/providers/frame_transfer_providers.dart';
import 'package:trip_planner/features/sync/providers/trip_photo_upload_quality_provider.dart';
import 'package:trip_planner/features/sync/services/drive_cleanup_journal.dart';
import 'package:trip_planner/features/sync/services/drive_upload_quality.dart';
import 'package:trip_planner/features/sync/services/google_drive_frame_service.dart';
import 'package:trip_planner/features/sync/services/trip_photo_upload_quality_store.dart';
import 'package:trip_planner/features/sync/services/trip_photo_upload_quality_store_io.dart';
import 'package:trip_planner/features/sync/widgets/trip_photo_upload_quality_picker.dart';

class _DelayedReadStore implements TripPhotoUploadQualityStore {
  _DelayedReadStore(this._completer);

  final Completer<TripPhotoUploadQuality> _completer;
  TripPhotoUploadQuality? written;

  @override
  Future<TripPhotoUploadQuality> read() => _completer.future;

  @override
  Future<void> write(TripPhotoUploadQuality quality) async {
    written = quality;
  }
}

Uint8List _extractMultipartImageBytes(Uint8List body) {
  final marker = utf8.encode('\r\n\r\n');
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

void main() {
  test('FileTripPhotoUploadQualityStore defaults to original, persists downscaled, and ignores unknown values', () async {
    final dir = await Directory.systemTemp.createTemp('trip_photo_quality_');
    addTearDown(() => dir.delete(recursive: true));

    final store = FileTripPhotoUploadQualityStore(directory: () async => dir);
    expect(await store.read(), TripPhotoUploadQuality.original);

    await store.write(TripPhotoUploadQuality.downscaled);
    expect(
      await FileTripPhotoUploadQualityStore(directory: () async => dir).read(),
      TripPhotoUploadQuality.downscaled,
    );

    await File('${dir.path}/trip_photo_upload_quality.txt').writeAsString('invalid_preset');
    expect(await store.read(), TripPhotoUploadQuality.original);
  });

  test('tripPhotoUploadQualityProvider loads saved choice and does not overwrite a user pick during slow cold load', () async {
    final readCompleter = Completer<TripPhotoUploadQuality>();
    final slowStore = _DelayedReadStore(readCompleter);
    final container = ProviderContainer(
      overrides: [tripPhotoUploadQualityStoreProvider.overrideWithValue(slowStore)],
    );
    addTearDown(container.dispose);

    expect(container.read(tripPhotoUploadQualityProvider), TripPhotoUploadQuality.original);

    // User taps downscaled before cold load finishes.
    await container.read(tripPhotoUploadQualityProvider.notifier).choose(TripPhotoUploadQuality.downscaled);
    expect(slowStore.written, TripPhotoUploadQuality.downscaled);

    // Late cold load completes with stale value 'original': must NOT overwrite the user's pick.
    readCompleter.complete(TripPhotoUploadQuality.original);
    expect(
      await container.read(tripPhotoUploadQualityProvider.notifier).current(),
      TripPhotoUploadQuality.downscaled,
    );
    expect(container.read(tripPhotoUploadQualityProvider), TripPhotoUploadQuality.downscaled);
  });

  test('uploadTripPhotoBytes follows tripPhotoUploadQualityProvider default (original) and opt-in (downscaled)', () async {
    final uploadedPayloads = <Uint8List>[];
    var uploadSeq = 0;

    final mockClient = MockClient((req) async {
      if (req.method == 'GET' && req.url.path == '/drive/v3/files') {
        return http.Response(
          jsonEncode({
            'files': [
              {
                'id': 'folder_1',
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
        uploadSeq++;
        uploadedPayloads.add(_extractMultipartImageBytes(Uint8List.fromList(req.bodyBytes)));
        return http.Response(
          jsonEncode({
            'id': 'file_$uploadSeq',
            'permissions': [
              {'type': 'anyone', 'role': 'reader'},
            ],
          }),
          200,
        );
      }
      return http.Response('unexpected', 404);
    });

    final store = InMemoryTripPhotoUploadQualityStore();
    final container = ProviderContainer(
      overrides: [
        tripPhotoUploadQualityStoreProvider.overrideWithValue(store),
        driveUploadQualityStoreProvider.overrideWithValue(InMemoryDriveUploadQualityStore()),
        currentUserIdProvider.overrideWithValue('alice'),
        driveAccessTokenProvider.overrideWithValue(({bool interactive = true}) async => 'tok'),
        driveCleanupJournalProvider.overrideWithValue(InMemoryDriveCleanupJournal()),
      ],
    );
    addTearDown(container.dispose);

    // Ensure googleDriveFrameServiceProvider wires cleanly without throwing.
    expect(container.read(googleDriveFrameServiceProvider), isA<GoogleDriveFrameService>());

    final service = GoogleDriveFrameService(
      client: mockClient,
      getToken: ({bool interactive = true}) async => 'tok',
      tripPhotoQuality: () => container.read(tripPhotoUploadQualityProvider.notifier).current(),
    );

    final raw = Uint8List.fromList(img.encodeJpg(img.Image(width: 2400, height: 1600), quality: 95));

    // Default: Original (keeps 2400x1600).
    await service.uploadTripPhotoBytes(rawBytes: raw, photoId: 'p1', tripId: 't1');
    final decodedOriginal = img.decodeImage(uploadedPayloads[0])!;
    expect(decodedOriginal.width, 2400);
    expect(decodedOriginal.height, 1600);

    // Opt-in: Smaller (2048 px).
    await container.read(tripPhotoUploadQualityProvider.notifier).choose(TripPhotoUploadQuality.downscaled);
    await service.uploadTripPhotoBytes(rawBytes: raw, photoId: 'p2', tripId: 't1');
    final decodedDownscaled = img.decodeImage(uploadedPayloads[1])!;
    expect(decodedDownscaled.width, 2048);
    expect(decodedDownscaled.height, 1365);
  });

  testWidgets('showTripPhotoUploadQualityPicker shows both choices and persists selection', (tester) async {
    final store = InMemoryTripPhotoUploadQualityStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [tripPhotoUploadQualityStoreProvider.overrideWithValue(store)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showTripPhotoUploadQualityPicker(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Shared photo upload quality'), findsOneWidget);
    expect(find.text('Original'), findsOneWidget);
    expect(find.text('Smaller (2048 px)'), findsOneWidget);

    await tester.tap(find.text('Smaller (2048 px)'));
    await tester.pumpAndSettle();
    expect(store.value, TripPhotoUploadQuality.downscaled);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Shared photo upload quality'), findsNothing);
  });
}
