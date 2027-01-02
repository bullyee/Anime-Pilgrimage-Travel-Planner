import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:trip_planner/features/anime/models/bangumi_subject.dart';
import 'package:trip_planner/features/catalog/models/catalog_models.dart';
import 'package:trip_planner/features/catalog/services/anitabi_catalog_source.dart';
import 'package:trip_planner/features/catalog/services/curated_routes_catalog_source.dart';
import 'package:trip_planner/features/catalog/services/pilgrimage_catalog.dart';
import 'package:trip_planner/features/poi/services/anitabi_static_data.dart';
import 'package:trip_planner/features/routes/models/example_route.dart';
import 'package:trip_planner/features/routes/providers/example_routes_providers.dart';

void main() {
  group('haversineMeters', () {
    test('returns zero for identical coordinates and accurate Japanese spans', () {
      expect(haversineMeters(34.8904, 135.8065, 34.8904, 135.8065), 0.0);

      // JR Uji Station (~34.8904, 135.8007) to Byodoin (~34.8893, 135.8077) ≈ 650 m
      final ujiSpan = haversineMeters(34.8904, 135.8007, 34.8893, 135.8077);
      expect(ujiSpan, inInclusiveRange(550, 750));

      // Tokyo Station to Osaka Station ≈ 396 km
      final tokyoOsaka = haversineMeters(35.6812, 139.7671, 34.7024, 135.4959);
      expect(tokyoOsaka, inInclusiveRange(390000, 405000));
    });
  });

  group('AnitabiCatalogSource', () {
    late Directory cacheDir;

    setUp(() {
      AnitabiStaticData.resetPreferredHost();
      cacheDir = Directory.systemTemp.createTempSync('anitabi_catalog_test_');
    });

    tearDown(() {
      if (cacheDir.existsSync()) {
        cacheDir.deleteSync(recursive: true);
      }
    });

    String buildCompactIndex() {
      // Compact g.json format: [works, pageSize, version]
      // Work row: [0]=id, [1]=cnTitle, [3]=jpTitle, [12]=[spotId, lat, lng, priority, ...]
      final works = [
        [
          115908,
          '吹响！上低音号',
          '',
          '響け！ユーフォニアム',
          '',
          '',
          '',
          0,
          0,
          0,
          0,
          0,
          [
            's1', 34.8893, 135.8077, 1, // Byodoin / Uji bridge area (~650m)
            's2', 34.8920, 135.8110, 2, // Uji river bank (~960m)
            'zero', 0, 0, 0, // Invalid [0,0] placeholder must be ignored
          ],
        ],
        [
          120001,
          '你的名字。',
          '',
          '君の名は。',
          '',
          '',
          '',
          0,
          0,
          0,
          0,
          0,
          [
            't1', 35.6873, 139.7232, 1, // Suga Shrine stairs (Tokyo, >350 km)
          ],
        ],
      ];
      return jsonEncode([works, 1, 'v2026']);
    }

    test('queryNearby uses spatial g.json index and respects radius & sorting', () async {
      final gJson = buildCompactIndex();
      final client = MockClient((req) async {
        if (req.url.path.endsWith('/g.json')) {
          return http.Response.bytes(utf8.encode(gJson), 200);
        }
        return http.Response('not found', 404);
      });

      final source = AnitabiCatalogSource(
        staticData: AnitabiStaticData(
          client: client,
          cacheDir: () async => cacheDir,
        ),
        bangumiSearch: (_, {int limit = 20}) async => const [],
      );

      // Query centered near JR Uji Station with 2 km radius
      final nearby = await source.queryNearby(
        lat: 34.8904,
        lng: 135.8007,
        radiusMeters: 2000,
      );

      expect(nearby, hasLength(1));
      expect(nearby.single.work.workId, '115908');
      expect(nearby.single.matchedSpotCount, 2);
      expect(nearby.single.nearestSpotId, 's1');
      expect(nearby.single.minDistanceMeters, inInclusiveRange(550, 750));
      expect(nearby.single.work.hasDetails, isTrue);

      // Radius <= 0 returns empty cleanly
      expect(
        await source.queryNearby(lat: 34.89, lng: 135.80, radiusMeters: 0),
        isEmpty,
      );
    });

    test('searchWorks enriches Bangumi hits and falls back offline to cached g.json', () async {
      // Seed g.json directly on disk (no network needed)
      File(p.join(cacheDir.path, 'g.json')).writeAsStringSync(buildCompactIndex());

      final failClient = MockClient((_) async => throw const SocketException('offline'));

      // 1) Bangumi succeeds -> enriches spotCount from cached g.json
      final onlineSource = AnitabiCatalogSource(
        staticData: AnitabiStaticData(
          client: failClient,
          cacheDir: () async => cacheDir,
        ),
        bangumiSearch: (q, {int limit = 20}) async => [
          const BangumiSubject(
            id: '115908',
            name: '響け！ユーフォニアム',
            nameCn: '吹响！上低音号',
            imageUrl: 'https://bgm.example/cover.jpg',
          ),
          const BangumiSubject(
            id: '999999',
            name: 'Unmapped Show',
          ),
        ],
      );

      final hits = await onlineSource.searchWorks('ユーフォニアム');
      expect(hits, hasLength(2));
      expect(hits[0].workId, '115908');
      expect(hits[0].source, CatalogSourceKind.anitabi);
      expect(hits[0].spotCount, 2); // [0,0] placeholder excluded during indexing
      expect(hits[0].hasDetails, isTrue);
      expect(hits[1].workId, '999999');
      expect(hits[1].source, CatalogSourceKind.bangumi);
      expect(hits[1].hasDetails, isFalse);

      // 2) Bangumi throws -> transparently falls back to offline cached g.json
      final offlineSource = AnitabiCatalogSource(
        staticData: AnitabiStaticData(
          client: failClient,
          cacheDir: () async => cacheDir,
        ),
        bangumiSearch: (_, {int limit = 20}) async =>
            throw const SocketException('Bangumi blocked'),
      );

      final offlineHits = await offlineSource.searchWorks('上低音号');
      expect(offlineHits, hasLength(1));
      expect(offlineHits.single.workId, '115908');
      expect(offlineHits.single.displayTitle, '吹响！上低音号 (響け！ユーフォニアム)');
    });

    test('getWorkSpots reads page rows and filters out invalid geo entries', () async {
      final gJson = buildCompactIndex();
      final g0Json = jsonEncode([
        [
          115908,
          'meta',
          [
            [
              's1', // 0: id
              '平等院表参道', // 1: name
              '平等院表参道', // 2: cn
              null, // 3
              null, // 4
              null, // 5
              '/images/s1.jpg', // 6: image
              null, // 7
              '1', // 8: ep
              125, // 9: s
              '入口前', // 10: mark
              'Anitabi', // 11: origin
              'https://www.anitabi.cn/p/s1', // 12: originURL
            ],
            [
              'zero',
              'No Coords',
              '',
            ],
          ],
        ],
      ]);

      final client = MockClient((req) async {
        if (req.url.path.endsWith('/g.json')) {
          return http.Response.bytes(utf8.encode(gJson), 200);
        }
        if (req.url.path.endsWith('/g0.json')) {
          return http.Response.bytes(utf8.encode(g0Json), 200);
        }
        return http.Response('not found', 404);
      });

      final source = AnitabiCatalogSource(
        staticData: AnitabiStaticData(
          client: client,
          cacheDir: () async => cacheDir,
        ),
        bangumiSearch: (_, {int limit = 20}) async => const [],
      );

      final spots = await source.getWorkSpots('115908');
      expect(spots, hasLength(1));
      expect(spots.single.id, 's1');
      expect(spots.single.lat, closeTo(34.8893, 1e-6));
      expect(spots.single.lng, closeTo(135.8077, 1e-6));
      expect(spots.single.seconds, 125);
      expect(spots.single.mark, '入口前');
    });

    test('default Bangumi search failure triggers offline g.json fallback and caches unchanged index', () async {
      final gJsonFile = File(p.join(cacheDir.path, 'g.json'))
        ..writeAsStringSync(buildCompactIndex());
      final failClient = MockClient((_) async => http.Response('error', 503));

      final source = AnitabiCatalogSource(
        staticData: AnitabiStaticData(
          client: failClient,
          cacheDir: () async => cacheDir,
        ),
        client: failClient,
      );

      final hits = await source.searchWorks('上低音号');
      expect(hits, hasLength(1));
      expect(hits.single.workId, '115908');

      // Subsequent query with unchanged g.json reuses parsed spatial cache.
      final nearby1 = await source.queryNearby(
        lat: 34.8904,
        lng: 135.8007,
        radiusMeters: 2000,
      );
      expect(nearby1, hasLength(1));

      // Updating g.json on disk invalidates the cached index identity.
      gJsonFile.writeAsStringSync(jsonEncode([[], 1, 'v2027']));
      final nearby2 = await source.queryNearby(
        lat: 34.8904,
        lng: 135.8007,
        radiusMeters: 2000,
      );
      expect(nearby2, isEmpty);
    });
  });

  group('CuratedRoutesCatalogSource', () {
    test('searches routes, serves route spots, and ignores numeric Bangumi IDs', () async {
      var requestedPaths = <String>[];
      const ujiRoute = ExampleRoute(
        id: 'kansai-uji-morning',
        title: '宇治早晨散步',
        area: '京都・宇治',
        anime: ['響け！ユーフォニアム'],
        groups: [
          RouteGroup(
            title: '午前',
            places: [
              RoutePlace(
                name: '宇治橋',
                lat: 34.8923,
                lng: 135.8069,
                about: '從車站走路五分鐘',
                frames: [
                  RouteFrame(
                    anime: '響け！ユーフォニアム',
                    episode: 'EP 1',
                    seconds: 42,
                    image: 'https://image.anitabi.cn/uji.jpg',
                    source: 'anitabi',
                    sourceUrl: 'https://www.anitabi.cn',
                  ),
                ],
              ),
            ],
          ),
        ],
      );

      final client = MockClient((req) async {
        requestedPaths.add(req.url.path);
        if (req.url.path.endsWith('/index.json')) {
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'format': exampleRouteFormat,
                'routes': [ujiRoute.summary.toJson()],
              }),
            ),
            200,
          );
        }
        if (req.url.path.endsWith('/kansai-uji-morning.json')) {
          return http.Response.bytes(
            utf8.encode(jsonEncode(ujiRoute.toJson())),
            200,
          );
        }
        return http.Response('', 404);
      });

      final curated = CuratedRoutesCatalogSource(
        ExampleRoutesSource(client, Uri.https('example.com', '/routes/')),
      );

      final search = await curated.searchWorks('ユーフォニアム');
      expect(search, hasLength(1));
      expect(search.single.workId, 'route:kansai-uji-morning');
      expect(search.single.source, CatalogSourceKind.curatedRoutes);
      expect(search.single.localizedTitle, isNull);
      expect(search.single.area, '京都・宇治');
      expect(search.single.displayTitle, '宇治早晨散步');

      // Numeric Bangumi ID must NOT trigger an HTTP fetch for /routes/115908.json
      final prevCalls = requestedPaths.length;
      expect(await curated.getWorkSpots('115908'), isEmpty);
      expect(requestedPaths.length, prevCalls);

      final spots = await curated.getWorkSpots('route:kansai-uji-morning');
      expect(spots, hasLength(1));
      expect(spots.single.name, '宇治橋');
      expect(spots.single.mark, '從車站走路五分鐘');

      final nearby = await curated.queryNearby(
        lat: 34.8904,
        lng: 135.8007,
        radiusMeters: 1500,
      );
      expect(nearby, hasLength(1));
      expect(nearby.single.nearestSpotName, '宇治橋');
    });

    test('caches index and routes within TTL and serves stale cache when offline', () async {
      var now = DateTime(2026, 12, 1, 10, 0);
      var failNetwork = false;
      var indexCalls = 0;
      var routeCalls = 0;

      const ujiRoute = ExampleRoute(
        id: 'kansai-uji-morning',
        title: '宇治早晨散步',
        area: '京都・宇治',
        anime: ['響け！ユーフォニアム'],
        groups: [
          RouteGroup(
            title: '午前',
            places: [
              RoutePlace(
                name: '宇治橋',
                lat: 34.8923,
                lng: 135.8069,
              ),
            ],
          ),
        ],
      );

      final client = MockClient((req) async {
        if (failNetwork) {
          throw const SocketException('offline');
        }
        if (req.url.path.endsWith('/index.json')) {
          indexCalls++;
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'format': exampleRouteFormat,
                'routes': [ujiRoute.summary.toJson()],
              }),
            ),
            200,
          );
        }
        if (req.url.path.endsWith('/kansai-uji-morning.json')) {
          routeCalls++;
          return http.Response.bytes(
            utf8.encode(jsonEncode(ujiRoute.toJson())),
            200,
          );
        }
        return http.Response('', 404);
      });

      final curated = CuratedRoutesCatalogSource(
        ExampleRoutesSource(client, Uri.https('example.com', '/routes/')),
        cacheTtl: const Duration(minutes: 10),
        now: () => now,
      );

      // First query fetches index + route once.
      final first = await curated.queryNearby(
        lat: 34.8904,
        lng: 135.8007,
        radiusMeters: 1500,
      );
      expect(first, hasLength(1));
      expect(indexCalls, 1);
      expect(routeCalls, 1);

      // Repeated queries within TTL make zero extra network calls.
      now = now.add(const Duration(minutes: 5));
      await curated.queryNearby(
        lat: 34.8904,
        lng: 135.8007,
        radiusMeters: 1500,
      );
      await curated.searchWorks('宇治');
      await curated.getWorkSpots('route:kansai-uji-morning');
      expect(indexCalls, 1);
      expect(routeCalls, 1);

      // Past TTL while offline -> falls back to stale cache seamlessly.
      now = now.add(const Duration(minutes: 20));
      failNetwork = true;
      final offlineNearby = await curated.queryNearby(
        lat: 34.8904,
        lng: 135.8007,
        radiusMeters: 1500,
      );
      expect(offlineNearby, hasLength(1));
      expect(offlineNearby.single.nearestSpotName, '宇治橋');
    });
  });

  group('CompositePilgrimageCatalog', () {
    test('survives partial backend failure and merges duplicates preferring details', () async {
      final failing = _StubSource(
        kind: CatalogSourceKind.anitabi,
        onSearch: (_) async => throw const SocketException('Anitabi down'),
        onNearby: () async => throw const SocketException('Anitabi down'),
        onSpots: (_) async => throw const SocketException('Anitabi down'),
      );
      final healthy = _StubSource(
        kind: CatalogSourceKind.curatedRoutes,
        onSearch: (_) async => const [
          CatalogWorkSummary(
            workId: 'route:uji',
            title: '宇治線',
            source: CatalogSourceKind.curatedRoutes,
            hasDetails: true,
          ),
        ],
        onNearby: () async => const [
          NearbyWorkHit(
            work: CatalogWorkSummary(
              workId: 'route:uji',
              title: '宇治線',
              source: CatalogSourceKind.curatedRoutes,
            ),
            matchedSpotCount: 2,
            minDistanceMeters: 120,
            nearestLat: 34.89,
            nearestLng: 135.80,
          ),
        ],
        onSpots: (_) async => const [
          CatalogSpot(
            id: 'p1',
            workId: 'route:uji',
            name: '宇治駅',
            lat: 34.89,
            lng: 135.80,
          ),
        ],
      );

      final composite = CompositePilgrimageCatalog([failing, healthy]);
      expect((await composite.searchWorks('uji')).single.workId, 'route:uji');
      expect(
        (await composite.queryNearby(lat: 34.89, lng: 135.80, radiusMeters: 500))
            .single
            .minDistanceMeters,
        120,
      );
      expect((await composite.getWorkSpots('route:uji')).single.name, '宇治駅');
    });

    test('deduplicates duplicate workId preferring hasDetails and rethrows when all fail', () async {
      final metaOnly = _StubSource(
        kind: CatalogSourceKind.bangumi,
        onSearch: (_) async => const [
          CatalogWorkSummary(
            workId: '115908',
            title: 'Hibike',
            coverUrl: 'https://bgm.example/cover.jpg',
            source: CatalogSourceKind.bangumi,
            hasDetails: false,
          ),
        ],
        onNearby: () async => const [],
        onSpots: (_) async => const [],
      );
      final detailed = _StubSource(
        kind: CatalogSourceKind.anitabi,
        onSearch: (_) async => const [
          CatalogWorkSummary(
            workId: '115908',
            title: '響け！ユーフォニアム',
            spotCount: 42,
            source: CatalogSourceKind.anitabi,
            hasDetails: true,
          ),
        ],
        onNearby: () async => const [],
        onSpots: (_) async => const [],
      );

      final merged = await CompositePilgrimageCatalog([metaOnly, detailed])
          .searchWorks('hibike');
      expect(merged, hasLength(1));
      expect(merged.single.hasDetails, isTrue);
      expect(merged.single.spotCount, 42);
      expect(merged.single.coverUrl, 'https://bgm.example/cover.jpg');

      final broken = CompositePilgrimageCatalog([
        _StubSource(
          kind: CatalogSourceKind.anitabi,
          onSearch: (_) async => throw const SocketException('all down'),
          onNearby: () async => throw const SocketException('all down'),
          onSpots: (_) async => throw const SocketException('all down'),
        ),
      ]);
      await expectLater(
        broken.searchWorks('x'),
        throwsA(isA<SocketException>()),
      );
      await expectLater(
        broken.queryNearby(lat: 35, lng: 135, radiusMeters: 500),
        throwsA(isA<SocketException>()),
      );
      await expectLater(
        broken.getWorkSpots('1'),
        throwsA(isA<SocketException>()),
      );
    });

    test('getWorkSpots surfaces outage when unrelated source returns empty', () async {
      final curatedEmpty = _StubSource(
        kind: CatalogSourceKind.curatedRoutes,
        onSearch: (_) async => const [],
        onNearby: () async => const [],
        onSpots: (_) async => const [],
      );
      final anitabiOutage = _StubSource(
        kind: CatalogSourceKind.anitabi,
        onSearch: (_) async => const [],
        onNearby: () async => const [],
        onSpots: (_) async =>
            throw const AnitabiStaticDataUnavailableException(blocked: true),
      );
      final composite = CompositePilgrimageCatalog([curatedEmpty, anitabiOutage]);
      await expectLater(
        composite.getWorkSpots('115908'),
        throwsA(isA<AnitabiStaticDataUnavailableException>()
            .having((e) => e.blocked, 'blocked', isTrue)),
      );
    });
  });
}

class _StubSource implements PilgrimageCatalogSource {
  @override
  final CatalogSourceKind kind;
  final Future<List<CatalogWorkSummary>> Function(String query) onSearch;
  final Future<List<NearbyWorkHit>> Function() onNearby;
  final Future<List<CatalogSpot>> Function(String workId) onSpots;

  const _StubSource({
    required this.kind,
    required this.onSearch,
    required this.onNearby,
    required this.onSpots,
  });

  @override
  Future<List<CatalogWorkSummary>> searchWorks(String query, {int limit = 20}) =>
      onSearch(query);

  @override
  Future<List<NearbyWorkHit>> queryNearby({
    required double lat,
    required double lng,
    required double radiusMeters,
    int limit = 50,
  }) =>
      onNearby();

  @override
  Future<List<CatalogSpot>> getWorkSpots(String workId) => onSpots(workId);
}
