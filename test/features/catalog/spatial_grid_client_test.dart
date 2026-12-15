import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:trip_planner/features/catalog/services/anitabi_catalog_source.dart';
import 'package:trip_planner/features/catalog/services/catalog_mirror_config.dart';
import 'package:trip_planner/features/catalog/services/spatial_grid_client.dart';
import 'package:trip_planner/features/poi/services/anitabi_static_data.dart';

void main() {
  group('CatalogMirrorConfig', () {
    test('prepends default GitHub Pages mirror before upstream fallback hosts', () {
      final root = CatalogMirrorConfig.resolveMirrorRoot('');
      expect(root.toString(), defaultCatalogMirrorRoot);

      final urls = CatalogMirrorConfig.resolveAnitabiBaseUrls('');
      expect(urls.first, '$defaultCatalogMirrorRoot/d');
      expect(
        urls.sublist(1),
        AnitabiStaticData.defaultBaseUrls,
      );
    });

    test('normalizes custom mirror trailing slashes and supports disabling', () {
      final custom = CatalogMirrorConfig.resolveMirrorRoot(
        'https://mirror.example.org/snap///',
      );
      expect(custom.toString(), 'https://mirror.example.org/snap');
      expect(
        CatalogMirrorConfig.resolveAnitabiBaseUrls(
          'https://mirror.example.org/snap///',
        ).first,
        'https://mirror.example.org/snap/d',
      );

      for (final off in ['none', 'OFF', 'disabled', 'false']) {
        expect(CatalogMirrorConfig.resolveMirrorRoot(off), isNull);
        expect(
          CatalogMirrorConfig.resolveAnitabiBaseUrls(off),
          AnitabiStaticData.defaultBaseUrls,
        );
      }
    });
  });

  group('SpatialGridClient.coveringCellIds', () {
    test('computes single, multi-cell corner, negative, and antimeridian cells', () {
      expect(
        SpatialGridClient.coveringCellIds(
          lat: 34.89,
          lng: 135.80,
          radiusMeters: 2000,
        ),
        ['34_135'],
      );

      final corner = SpatialGridClient.coveringCellIds(
        lat: 35.001,
        lng: 136.001,
        radiusMeters: 2000,
      );
      expect(corner, unorderedEquals(['34_135', '34_136', '35_135', '35_136']));

      expect(
        SpatialGridClient.coveringCellIds(
          lat: -33.8688,
          lng: -70.6693,
          radiusMeters: 2000,
        ),
        ['-34_-71'],
      );

      final wrap = SpatialGridClient.coveringCellIds(
        lat: 0.5,
        lng: 179.99,
        radiusMeters: 5000,
      );
      expect(wrap, unorderedEquals(['0_179', '0_-180']));

      // Centered directly on the Equator + antimeridian touches all 4 quadrants.
      expect(
        SpatialGridClient.coveringCellIds(
          lat: 0.0,
          lng: 179.99,
          radiusMeters: 5000,
        ),
        unorderedEquals(['-1_179', '-1_-180', '0_179', '0_-180']),
      );

      // Oversized radius exceeds maxCells -> null (caller falls back to g.json)
      expect(
        SpatialGridClient.coveringCellIds(
          lat: 35.0,
          lng: 135.0,
          radiusMeters: 500000,
          maxCells: 25,
        ),
        isNull,
      );
    });
  });

  group('SpatialGridClient.queryNearby & AnitabiCatalogSource fallback', () {
    late Directory cacheDir;

    setUp(() {
      AnitabiStaticData.resetPreferredHost();
      cacheDir = Directory.systemTemp.createTempSync('spatial_grid_test_');
    });

    tearDown(() {
      if (cacheDir.existsSync()) {
        cacheDir.deleteSync(recursive: true);
      }
    });

    List<int> cellPayloadBytes({String version = 'v2026'}) {
      final obj = {
        'schema': 1,
        'cell': '34_135',
        'version': version,
        'works': {
          '115908': {
            't': '響け！ユーフォニアム',
            'cn': '吹响！上低音号',
            'n': 2,
          },
        },
        'spots': [
          ['115908', 's1', 34.8893, 135.8077, 1],
          ['115908', 's2', 34.8920, 135.8110, 2],
        ],
      };
      return utf8.encode(jsonEncode(obj));
    }

    List<int> gridIndexBytes(
      String cellSha256,
      int cellLength, {
      String version = 'v2026',
    }) {
      final index = {
        'schema': 1,
        'cellSizeDeg': 1,
        'version': version,
        'cells': {
          '34_135': {
            'w': 1,
            's': 2,
            'b': cellLength,
            'sha256': cellSha256,
          },
        },
      };
      return utf8.encode(jsonEncode(index));
    }

    test('fetches only indexed cells, verifies SHA-256, and caches results', () async {
      final cellBytes = cellPayloadBytes();
      final cellHash = sha256.convert(cellBytes).toString();
      final indexBytes = gridIndexBytes(cellHash, cellBytes.length);
      final requested = <String>[];

      final client = MockClient((req) async {
        requested.add(req.url.path);
        if (req.url.path.endsWith('/spatial/grid_index.json')) {
          return http.Response.bytes(indexBytes, 200);
        }
        if (req.url.path.endsWith('/spatial/cells/34_135.json')) {
          return http.Response.bytes(cellBytes, 200);
        }
        return http.Response('unexpected request', 404);
      });

      final grid = SpatialGridClient(
        client: client,
        mirrorRoot: Uri.parse('https://mirror.example/catalog'),
        cacheDir: () async => cacheDir,
      );

      // Center near cell corner covering 34_135 + unindexed 34_136/35_135/35_136:
      // must ONLY fetch grid_index.json and 34_135.json.
      final hits = await grid.queryNearby(
        lat: 34.999,
        lng: 135.999,
        radiusMeters: 25000,
      );
      expect(hits, isNotNull);
      expect(hits!, hasLength(1));
      expect(hits.single.work.workId, '115908');
      expect(hits.single.work.displayTitle, '吹响！上低音号 (響け！ユーフォニアム)');
      expect(hits.single.matchedSpotCount, 2);
      expect(requested, [
        '/catalog/spatial/grid_index.json',
        '/catalog/spatial/cells/34_135.json',
      ]);

      // Second query hits cache with zero additional HTTP calls.
      final cachedHits = await grid.queryNearby(
        lat: 34.8904,
        lng: 135.8007,
        radiusMeters: 2000,
      );
      expect(cachedHits, hasLength(1));
      expect(requested, hasLength(2));

      // Querying unindexed Pacific Ocean location returns [] without cell HTTP calls.
      final oceanHits = await grid.queryNearby(
        lat: 10.0,
        lng: 160.0,
        radiusMeters: 2000,
      );
      expect(oceanHits, isEmpty);
      expect(requested, hasLength(2));
    });

    test('prunes stale versioned cell shards from disk when dataset version advances', () async {
      final v1Bytes = cellPayloadBytes(version: 'v1');
      final v2Bytes = cellPayloadBytes(version: 'v2');
      var activeVersion = 'v1';
      var now = DateTime(2026, 12, 1, 12);

      final client = MockClient((req) async {
        final bytes = activeVersion == 'v1' ? v1Bytes : v2Bytes;
        final hash = sha256.convert(bytes).toString();
        if (req.url.path.endsWith('/spatial/grid_index.json')) {
          return http.Response.bytes(
            gridIndexBytes(hash, bytes.length, version: activeVersion),
            200,
          );
        }
        if (req.url.path.endsWith('/spatial/cells/34_135.json')) {
          return http.Response.bytes(bytes, 200);
        }
        return http.Response('not found', 404);
      });

      final grid = SpatialGridClient(
        client: client,
        mirrorRoot: Uri.parse('https://mirror.example/catalog'),
        cacheDir: () async => cacheDir,
        now: () => now,
      );

      expect(
        await grid.queryNearby(lat: 34.89, lng: 135.80, radiusMeters: 2000),
        hasLength(1),
      );
      final v1File = File(p.join(cacheDir.path, 'spatial_cell_34_135.v1.json'));
      expect(await v1File.exists(), isTrue);

      // Advance clock past indexMaxAge and switch mirror to v2.
      activeVersion = 'v2';
      now = now.add(const Duration(hours: 25));
      await File(p.join(cacheDir.path, 'spatial_grid_index.json'))
          .setLastModified(now.subtract(const Duration(hours: 25)));

      expect(
        await grid.queryNearby(lat: 34.89, lng: 135.80, radiusMeters: 2000),
        hasLength(1),
      );
      final v2File = File(p.join(cacheDir.path, 'spatial_cell_34_135.v2.json'));
      expect(await v1File.exists(), isFalse);
      expect(await v2File.exists(), isTrue);
    });

    test('tampered cell checksum forces safe null fallback to g.json in AnitabiCatalogSource', () async {
      final tamperedBytes = utf8.encode('{"schema":1,"works":{},"spots":[]}');
      const expectedDifferentHash =
          'ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff';
      final indexBytes =
          gridIndexBytes(expectedDifferentHash, tamperedBytes.length);

      final gJson = jsonEncode([
        [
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
            ['s1', 34.8893, 135.8077, 1],
          ],
        ],
        1,
        'v2026',
      ]);

      var requestedGJson = false;
      final client = MockClient((req) async {
        if (req.url.path.endsWith('/spatial/grid_index.json')) {
          return http.Response.bytes(indexBytes, 200);
        }
        if (req.url.path.endsWith('/spatial/cells/34_135.json')) {
          return http.Response.bytes(tamperedBytes, 200);
        }
        if (req.url.path.endsWith('/d/g.json')) {
          requestedGJson = true;
          return http.Response.bytes(utf8.encode(gJson), 200);
        }
        return http.Response('not found', 404);
      });

      final source = AnitabiCatalogSource(
        staticData: AnitabiStaticData(
          client: client,
          cacheDir: () async => cacheDir,
        ),
        spatialGridClient: SpatialGridClient(
          client: client,
          mirrorRoot: Uri.parse('https://mirror.example/catalog'),
          cacheDir: () async => cacheDir,
        ),
        bangumiSearch: (_, {int limit = 20}) async => const [],
      );

      final hits = await source.queryNearby(
        lat: 34.8904,
        lng: 135.8007,
        radiusMeters: 2000,
      );
      expect(requestedGJson, isTrue);
      expect(hits, hasLength(1));
      expect(hits.single.work.workId, '115908');
    });

    test('AnitabiCatalogSource fast-path does NOT download g.json when shard succeeds', () async {
      final cellBytes = cellPayloadBytes();
      final cellHash = sha256.convert(cellBytes).toString();
      final indexBytes = gridIndexBytes(cellHash, cellBytes.length);
      var downloadedGJson = false;

      final client = MockClient((req) async {
        if (req.url.path.endsWith('/spatial/grid_index.json')) {
          return http.Response.bytes(indexBytes, 200);
        }
        if (req.url.path.endsWith('/spatial/cells/34_135.json')) {
          return http.Response.bytes(cellBytes, 200);
        }
        if (req.url.path.endsWith('/d/g.json')) {
          downloadedGJson = true;
          return http.Response('should not hit', 500);
        }
        return http.Response('not found', 404);
      });

      final source = AnitabiCatalogSource(
        staticData: AnitabiStaticData(
          client: client,
          cacheDir: () async => cacheDir,
        ),
        spatialGridClient: SpatialGridClient(
          client: client,
          mirrorRoot: Uri.parse('https://mirror.example/catalog'),
          cacheDir: () async => cacheDir,
        ),
        bangumiSearch: (_, {int limit = 20}) async => const [],
      );

      final hits = await source.queryNearby(
        lat: 34.8904,
        lng: 135.8007,
        radiusMeters: 2000,
      );
      expect(downloadedGJson, isFalse);
      expect(hits, hasLength(1));
      expect(hits.single.matchedSpotCount, 2);
    });

    test('refreshes stale grid_index.json once when server updates cell within 24h', () async {
      final v1Cell = cellPayloadBytes(version: 'v1');
      final v2Cell = cellPayloadBytes(version: 'v2');
      final v1Hash = sha256.convert(v1Cell).toString();
      final v2Hash = sha256.convert(v2Cell).toString();
      final now = DateTime(2026, 12, 1, 12);
      var indexFetches = 0;

      // Seed a fresh v1 grid_index.json on disk, while the remote mirror already moved to v2.
      final diskIndex = File(p.join(cacheDir.path, 'spatial_grid_index.json'));
      diskIndex.writeAsBytesSync(gridIndexBytes(v1Hash, v1Cell.length, version: 'v1'));
      diskIndex.setLastModifiedSync(now.subtract(const Duration(minutes: 10)));

      final client = MockClient((req) async {
        if (req.url.path.endsWith('/spatial/grid_index.json')) {
          indexFetches++;
          return http.Response.bytes(
            gridIndexBytes(v2Hash, v2Cell.length, version: 'v2'),
            200,
          );
        }
        if (req.url.path.endsWith('/spatial/cells/34_135.json')) {
          return http.Response.bytes(v2Cell, 200);
        }
        return http.Response('not found', 404);
      });

      final grid = SpatialGridClient(
        client: client,
        mirrorRoot: Uri.parse('https://mirror.example/catalog'),
        cacheDir: () async => cacheDir,
        now: () => now,
      );

      final hits = await grid.queryNearby(
        lat: 34.8904,
        lng: 135.8007,
        radiusMeters: 2000,
      );
      expect(hits, isNotNull);
      expect(hits!, hasLength(1));
      expect(indexFetches, 1);
      final persisted = jsonDecode(diskIndex.readAsStringSync()) as Map<String, dynamic>;
      expect(persisted['version'], 'v2');
    });

    test('genuine checksum tampering refreshes once without looping and falls back to g.json', () async {
      final tamperedBytes = utf8.encode('{"schema":1,"works":{},"spots":[]}');
      const expectedHash =
          'ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff';
      final indexBytes = gridIndexBytes(expectedHash, tamperedBytes.length);
      var indexFetches = 0;
      var cellFetches = 0;
      var downloadedGJson = false;

      final gJson = jsonEncode([
        [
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
            ['s1', 34.8893, 135.8077, 1],
          ],
        ],
        1,
        'v2026',
      ]);

      final client = MockClient((req) async {
        if (req.url.path.endsWith('/spatial/grid_index.json')) {
          indexFetches++;
          return http.Response.bytes(indexBytes, 200);
        }
        if (req.url.path.endsWith('/spatial/cells/34_135.json')) {
          cellFetches++;
          return http.Response.bytes(tamperedBytes, 200);
        }
        if (req.url.path.endsWith('/d/g.json')) {
          downloadedGJson = true;
          return http.Response.bytes(utf8.encode(gJson), 200);
        }
        return http.Response('not found', 404);
      });

      final source = AnitabiCatalogSource(
        staticData: AnitabiStaticData(
          client: client,
          cacheDir: () async => cacheDir,
        ),
        spatialGridClient: SpatialGridClient(
          client: client,
          mirrorRoot: Uri.parse('https://mirror.example/catalog'),
          cacheDir: () async => cacheDir,
        ),
        bangumiSearch: (_, {int limit = 20}) async => const [],
      );

      final hits = await source.queryNearby(
        lat: 34.8904,
        lng: 135.8007,
        radiusMeters: 2000,
      );
      expect(indexFetches, 2); // initial fetch + 1 forced refresh
      expect(cellFetches, 1); // unchanged refreshed index stops before retrying cell
      expect(downloadedGJson, isTrue);
      expect(hits, hasLength(1));
    });

    test('corrupt UTF-8 responses and corrupt disk cache return null safely, and 404 triggers cooldown', () async {
      // Corrupt disk cache + invalid UTF-8 from server -> null without throwing, then cooldown skips repeat fetch.
      File(p.join(cacheDir.path, 'spatial_grid_index.json'))
          .writeAsBytesSync([0xFF, 0xFE, 0xFD]);
      var now = DateTime(2026, 12, 1, 12);
      var indexCalls = 0;

      final client = MockClient((req) async {
        if (req.url.path.endsWith('/spatial/grid_index.json')) {
          indexCalls++;
          if (indexCalls == 1) {
            return http.Response.bytes([0xFF, 0xFE, 0x00], 200);
          }
          return http.Response('not found', 404);
        }
        return http.Response('not found', 404);
      });

      final grid = SpatialGridClient(
        client: client,
        mirrorRoot: Uri.parse('https://mirror.example/catalog'),
        cacheDir: () async => cacheDir,
        failureCooldown: const Duration(minutes: 5),
        now: () => now,
      );

      expect(
        await grid.queryNearby(lat: 34.89, lng: 135.80, radiusMeters: 2000),
        isNull,
      );
      expect(indexCalls, 1);

      // Within failureCooldown -> 0 network requests.
      now = now.add(const Duration(minutes: 2));
      expect(
        await grid.queryNearby(lat: 34.89, lng: 135.80, radiusMeters: 2000),
        isNull,
      );
      expect(indexCalls, 1);

      // Past failureCooldown -> retries once, 404 triggers cooldown again.
      now = now.add(const Duration(minutes: 4));
      expect(
        await grid.queryNearby(lat: 34.89, lng: 135.80, radiusMeters: 2000),
        isNull,
      );
      expect(indexCalls, 2);
    });
  });
}
