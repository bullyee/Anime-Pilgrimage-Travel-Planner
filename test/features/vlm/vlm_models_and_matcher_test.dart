import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/core/database/database.dart';
import 'package:trip_planner/features/vlm/models/vlm_poi_extraction.dart';
import 'package:trip_planner/features/vlm/services/vlm_candidate_matcher.dart';

Place _place({
  required String key,
  required String name,
  String? chineseName,
  required double lat,
  required double lng,
  String visibility = 'saved',
}) =>
    Place(
      placeKey: key,
      name: name,
      chineseName: chineseName,
      lat: lat,
      lng: lng,
      visibility: visibility,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

void main() {
  group('VlmPoiExtraction.fromJson', () {
    test('parses clean JSON with stringified coordinates and deduplicates queries', () {
      final parsed = VlmPoiExtraction.fromJson({
        'spotName': '  宇治橋  ',
        'animeTitle': '響け！ユーフォニアム',
        'area': '京都府宇治市',
        'address': '宇治東内',
        'episode': 'OP',
        'spotNote': '三の間附近',
        'lat': '34.8921',
        'lng': '135.8075',
        'searchQueries': ['宇治橋 京都', '  宇治橋 京都  ', 'Uji Bridge', ''],
        'confidence': 'HIGH',
      });

      expect(parsed.spotName, '宇治橋');
      expect(parsed.animeTitle, '響け！ユーフォニアム');
      expect(parsed.area, '京都府宇治市');
      expect(parsed.episode, 'OP');
      expect(parsed.hasCoordinates, isTrue);
      expect(parsed.lat, 34.8921);
      expect(parsed.lng, 135.8075);
      expect(parsed.searchQueries, ['宇治橋 京都', 'Uji Bridge']);
      expect(parsed.bestSearchQuery, '宇治橋 京都');
      expect(parsed.confidence, VlmConfidence.high);
      expect(parsed.isEmpty, isFalse);
    });

    test('rejects sentinel (0,0), half-missing, NaN, and out-of-range coordinates', () {
      for (final coords in [
        {'lat': 0, 'lng': 0},
        {'lat': 34.89, 'lng': null},
        {'lat': 95.0, 'lng': 135.8},
        {'lat': 34.89, 'lng': 200.0},
        {'lat': double.nan, 'lng': 135.8},
        {'lat': 'invalid', 'lng': 135.8},
      ]) {
        final parsed = VlmPoiExtraction.fromJson(coords);
        expect(parsed.hasCoordinates, isFalse, reason: 'coords=$coords should be rejected');
        expect(parsed.lat, isNull);
        expect(parsed.lng, isNull);
      }
    });

    test('clamps long strings without splitting UTF-16 surrogate pairs (emoji boundary)', () {
      // 199 ASCII chars + 1 emoji (2 UTF-16 code units = 201 total) -> must clamp to 199, never split!
      final atBoundary = '${'a' * 199}🎵';
      final parsed = VlmPoiExtraction.fromJson({
        'spotName': atBoundary,
        'spotNote': '${'b' * 999}📷',
      });

      expect(parsed.spotName!.length, 199);
      expect(parsed.spotNote!.length, 999);
      // Confirm valid UTF-16 (no unpaired high/low surrogates).
      for (final unit in parsed.spotName!.codeUnits) {
        expect(unit < 0xD800 || unit > 0xDFFF, isTrue);
      }
      for (final unit in parsed.spotNote!.codeUnits) {
        expect(unit < 0xD800 || unit > 0xDFFF, isTrue);
      }
    });

    test('bestSearchQuery falls back to spotName+area then address', () {
      expect(
        const VlmPoiExtraction(spotName: '宇治橋', area: '宇治市').bestSearchQuery,
        '宇治橋 宇治市',
      );
      expect(
        const VlmPoiExtraction(address: '京都府宇治市').bestSearchQuery,
        '京都府宇治市',
      );
      expect(const VlmPoiExtraction().isEmpty, isTrue);
    });

    test('falls back to low confidence instead of throwing when confidence is non-string', () {
      for (final raw in [0.9, 1, true, ['high']]) {
        final parsed = VlmPoiExtraction.fromJson({'spotName': '宇治橋', 'confidence': raw});
        expect(parsed.confidence, VlmConfidence.low);
      }
    });
  });

  group('matchExtractionToLibrary', () {
    final library = [
      _place(key: 'p_coords', name: 'Nearby Shrine', lat: 34.8922, lng: 135.8075),
      _place(key: 'p_cn', name: 'Keihan Obaku Station', chineseName: '京阪黃檗站', lat: 34.9292, lng: 135.8029),
      _place(key: 'p_partial', name: 'Uji Bridge West Gate', lat: 35.1000, lng: 135.9000),
      _place(key: 'p_trip_only', name: '宇治橋', lat: 34.8921, lng: 135.8075, visibility: 'trip_only'),
    ];

    test('matches by coordinates, chineseName exact, and partial name while ignoring trip_only', () {
      const extraction = VlmPoiExtraction(
        spotName: '京阪黃檗站',
        lat: 34.8921,
        lng: 135.8075,
        searchQueries: ['Uji Bridge'],
      );

      final matches = matchExtractionToLibrary(extraction, library);
      final keys = matches.map((m) => m.place.placeKey).toList();

      expect(keys, containsAll(['p_coords', 'p_cn', 'p_partial']));
      expect(keys, isNot(contains('p_trip_only')));
      expect(matches.firstWhere((m) => m.place.placeKey == 'p_coords').reason, 'coordinates');
      expect(matches.firstWhere((m) => m.place.placeKey == 'p_cn').reason, 'name_exact');
      expect(matches.firstWhere((m) => m.place.placeKey == 'p_partial').reason, 'name_partial');
      expect(matches.first.score, greaterThanOrEqualTo(matches.last.score));
    });

    test('caps results to 5 matches', () {
      final many = [
        for (var i = 0; i < 8; i++)
          _place(key: 'p_$i', name: 'Uji Spot $i', lat: 34.8921, lng: 135.8075),
      ];
      const extraction = VlmPoiExtraction(spotName: 'Uji Spot', lat: 34.8921, lng: 135.8075);
      expect(matchExtractionToLibrary(extraction, many), hasLength(5));
    });
  });
}
