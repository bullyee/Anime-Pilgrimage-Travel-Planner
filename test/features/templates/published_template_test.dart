import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/features/routes/models/example_route.dart';
import 'package:trip_planner/features/routes/route_page_html.dart';
import 'package:trip_planner/features/sharing/web_join_help.dart';
import 'package:trip_planner/features/templates/models/published_template.dart';

void main() {
  group('template codes', () {
    test('isTemplateCode accepts valid 6-char uppercase codes starting with a letter', () {
      expect(isTemplateCode('K7MN2P'), isTrue);
      expect(isTemplateCode('ABCDEF'), isTrue);
      expect(isTemplateCode('Z99999'), isTrue);
    });

    test('isTemplateCode rejects lowercase, leading digits, ambiguous chars, wrong lengths', () {
      expect(isTemplateCode('k7mn2p'), isFalse);
      expect(isTemplateCode('2ABCDE'), isFalse);
      expect(isTemplateCode('K7MNO2'), isFalse, reason: 'O excluded');
      expect(isTemplateCode('K7MN02'), isFalse, reason: '0 excluded');
      expect(isTemplateCode('K7MNI2'), isFalse, reason: 'I excluded');
      expect(isTemplateCode('K7MNL2'), isFalse, reason: 'L excluded');
      expect(isTemplateCode('K7MN12'), isFalse, reason: '1 excluded');
      expect(isTemplateCode('K7MN2'), isFalse);
      expect(isTemplateCode('K7MN2PQ'), isFalse);
      expect(isTemplateCode('kansai-uji-obaku'), isFalse);
    });

    test('normalizeTemplateCode parses raw input and /t/ URLs', () {
      expect(normalizeTemplateCode('  k7mn2p '), 'K7MN2P');
      expect(normalizeTemplateCode('https://trip-planner-2775c.web.app/t/k7mn2p'), 'K7MN2P');
      expect(normalizeTemplateCode('https://trip-planner-2775c.web.app/t/K7MN2P/?ref=x'), 'K7MN2P');
      expect(normalizeTemplateCode('not-a-code'), isNull);
      expect(normalizeTemplateCode(''), isNull);
    });

    test('generateTemplateCode produces 100 valid codes', () {
      final rng = Random(42);
      for (var i = 0; i < 100; i++) {
        final code = generateTemplateCode(rng);
        expect(isTemplateCode(code), isTrue, reason: 'generated invalid code $code');
      }
    });

    test('templateSourceTripHash is deterministic and scoped by author and trip', () {
      final h1 = templateSourceTripHash('alice', 'trip-1');
      final h2 = templateSourceTripHash('alice', 'trip-1');
      final h3 = templateSourceTripHash('bob', 'trip-1');
      final h4 = templateSourceTripHash('alice', 'trip-2');
      expect(h1, h2);
      expect(h1, matches(RegExp(r'^[a-f0-9]{64}$')));
      expect(h1, isNot(h3));
      expect(h1, isNot(h4));
    });
  });

  group('sanitization & serialization', () {
    test('sanitizeTemplateRoute strips non-Anitabi images and clamps UTF-16 including emoji boundaries', () {
      final longTitle = '${'a' * 299}😀extra';
      final route = ExampleRoute(
        id: 'raw-route',
        title: longTitle,
        description: 'b' * 550,
        anime: const ['Hibike! Euphonium', 'Hibike! Euphonium', '  '],
        groups: const [
          RouteGroup(
            title: 'Day 1',
            places: [
              RoutePlace(
                name: 'Uji Bridge',
                lat: 34.8921,
                lng: 135.8075,
                frames: [
                  RouteFrame(
                    image: 'https://image.anitabi.cn/points/42/ok.jpg',
                    anime: 'Hibike! Euphonium',
                    episode: '1',
                    shot: RouteShot(lat: 34.892, lng: 135.8079, note: 'Spot A'),
                  ),
                  RouteFrame(
                    image: 'https://drive.google.com/uc?id=private',
                    episode: '2',
                    shot: RouteShot(lat: 34.892, lng: 135.8079, note: 'Private pic kept as spot'),
                  ),
                  RouteFrame(
                    image: 'https://evil.example.com/no-shot.jpg',
                    episode: '3',
                  ),
                ],
              ),
            ],
          ),
        ],
      );

      final safe = sanitizeTemplateRoute(route, code: 'K7MN2P', title: route.title, description: route.description);
      expect(safe.id, 'k7mn2p', reason: 'ExampleRoute.fromJson requires lowercase id');
      expect(safe.title.length, 299, reason: 'must not split UTF-16 surrogate pair');
      expect(safe.description!.length, 500);
      expect(safe.anime, ['Hibike! Euphonium']);
      expect(safe.credits, [RouteCredit.anitabi]);
      final frames = safe.groups.single.places.single.frames;
      expect(frames.length, 2, reason: 'unpictured frame with no shot must be dropped');
      expect(frames[0].image, 'https://image.anitabi.cn/points/42/ok.jpg');
      expect(frames[1].image, isNull, reason: 'Drive URL must be stripped');
      expect(frames[1].shot?.note, 'Private pic kept as spot');
    });

    test('PublishedTemplate round-trips and strips injected non-Anitabi URLs on read', () {
      const route = ExampleRoute(
        id: 'k7mn2p',
        title: 'Uji Walk',
        anime: ['Hibike! Euphonium'],
        area: 'Uji',
        groups: [
          RouteGroup(
            title: 'River',
            places: [
              RoutePlace(
                name: 'Uji Bridge',
                lat: 34.8921,
                lng: 135.8075,
                frames: [
                  RouteFrame(
                    image: 'https://image.anitabi.cn/points/42/ok.jpg',
                    episode: '1',
                    shot: RouteShot(lat: 34.892, lng: 135.8079, note: 'San-no-ma'),
                  ),
                ],
              ),
            ],
          ),
        ],
        credits: [RouteCredit.anitabi],
      );
      final now = DateTime.utc(2026, 12, 20, 12, 0);
      final tpl = PublishedTemplate.fromRoute(
        code: 'K7MN2P',
        authorId: 'alice',
        authorName: 'Alice',
        sourceTripHash: templateSourceTripHash('alice', 't1'),
        route: route,
        copyCount: 3,
        createdAt: now,
        updatedAt: now,
      );

      final doc = tpl.toFirestore(
        createdAtValue: now.toIso8601String(),
        updatedAtValue: now.toIso8601String(),
      );
      // Simulate tampered coverUrl injected in DB.
      doc['coverUrl'] = 'https://evil.example.com/spoof.jpg';

      final parsed = PublishedTemplate.fromFirestore('K7MN2P', doc);
      expect(parsed.code, 'K7MN2P');
      expect(parsed.authorId, 'alice');
      expect(parsed.authorName, 'Alice');
      expect(parsed.copyCount, 3);
      expect(parsed.coverUrl, isNull, reason: 'non-Anitabi coverUrl must be stripped on read');
      expect(parsed.route.placeCount, 1);
      expect(parsed.route.frameCount, 1);
      expect(parsed.createdAt, now);
    });
  });

  group('filterAndSortTemplates', () {
    PublishedTemplate make(String code, String title, String anime, String area, int copies, int day) =>
        PublishedTemplate.fromRoute(
          code: code,
          authorId: 'u1',
          authorName: 'Author $code',
          route: ExampleRoute(
            id: code.toLowerCase(),
            title: title,
            anime: [anime],
            area: area,
            groups: const [
              RouteGroup(places: [RoutePlace(name: 'Spot', lat: 35, lng: 135)]),
            ],
          ),
          copyCount: copies,
          createdAt: DateTime.utc(2026, 12, day),
          updatedAt: DateTime.utc(2026, 12, day),
        );

    test('searches across title, anime, area, author, and code and sorts properly', () {
      final list = [
        make('AAAAAA', 'Kyoto Dawn', 'Hibike! Euphonium', 'Uji', 2, 10),
        make('BBBBBB', 'Kamakura Day', 'Bocchi the Rock!', 'Enoshima', 15, 5),
        make('CCCCCC', 'Hida Takayama', 'Hyouka', 'Gifu', 7, 20),
      ];

      final newest = filterAndSortTemplates(list, query: '', sort: TemplateSortOrder.newest);
      expect(newest.map((t) => t.code), ['CCCCCC', 'AAAAAA', 'BBBBBB']);

      final popular = filterAndSortTemplates(list, query: '', sort: TemplateSortOrder.mostCopied);
      expect(popular.map((t) => t.code), ['BBBBBB', 'CCCCCC', 'AAAAAA']);

      expect(
        filterAndSortTemplates(list, query: 'bocchi', sort: TemplateSortOrder.newest).map((t) => t.code),
        ['BBBBBB'],
      );
      expect(
        filterAndSortTemplates(list, query: 'gifu', sort: TemplateSortOrder.newest).map((t) => t.code),
        ['CCCCCC'],
      );
      expect(
        filterAndSortTemplates(list, query: 'aaaaaa', sort: TemplateSortOrder.newest).map((t) => t.code),
        ['AAAAAA'],
      );
    });
  });

  group('cover candidates, web intent & OpenGraph deduplication', () {
    test('templateCoverCandidates deduplicates and filters to allowed Anitabi hosts', () {
      const route = ExampleRoute(
        id: 'k7mn2p',
        title: 'Test',
        groups: [
          RouteGroup(
            places: [
              RoutePlace(
                name: 'P1',
                lat: 35,
                lng: 135,
                frames: [
                  RouteFrame(image: 'https://image.anitabi.cn/points/1/a.jpg'),
                  RouteFrame(image: 'https://evil.example.com/bad.jpg'),
                  RouteFrame(image: 'https://image.anitabi.cn/points/1/a.jpg'),
                  RouteFrame(image: 'https://img-tc.anitabi.cn/points/1/b.jpg'),
                ],
              ),
            ],
          ),
        ],
      );
      expect(templateCoverCandidates(route), [
        'https://image.anitabi.cn/points/1/a.jpg',
        'https://img-tc.anitabi.cn/points/1/b.jpg',
      ]);

      final customCover = PublishedTemplate.fromRoute(
        code: 'K7MN2P',
        authorId: 'u1',
        authorName: 'Alice',
        route: route,
        coverUrl: 'https://img-tc.anitabi.cn/points/1/b.jpg',
      );
      expect(customCover.coverUrl, 'https://img-tc.anitabi.cn/points/1/b.jpg');

      final invalidFallback = PublishedTemplate.fromRoute(
        code: 'K7MN2P',
        authorId: 'u1',
        authorName: 'Alice',
        route: route,
        coverUrl: 'https://evil.example.com/bad.jpg',
      );
      expect(invalidFallback.coverUrl, 'https://image.anitabi.cn/points/1/a.jpg');
    });

    test('openRouteInAppUrl builds Android intent URL with fallback', () {
      final url = openRouteInAppUrl('K7MN2P');
      expect(url, startsWith('intent://trip-planner-2775c.web.app/t/K7MN2P#Intent;'));
      expect(url, contains('package=$androidAppPackage;'));
      expect(url, contains('S.browser_fallback_url=${Uri.encodeComponent(apkReleasesUrl)};end'));
    });

    test('routePageHtml strips default OG/Twitter/canonical tags so no duplicates remain', () {
      const baseHtml = '''<!DOCTYPE html>
<html>
<head>
  <meta name="description" content="Default desc">
  <meta property="og:title" content="Default Title">
  <meta property="og:image" content="https://example.com/default.png">
  <meta name="twitter:card" content="summary">
  <meta name="twitter:title" content="Default Title">
  <link rel="canonical" href="https://example.com/">
  <title>Default Title</title>
</head>
<body></body>
</html>''';
      final rendered = routePageHtml(
        baseHtml,
        title: 'Uji Route',
        description: 'Day walk',
        image: 'https://image.anitabi.cn/points/42/a.jpg',
        url: 'https://trip-planner-2775c.web.app/t/uji',
      );
      expect(RegExp(r'property="og:title"').allMatches(rendered).length, 1);
      expect(RegExp(r'property="og:image"').allMatches(rendered).length, 1);
      expect(RegExp(r'name="twitter:card"').allMatches(rendered).length, 1);
      expect(RegExp(r'name="twitter:title"').allMatches(rendered).length, 1);
      expect(RegExp(r'rel="canonical"').allMatches(rendered).length, 1);
      expect(rendered, contains('<meta property="og:title" content="Uji Route">'));
      expect(rendered, isNot(contains('Default Title')));
    });
  });
}
