import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_planner/core/database/database.dart';
import 'package:trip_planner/core/l10n/l10n.dart';
import 'package:trip_planner/core/providers/database_provider.dart';
import 'package:trip_planner/core/services/locate.dart';
import 'package:trip_planner/features/auth/providers/auth_provider.dart';
import 'package:trip_planner/features/catalog/models/catalog_models.dart';
import 'package:trip_planner/features/catalog/providers/catalog_providers.dart';
import 'package:trip_planner/features/catalog/screens/explore_nearby_screen.dart';
import 'package:trip_planner/features/catalog/services/pilgrimage_catalog.dart';
import 'package:trip_planner/features/library/repositories/place_repository.dart';
import 'package:trip_planner/features/library/screens/place_screen.dart';
import 'package:trip_planner/features/library/services/anitabi_import.dart';
import 'package:trip_planner/features/library/services/place_search.dart';
import 'package:trip_planner/features/trip/repositories/trip_repository.dart';
import 'package:trip_planner/shared/map/app_map.dart';
import 'package:trip_planner/shared/theme/app_theme.dart';

Position _pos(double lat, double lng) => Position(
      latitude: lat,
      longitude: lng,
      timestamp: DateTime(2026, 12, 20),
      accuracy: 10,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );

class _FakeCatalog implements PilgrimageCatalogSource {
  Future<List<NearbyWorkHit>> Function(double lat, double lng, double radius)?
      onQueryNearby;
  Future<List<CatalogSpot>> Function(String workId)? onGetWorkSpots;
  final List<(double lat, double lng, double radius)> calls = [];

  @override
  CatalogSourceKind get kind => CatalogSourceKind.anitabi;

  @override
  Future<List<CatalogWorkSummary>> searchWorks(String query, {int limit = 20}) async =>
      const [];

  @override
  Future<List<CatalogSpot>> getWorkSpots(String workId) async =>
      onGetWorkSpots?.call(workId) ?? const [];

  @override
  Future<List<NearbyWorkHit>> queryNearby({
    required double lat,
    required double lng,
    required double radiusMeters,
    int limit = 50,
  }) async {
    calls.add((lat, lng, radiusMeters));
    return onQueryNearby?.call(lat, lng, radiusMeters) ?? const [];
  }
}

class _FakePlaceSearch extends PlaceSearch {
  List<FoundPlace> results = const [];
  final List<String> queries = [];

  @override
  Future<List<FoundPlace>> search(String query, {String language = 'ja,en'}) async {
    queries.add(query);
    return results;
  }
}

const _euphWork = CatalogWorkSummary(
  workId: '115908',
  title: '響け！ユーフォニアム',
  localizedTitle: '吹响吧！上低音号',
  area: '宇治',
  source: CatalogSourceKind.anitabi,
);

const _bocchiWork = CatalogWorkSummary(
  workId: 'route:shimokita',
  title: 'Bocchi Walk',
  area: 'Shimokitazawa',
  source: CatalogSourceKind.curatedRoutes,
);

const _euphHit = NearbyWorkHit(
  work: _euphWork,
  matchedSpotCount: 2,
  minDistanceMeters: 350,
  nearestLat: 34.8935,
  nearestLng: 135.8075,
  nearestSpotId: 's1',
  nearestSpotName: '宇治橋',
);

const _bocchiHit = NearbyWorkHit(
  work: _bocchiWork,
  matchedSpotCount: 1,
  minDistanceMeters: 1200,
  nearestLat: 35.6619,
  nearestLng: 139.6669,
  nearestSpotId: 'b1',
  nearestSpotName: 'STARRY',
);

void main() {
  late AppDatabase db;
  late _FakeCatalog catalog;
  late _FakePlaceSearch search;
  late Future<LocateResult> Function() locateFn;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    catalog = _FakeCatalog();
    search = _FakePlaceSearch();
    locateFn = () async => const LocateResult.failed(LocateProblem.denied);
    AnitabiImport.pendingFrames = PendingFrames.inMemory();
  });

  tearDown(() => db.close());

  Future<void> pump(
    WidgetTester tester, {
    Locale? locale,
    ExploreNearbyScreen screen = const ExploreNearbyScreen(),
  }) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        currentUserIdProvider.overrideWithValue('u1'),
        pilgrimageCatalogProvider.overrideWithValue(catalog),
        placeSearchProvider.overrideWithValue(search),
        locateProvider.overrideWithValue(() => locateFn()),
        mapTilesProvider.overrideWithValue(false),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: locale,
        localizationsDelegates:
            locale == null ? null : AppLocalizations.localizationsDelegates,
        supportedLocales:
            locale == null ? const [Locale('en')] : AppLocalizations.supportedLocales,
        home: screen,
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> disposeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('opens map-first, supports drag -> Search this area and tap anywhere',
      (tester) async {
    catalog.onQueryNearby = (lat, lng, radius) async => [_euphHit];
    await pump(tester);

    // Map is visible immediately with no target set yet.
    expect(find.byType(AppMap), findsOneWidget);
    expect(find.byType(CircleLayer), findsNothing);
    expect(find.byKey(const Key('exploreSearchThisAreaButton')), findsNothing);

    // Dragging the map shows the floating "Search this area" button.
    await tester.drag(find.byType(AppMap), const Offset(-120, 80));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('exploreSearchThisAreaButton')), findsOneWidget);

    await tester.tap(find.byKey(const Key('exploreSearchThisAreaButton')));
    await tester.pumpAndSettle();
    expect(catalog.calls, hasLength(1));
    expect(find.byType(CircleLayer), findsOneWidget);
    expect(find.textContaining('within 5 km of Selected area'), findsOneWidget);
    expect(find.byKey(const Key('exploreSearchThisAreaButton')), findsNothing);

    // Tapping anywhere on the map queries that tapped coordinate directly.
    await tester.tapAt(tester.getCenter(find.byType(AppMap)) + const Offset(0, -100));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(catalog.calls, hasLength(2));
    await disposeApp(tester);
  });

  testWidgets('preset tap, radius chip, and Trad/Simp anime filter work across map and list',
      (tester) async {
    catalog.onQueryNearby = (lat, lng, radius) async => [_euphHit, _bocchiHit];
    await pump(tester);

    await tester.tap(find.byKey(const ValueKey('explorePreset:uji')));
    await tester.pumpAndSettle();

    expect(catalog.calls.last.$3, 5000);
    expect(find.textContaining('2 works · 3 spots within 5 km of Uji, Kyoto'),
        findsOneWidget);

    // Switch to List mode from bottom map summary card.
    await tester.tap(find.byKey(const Key('exploreSwitchToListButton')));
    await tester.pumpAndSettle();
    expect(find.byType(AppMap), findsNothing);
    expect(find.byKey(const ValueKey('exploreHit:115908')), findsOneWidget);
    expect(find.byKey(const ValueKey('exploreHit:route:shimokita')), findsOneWidget);

    // Filter with Traditional Chinese matching Simplified localizedTitle.
    await tester.enterText(find.byKey(const Key('exploreAnimeFilterField')), '吹響');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('exploreHit:115908')), findsOneWidget);
    expect(find.byKey(const ValueKey('exploreHit:route:shimokita')), findsNothing);

    // Changing radius re-queries the catalog.
    await tester.tap(find.byKey(const ValueKey('exploreRadius:15000')));
    await tester.pumpAndSettle();
    expect(catalog.calls.last.$3, 15000);

    // Toggle back to Map mode via AppBar action.
    await tester.tap(find.byKey(const Key('exploreViewToggle')));
    await tester.pumpAndSettle();
    expect(find.byType(AppMap), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('area search supports Nominatim multi-result picker and typed coordinates',
      (tester) async {
    catalog.onQueryNearby = (lat, lng, radius) async => [_euphHit];
    search.results = const [
      FoundPlace(name: 'Uji Station', detail: 'JR Nara Line', at: LatLng(34.8904, 135.8007)),
      FoundPlace(name: 'Keihan Uji', detail: 'Keihan Uji Line', at: LatLng(34.8926, 135.8065)),
    ];
    await pump(tester);

    await tester.enterText(find.byKey(const Key('exploreAreaSearchField')), 'Uji');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(find.text('Choose a location'), findsOneWidget);
    expect(find.text('Keihan Uji'), findsOneWidget);
    await tester.tap(find.text('Keihan Uji'));
    await tester.pumpAndSettle();
    expect(catalog.calls.last.$1, closeTo(34.8926, 0.0001));

    // Typed coordinates bypass PlaceSearch completely.
    search.queries.clear();
    await tester.enterText(
      find.byKey(const Key('exploreAreaSearchField')),
      '35.0956, 138.8635',
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(search.queries, isEmpty);
    expect(catalog.calls.last.$1, closeTo(35.0956, 0.0001));
    await disposeApp(tester);
  });

  testWidgets('GPS button handles denied and found states', (tester) async {
    catalog.onQueryNearby = (lat, lng, radius) async => [_euphHit];
    await pump(tester);

    await tester.tap(find.byKey(const Key('exploreLocateButton')));
    await tester.pumpAndSettle();
    expect(find.text('Location permission was denied.'), findsOneWidget);

    locateFn = () async => LocateResult.found(_pos(34.89, 135.80));
    await tester.tap(find.byKey(const Key('exploreLocateButton')));
    await tester.pumpAndSettle();
    expect(find.textContaining('within 5 km of Current location'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('rapid area switching discards stale in-flight queryNearby results',
      (tester) async {
    final first = Completer<List<NearbyWorkHit>>();
    final second = Completer<List<NearbyWorkHit>>();
    var callCount = 0;
    catalog.onQueryNearby = (lat, lng, radius) {
      callCount++;
      return callCount == 1 ? first.future : second.future;
    };
    await pump(tester);

    await tester.tap(find.byKey(const Key('exploreViewToggle')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('explorePreset:uji')));
    await tester.pump();
    // Radius chip stays visible while loading, issuing a newer queryNearby call.
    await tester.tap(find.byKey(const ValueKey('exploreRadius:15000')));
    await tester.pump();

    // Second request resolves first with _bocchiHit.
    second.complete([_bocchiHit]);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('exploreHit:route:shimokita')), findsOneWidget);
    expect(find.byKey(const ValueKey('exploreHit:115908')), findsNothing);

    // Stale first request finishes later — must NOT overwrite newer results.
    first.complete([_euphHit]);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('exploreHit:route:shimokita')), findsOneWidget);
    expect(find.byKey(const ValueKey('exploreHit:115908')), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('spots sheet sorts by distance, toggles all spots, saves to library, and adds to trip',
      (tester) async {
    final trips = DriftTripRepository(db);
    final trip = await trips.createTrip(title: 'Uji Trip', ownerId: 'u1', dayCount: 1);

    catalog.onQueryNearby = (lat, lng, radius) async => [_euphHit];
    catalog.onGetWorkSpots = (workId) async => const [
          CatalogSpot(id: 'far', workId: '115908', name: 'Far Station', lat: 35.10, lng: 135.80),
          CatalogSpot(id: 's1', workId: '115908', name: '宇治橋', localizedName: '宇治桥', lat: 34.8935, lng: 135.8075),
        ];

    await pump(tester);
    await tester.tap(find.byKey(const ValueKey('explorePreset:uji')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exploreSwitchToListButton')));
    await tester.pumpAndSettle();

    // Open work spots sheet.
    await tester.tap(find.byKey(const ValueKey('exploreHit:115908')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('exploreSpot:s1')), findsOneWidget);
    expect(find.byKey(const ValueKey('exploreSpot:far')), findsNothing);

    // Toggle to show all spots in the work.
    await tester.tap(find.byKey(const Key('exploreShowAllSpotsToggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('exploreSpot:far')), findsOneWidget);

    // Save pre-selected nearby spot (s1) to library.
    await tester.tap(find.byKey(const Key('exploreSaveSpotsButton')));
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Saved 1 new spot to your library.'), findsOneWidget);
    expect(await DriftPlaceRepository(db).getPlace('anitabi:s1'), isNotNull);

    // Re-open sheet: s1 shows "In your library".
    await tester.tap(find.byKey(const ValueKey('exploreHit:115908')));
    await tester.pumpAndSettle();
    expect(find.textContaining('In your library'), findsOneWidget);

    // Tick far spot and add to trip.
    await tester.tap(find.byKey(const Key('exploreShowAllSpotsToggle')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('exploreSpot:far')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exploreAddToTripButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Uji Trip'));
    await tester.pumpAndSettle();

    final stops = await trips.getStopsForTrip(trip.id);
    expect(stops.map((s) => s.placeKey), ['anitabi:far']);
    await disposeApp(tester);
  });

  testWidgets('offline error shows retry button and recovers', (tester) async {
    var shouldFail = true;
    catalog.onQueryNearby = (lat, lng, radius) async {
      if (shouldFail) throw Exception('offline');
      return [_euphHit];
    };
    await pump(tester);

    await tester.tap(find.byKey(const ValueKey('explorePreset:uji')));
    await tester.pumpAndSettle();
    expect(find.textContaining("Couldn't load nearby spots"), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 work · 2 spots'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('PlaceScreen Explore nearby shortcut opens /explore at the place coordinates',
      (tester) async {
    await db.into(db.places).insert(PlacesCompanion.insert(
          placeKey: 'p1',
          name: 'Uji Bridge',
          lat: 34.8935,
          lng: 135.8075,
        ));
    catalog.onQueryNearby = (lat, lng, radius) async => [_euphHit];

    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/library/places/p1',
      routes: [
        GoRoute(
          path: '/library/places/:placeKey',
          builder: (_, s) => PlaceScreen(placeKey: s.pathParameters['placeKey']!),
        ),
        GoRoute(
          path: '/explore',
          builder: (_, s) {
            final q = s.uri.queryParameters;
            return ExploreNearbyScreen(
              initialLat: double.tryParse(q['lat'] ?? ''),
              initialLng: double.tryParse(q['lng'] ?? ''),
              initialLabel: q['label'],
            );
          },
        ),
      ],
    );

    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        currentUserIdProvider.overrideWithValue('u1'),
        pilgrimageCatalogProvider.overrideWithValue(catalog),
        placeSearchProvider.overrideWithValue(search),
        locateProvider.overrideWithValue(() => locateFn()),
        mapTilesProvider.overrideWithValue(false),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light,
        routerConfig: router,
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('placeExploreNearbyButton')));
    await tester.pumpAndSettle();

    expect(find.byType(ExploreNearbyScreen), findsOneWidget);
    expect(catalog.calls.single.$1, closeTo(34.8935, 0.0001));
    expect(catalog.calls.single.$2, closeTo(135.8075, 0.0001));
    expect(find.textContaining('within 5 km of Uji Bridge'), findsOneWidget);
    await disposeApp(tester);
  });

  for (final (name, locale, title, popularHint, searchThisArea, summaryPart, saveOne) in [
    (
      'zh_Hant',
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      '探索附近聖地',
      '隨意滑動地圖或點擊任意位置，即可查詢周邊動漫聖地。',
      '搜尋此區域',
      '京都・宇治 周邊 5 公里內共 1 部作品・2 個地點',
      '儲存 1 個地點',
    ),
    (
      'ja',
      const Locale('ja'),
      '周辺の聖地を探す',
      '地図を自由に動かしたりタップして、周辺の聖地スポットを探せます。',
      'このエリアを検索',
      '京都・宇治 の周囲 5 km に 1 作品・2 か所',
      '1 か所を保存',
    ),
  ]) {
    testWidgets('ExploreNearbyScreen map-first UI and spots sheet render in $name',
        (tester) async {
      catalog.onQueryNearby = (lat, lng, radius) async => [_euphHit];
      catalog.onGetWorkSpots = (workId) async => const [
            CatalogSpot(id: 's1', workId: '115908', name: '宇治橋', lat: 34.8935, lng: 135.8075),
          ];

      await pump(tester, locale: locale);
      expect(find.text(title), findsOneWidget);
      expect(find.text(popularHint), findsOneWidget);

      await tester.drag(find.byType(AppMap), const Offset(-100, 60));
      await tester.pumpAndSettle();
      expect(find.text(searchThisArea), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('explorePreset:uji')));
      await tester.pumpAndSettle();
      expect(find.text(summaryPart), findsOneWidget);

      await tester.tap(find.byKey(const Key('exploreSwitchToListButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('exploreHit:115908')));
      await tester.pumpAndSettle();
      expect(find.text(saveOne), findsOneWidget);
      await disposeApp(tester);
    });
  }
}
