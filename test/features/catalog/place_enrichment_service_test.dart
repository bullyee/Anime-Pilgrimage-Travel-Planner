import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trip_planner/features/catalog/models/place_enrichment.dart';
import 'package:trip_planner/features/catalog/services/anitabi_catalog_source.dart';
import 'package:trip_planner/features/catalog/services/place_enrichment_service.dart';
import 'package:trip_planner/features/catalog/services/text_normalizer.dart';
import 'package:trip_planner/features/poi/services/anitabi_static_data.dart';

void main() {
  group('normalizeCatalogQuery', () {
    test('folds Traditional Chinese, full-width ASCII, and whitespace', () {
      expect(
        normalizeCatalogQuery('　吹響吧！上低音號　'),
        normalizeCatalogQuery('吹响吧!上低音号'),
      );
      expect(
        normalizeCatalogQuery('孤獨搖滾！ＢＯＣＣＨＩ'),
        '孤独摇滚!bocchi',
      );
      expect(
        normalizeCatalogQuery('  鎌倉   駅  '),
        '镰仓 站',
      );
    });
  });

  group('AnitabiCatalogSource multilingual offline search', () {
    late Directory cacheDir;

    setUp(() {
      AnitabiStaticData.resetPreferredHost();
      cacheDir = Directory.systemTemp.createTempSync('multilang_catalog_');
    });

    tearDown(() {
      if (cacheDir.existsSync()) {
        cacheDir.deleteSync(recursive: true);
      }
    });

    test('matches Traditional Chinese, English title (w[2]), and short alias (w[17])', () async {
      final gJson = jsonEncode([
        [
          [
            272510,
            '街角魔族',
            'Machikado Mazoku',
            'まちカドまぞく',
            '多摩市',
            '#cd6076',
            '/images/bangumi/272510.jpg',
            7.4,
            'TV',
            35.6499,
            139.4481,
            13.1,
            ['s1', 35.6499, 139.4481, 1],
            0,
            0,
            770,
            '/images/icon/272510.jpg',
            'まちカド',
          ],
          [
            115908,
            '吹响！上低音号',
            'Hibike! Euphonium',
            '響け！ユーフォニアム',
            '宇治市',
            0,
            0,
            0,
            'TV',
            0,
            0,
            0,
            ['u1', 34.8893, 135.8077, 1],
          ],
        ],
        10,
        'v1',
      ]);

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
        bangumiSearch: (_, {int limit = 20}) async =>
            throw const SocketException('offline'),
      );

      // Traditional Chinese matches Simplified Chinese title
      final tradHits = await source.searchWorks('吹響！上低音號');
      expect(tradHits.map((w) => w.workId), ['115908']);
      expect(tradHits.single.area, '宇治市');

      // English w[2] match
      final enHits = await source.searchWorks('machikado');
      expect(enHits.map((w) => w.workId), ['272510']);

      // Short alias w[17] match
      final aliasHits = await source.searchWorks('まちカド');
      expect(aliasHits.map((w) => w.workId), ['272510']);
    });
  });

  group('PlaceEnrichmentService', () {
    test('merges OSM Nominatim + Wikidata labels, caches LRU, and coalesces concurrent calls', () async {
      var nominatimCalls = 0;
      var wikidataCalls = 0;

      final client = MockClient((req) async {
        if (req.url.host == 'nominatim.openstreetmap.org') {
          nominatimCalls++;
          return http.Response.bytes(
            utf8.encode(jsonEncode({
              'osm_type': 'way',
              'osm_id': 123456,
              'category': 'amenity',
              'type': 'place_of_worship',
              'display_name': '宇治神社, 宇治市, 京都府, Japan',
              'namedetails': {
                'name': '宇治神社',
                'name:ja': '宇治神社',
              },
              'address': {
                'province': '京都府',
                'city': '宇治市',
                'country_code': 'jp',
              },
              'extratags': {
                'religion': 'shinto',
                'opening_hours': '09:00-17:00',
                'wikidata': 'Q11449689',
                'wikipedia': 'ja:宇治神社',
                'website': 'https://uji-jinja.example/',
              },
            })),
            200,
          );
        }
        if (req.url.host == 'www.wikidata.org') {
          wikidataCalls++;
          return http.Response.bytes(
            utf8.encode(jsonEncode({
              'entities': {
                'Q11449689': {
                  'labels': {
                    'zh-hant': {'value': '宇治神社（繁）'},
                    'zh-hans': {'value': '宇治神社（简）'},
                    'en': {'value': 'Uji Shrine'},
                  },
                },
              },
            })),
            200,
          );
        }
        return http.Response('unexpected', 404);
      });

      final service = PlaceEnrichmentService(
        client: client,
        delay: (_) async {},
      );

      // Concurrent first requests coalesce onto a single Nominatim + Wikidata roundtrip.
      final pair = await Future.wait([
        service.enrichSpot(spotKey: 'anitabi:s1', lat: 34.892, lng: 135.810),
        service.enrichSpot(spotKey: 'anitabi:s1', lat: 34.892, lng: 135.810),
      ]);
      expect(nominatimCalls, 1);
      expect(wikidataCalls, 1);

      final enriched = pair.first;
      expect(enriched.category, 'shrine');
      expect(enriched.openingHours, '09:00-17:00');
      expect(enriched.prefecture, '京都府');
      expect(enriched.city, '宇治市');
      expect(enriched.countryCode, 'JP');
      expect(enriched.osmId, 'W123456');
      expect(enriched.wikidataId, 'Q11449689');
      expect(enriched.wikipediaUrl, 'https://ja.wikipedia.org/wiki/%E5%AE%87%E6%B2%BB%E7%A5%9E%E7%A4%BE');
      expect(enriched.nameZhHant, '宇治神社（繁）');
      expect(enriched.nameEn, 'Uji Shrine');
      expect(enriched.sources, ['osm', 'wikidata']);

      // Cached follow-up with an override overlays warning/hours without network.
      const override = CatalogSpotOverride(
        spotKey: 'anitabi:s1',
        status: SpotOperationalStatus.privateNoPhoto,
        warning: 'Please avoid photographing near the residence gate.',
        openingHours: '09:00-16:30 (Winter)',
      );
      final overridden = await service.enrichSpot(
        spotKey: 'anitabi:s1',
        lat: 34.892,
        lng: 135.810,
        override: override,
      );
      expect(nominatimCalls, 1);
      expect(overridden.status, SpotOperationalStatus.privateNoPhoto);
      expect(overridden.openingHours, '09:00-16:30 (Winter)');
      expect(overridden.sources, ['osm', 'wikidata', 'override']);
    });

    test('enforces >= 1s spacing between distinct Nominatim lookups and degrades cleanly on 503', () async {
      var now = DateTime(2026, 12, 16, 12, 0, 0);
      final delays = <Duration>[];

      final client = MockClient((req) async {
        return http.Response('rate limited', 503);
      });

      final service = PlaceEnrichmentService(
        client: client,
        now: () => now,
        delay: (d) async {
          delays.add(d);
          now = now.add(d);
        },
      );

      final res1 = await service.enrichSpot(
        spotKey: 'anitabi:a',
        lat: 35.0,
        lng: 135.0,
        name: 'Kamo River',
        override: const CatalogSpotOverride(
          spotKey: 'anitabi:a',
          status: SpotOperationalStatus.demolished,
          warning: 'Rebuilt in 2025',
        ),
      );
      expect(res1.status, SpotOperationalStatus.demolished);
      expect(res1.warning, 'Rebuilt in 2025');
      expect(res1.nameJa, 'Kamo River');
      expect(res1.sources, ['override']);

      // Second lookup 200ms later must wait ~800ms before calling Nominatim.
      now = now.add(const Duration(milliseconds: 200));
      await service.enrichSpot(spotKey: 'anitabi:b', lat: 35.1, lng: 135.1);
      expect(delays, [const Duration(milliseconds: 800)]);
    });

    test('fetchCatalogOverrides parses valid overrides.json and handles missing cleanly', () async {
      final client = MockClient((req) async {
        if (req.url.toString() == 'https://mirror.example/catalog/overrides.json') {
          return http.Response.bytes(
            utf8.encode(jsonEncode({
              'schema': 1,
              'workAliases': {
                '328609': ['孤獨搖滾'],
              },
              'spotOverrides': {
                'anitabi:s1': {
                  'status': 'closed',
                  'warning': 'Temporarily closed for renovation',
                },
              },
            })),
            200,
          );
        }
        return http.Response('not found', 404);
      });

      final parsed = await PlaceEnrichmentService.fetchCatalogOverrides(
        client: client,
        mirrorRoot: Uri.parse('https://mirror.example/catalog'),
      );
      expect(parsed.workAliases['328609'], ['孤獨搖滾']);
      expect(
        parsed.spotOverrides['anitabi:s1']?.status,
        SpotOperationalStatus.closed,
      );

      final missing = await PlaceEnrichmentService.fetchCatalogOverrides(
        client: client,
        mirrorRoot: Uri.parse('https://missing.example/catalog'),
      );
      expect(missing.workAliases, isEmpty);
      expect(missing.spotOverrides, isEmpty);
    });
  });
}
