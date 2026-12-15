import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_planner/shared/map/app_map.dart';

void main() {
  group('MapTileConfig', () {
    test('defaults to non-com.example package identifier and OSM URL', () {
      const cfg = MapTileConfig();
      expect(cfg.urlTemplate, defaultOsmTileUrl);
      expect(cfg.userAgentPackageName, defaultMapUserAgentPackage);
      expect(cfg.userAgentPackageName.startsWith('com.example'), isFalse);
      expect(cfg.attribution, defaultOsmAttribution);
      expect(cfg.additionalOptions, isEmpty);
      expect(cfg.maxNativeZoom, 19);
      expect(cfg.usesDefaultOsm, isTrue);

      // Backward-compatible top-level constants track the compliant defaults.
      expect(osmTileUrl, defaultOsmTileUrl);
      expect(mapUserAgentPackage, defaultMapUserAgentPackage);
    });

    test('resolve falls back on blank values and injects non-empty API key', () {
      final blank = MapTileConfig.resolve(
        tileUrl: '   ',
        userAgentPackage: '',
        attribution: ' ',
        apiKey: '  ',
        maxNativeZoom: 99,
      );
      expect(blank.urlTemplate, defaultOsmTileUrl);
      expect(blank.userAgentPackageName, defaultMapUserAgentPackage);
      expect(blank.attribution, defaultOsmAttribution);
      expect(blank.additionalOptions, isEmpty);
      expect(blank.maxNativeZoom, 22);
      expect(blank.usesDefaultOsm, isTrue);

      final custom = MapTileConfig.resolve(
        tileUrl: ' https://tiles.example.org/{z}/{x}/{y}.png?key={apiKey} ',
        userAgentPackage: ' app.tripplanner.custom ',
        attribution: ' © Custom Tiles ',
        apiKey: ' secret-token ',
        maxNativeZoom: 18,
      );
      expect(
        custom.urlTemplate,
        'https://tiles.example.org/{z}/{x}/{y}.png?key={apiKey}',
      );
      expect(custom.userAgentPackageName, 'app.tripplanner.custom');
      expect(custom.attribution, '© Custom Tiles');
      expect(custom.additionalOptions, {'apiKey': 'secret-token'});
      expect(custom.maxNativeZoom, 18);
      expect(custom.usesDefaultOsm, isFalse);
    });

    testWidgets('AppTileLayer reads overridden mapTileConfigProvider', (
      tester,
    ) async {
      const override = MapTileConfig(
        urlTemplate: 'https://cdn.example.net/tiles/{z}/{x}/{y}.png',
        userAgentPackageName: 'app.tripplanner.test',
        additionalOptions: {'apiKey': 'abc123'},
        maxNativeZoom: 17,
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [mapTileConfigProvider.overrideWithValue(override)],
          child: const MaterialApp(
            home: FlutterMap(
              options: MapOptions(initialCenter: LatLng(35, 135), initialZoom: 25),
              children: [AppTileLayer()],
            ),
          ),
        ),
      );

      final layer = tester.widget<TileLayer>(find.byType(TileLayer));
      expect(layer.urlTemplate, override.urlTemplate);
      expect(
        layer.tileProvider.headers['User-Agent'],
        'flutter_map (${override.userAgentPackageName})',
      );
      expect(layer.additionalOptions, {'apiKey': 'abc123'});
      expect(layer.maxNativeZoom, 17);
    });

    testWidgets('AppTileLayer falls back safely without ProviderScope', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: FlutterMap(
            options: MapOptions(initialCenter: LatLng(35, 135), initialZoom: 25),
            children: [AppTileLayer()],
          ),
        ),
      );

      final layer = tester.widget<TileLayer>(find.byType(TileLayer));
      expect(layer.urlTemplate, defaultOsmTileUrl);
      expect(
        layer.tileProvider.headers['User-Agent'],
        'flutter_map ($defaultMapUserAgentPackage)',
      );
      expect(
        layer.tileProvider.headers['User-Agent'],
        isNot(contains('com.example')),
      );
    });
  });
}
