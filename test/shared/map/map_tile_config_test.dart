import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_planner/features/home/widgets/home_mini_map.dart';
import 'package:trip_planner/features/library/widgets/place_page_parts.dart';
import 'package:trip_planner/shared/map/app_map.dart';
import 'package:trip_planner/shared/theme/app_theme.dart';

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

    testWidgets('AppMap renders custom attribution and respects maxNativeZoom > 19 floor', (
      tester,
    ) async {
      const highZoomConfig = MapTileConfig(
        urlTemplate: 'https://tiles.example.org/{z}/{x}/{y}.png',
        attribution: '© Custom Map Vendor',
        maxNativeZoom: 21,
      );
      await tester.pumpWidget(
        ProviderScope(
          key: const ValueKey('high-zoom'),
          overrides: [
            mapTilesProvider.overrideWithValue(true),
            mapTileConfigProvider.overrideWithValue(highZoomConfig),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 300,
                height: 300,
                child: AppMap(
                  center: LatLng(35, 135),
                  zoom: 25,
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('© Custom Map Vendor'), findsOneWidget);
      final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
      expect(map.options.maxZoom, 21.0);

      // Lower maxNativeZoom keeps the mapMaxZoom (19.0) floor so cluster/fit zooms stay valid.
      const lowZoomConfig = MapTileConfig(
        urlTemplate: 'https://tiles.example.org/{z}/{x}/{y}.png',
        attribution: '© Low Zoom Tiles',
        maxNativeZoom: 16,
      );
      await tester.pumpWidget(
        ProviderScope(
          key: const ValueKey('low-zoom'),
          overrides: [
            mapTilesProvider.overrideWithValue(true),
            mapTileConfigProvider.overrideWithValue(lowZoomConfig),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 300,
                height: 300,
                child: AppMap(
                  center: LatLng(35, 135),
                  zoom: 25,
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text('© Low Zoom Tiles'), findsOneWidget);
      final lowMap = tester.widget<FlutterMap>(find.byType(FlutterMap));
      expect(lowMap.options.maxZoom, mapMaxZoom);
    });

    testWidgets('HomeMiniMap and LocationCard reflect mapTileConfigProvider attribution', (
      tester,
    ) async {
      const pin = MapPin(
        id: 'p1',
        point: LatLng(34.89, 135.80),
        name: 'Uji',
        color: Colors.teal,
      );

      // Default OSM attribution
      await tester.pumpWidget(
        ProviderScope(
          key: const ValueKey('location-default'),
          overrides: [mapTilesProvider.overrideWithValue(false)],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(
              body: LocationCard(lat: 34.89, lng: 135.80),
            ),
          ),
        ),
      );
      expect(find.textContaining('© OpenStreetMap contributors'), findsOneWidget);

      // Custom attribution in LocationCard
      const custom = MapTileConfig(
        urlTemplate: 'https://tiles.example.org/{z}/{x}/{y}.png',
        attribution: '© Custom Tile Co',
      );
      await tester.pumpWidget(
        ProviderScope(
          key: const ValueKey('location-custom'),
          overrides: [
            mapTilesProvider.overrideWithValue(false),
            mapTileConfigProvider.overrideWithValue(custom),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(
              body: LocationCard(lat: 34.89, lng: 135.80),
            ),
          ),
        ),
      );
      expect(find.textContaining('© Custom Tile Co'), findsOneWidget);
      expect(find.textContaining('OpenStreetMap'), findsNothing);

      // Custom attribution in HomeMiniMap
      await tester.pumpWidget(
        ProviderScope(
          key: const ValueKey('mini-custom'),
          overrides: [
            mapTilesProvider.overrideWithValue(true),
            mapTileConfigProvider.overrideWithValue(custom),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: HomeMiniMap(pins: const [pin], onOpen: () {}),
            ),
          ),
        ),
      );
      expect(find.text('© Custom Tile Co'), findsOneWidget);
    });
  });
}
