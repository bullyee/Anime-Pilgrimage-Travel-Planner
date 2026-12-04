import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trip_planner/core/database/database.dart';
import 'package:trip_planner/features/library/repositories/place_repository.dart';
import 'package:trip_planner/features/library/services/anitabi_import.dart';
import 'package:trip_planner/features/poi/services/anitabi_api_service.dart';

AnitabiSpot _spot(String id, String name, {String? image}) => AnitabiSpot(
      id: id, name: name, lat: 34.8935, lng: 135.8075, episode: '1', seconds: 192,
      imageUrl: image, origin: '©Kyoto Animation', originUrl: 'https://example.org/frame',
    );

void main() {
  late AppDatabase db;
  late PlaceRepository places;
  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    places = DriftPlaceRepository(db);
  });
  tearDown(() => db.close());

  final spots = [_spot('1', '宇治橋', image: 'https://image.anitabi.cn/1.jpg')];

  test('a second import while the first is still downloading does not fetch or store the frame twice', () async {
    final gate = Completer<void>();
    final downloads = <String>[];
    Future<String?> slow(String url) async {
      downloads.add(url);
      await gate.future;
      return '/frames/${downloads.length}.jpg';
    }
    final first = await AnitabiImport.importSpots(
        places: places, bangumiId: '115908', animeName: 'Eupho', spots: spots, download: slow);
    final second = await AnitabiImport.importSpots(
        places: places, bangumiId: '115908', animeName: 'Eupho', spots: spots, download: slow);
    gate.complete();
    await Future.wait([first.frames, second.frames]);
    expect(downloads.length, 1);
    expect((await places.getReferenceImagesForPlace('anitabi:1')).length, 1);
  });

  test('a frame the user deleted is not downloaded again by a later import', () async {
    final first = await AnitabiImport.importSpots(
        places: places, bangumiId: '115908', animeName: 'Eupho', spots: spots,
        download: (url) async => '/frames/1.jpg');
    await first.frames;
    final frame = (await places.getReferenceImagesForPlace('anitabi:1')).single;
    await places.deleteReferenceImage(frame.id);
    final downloads = <String>[];
    final again = await AnitabiImport.importSpots(
        places: places, bangumiId: '115908', animeName: 'Eupho', spots: spots,
        download: (url) async { downloads.add(url); return '/frames/again.jpg'; });
    await again.frames;
    expect(downloads, isEmpty);
  });

  test('downloadReferenceImage throws blocked on final 403 or 429 and returns null on 404', () async {
    await expectLater(
      AnitabiApiService.downloadReferenceImage(
        'https://image.anitabi.cn/points/1/a.jpg',
        MockClient((_) async => http.Response('', 403)),
      ),
      throwsA(isA<AnitabiUnavailableException>().having((e) => e.blocked, 'blocked', isTrue)),
    );
    await expectLater(
      AnitabiApiService.downloadReferenceImage(
        'https://image.anitabi.cn/points/1/a.jpg',
        MockClient((_) async => http.Response('', 429)),
      ),
      throwsA(isA<AnitabiUnavailableException>().having((e) => e.blocked, 'blocked', isTrue)),
    );
    expect(
      await AnitabiApiService.downloadReferenceImage(
        'https://image.anitabi.cn/points/1/a.jpg',
        MockClient((_) async => http.Response('', 404)),
      ),
      isNull,
    );
  });

  test('403/429 circuit-breaker halts bulk downloads, keeps pending keys, and clears _downloading', () async {
    final many = [
      for (var i = 0; i < 12; i++) _spot('b$i', 'Spot $i', image: 'https://image.anitabi.cn/$i.jpg'),
    ];
    final pending = PendingFrames.inMemory();
    final attempts = <String>[];
    final first = await AnitabiImport.importSpots(
      places: places,
      bangumiId: '115908',
      animeName: 'Eupho',
      spots: many,
      pending: pending,
      download: (url) async {
        attempts.add(url);
        throw const AnitabiUnavailableException(blocked: true);
      },
    );
    await first.frames;

    expect(attempts.length, lessThanOrEqualTo(5));
    expect(attempts.length, lessThan(12));
    for (final spot in many) {
      expect(await pending.contains(spot.placeKey), isTrue);
    }

    final recovered = <String>[];
    final second = await AnitabiImport.importSpots(
      places: places,
      bangumiId: '115908',
      animeName: 'Eupho',
      spots: many,
      pending: pending,
      download: (url) async {
        recovered.add(url);
        return '/frames/${recovered.length}.jpg';
      },
    );
    await second.frames;

    expect(recovered.length, 12);
    for (final spot in many) {
      expect((await places.getReferenceImagesForPlace(spot.placeKey)).length, 1);
      expect(await pending.contains(spot.placeKey), isFalse);
    }
  });
}
