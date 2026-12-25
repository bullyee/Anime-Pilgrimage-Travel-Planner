import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/testing.dart';
import 'package:trip_planner/core/database/database.dart';
import 'package:trip_planner/core/l10n/l10n.dart';
import 'package:trip_planner/core/providers/database_provider.dart';
import 'package:trip_planner/features/anime/models/bangumi_subject.dart';
import 'package:trip_planner/features/auth/providers/auth_provider.dart';
import 'package:trip_planner/features/catalog/models/catalog_models.dart';
import 'package:trip_planner/features/catalog/providers/catalog_providers.dart';
import 'package:trip_planner/features/catalog/services/anitabi_catalog_source.dart';
import 'package:trip_planner/features/library/repositories/place_repository.dart';
import 'package:trip_planner/features/library/screens/anitabi_import_screen.dart';
import 'package:trip_planner/features/library/services/anitabi_import.dart';
import 'package:trip_planner/features/poi/services/anitabi_static_data.dart';

AnitabiSpot _spot(String id, String name, {bool located = true, String? image}) => AnitabiSpot(
      id: id,
      name: name,
      lat: located ? 34.8935 : null,
      lng: located ? 135.8075 : null,
      episode: '1',
      seconds: 192,
      imageUrl: image,
      origin: '©Kyoto Animation',
      originUrl: 'https://example.org/frame',
    );

void main() {
  test('a spot is read from Anitabi\'s static data', () {
    final spot = AnitabiSpot.fromJson({
      'id': 'abc',
      'cn': '宇治桥',
      'name': '宇治橋',
      'geo': [34.8935, 135.8075],
      'ep': 3,
      's': 252,
      'mark': 'From the east bank',
      'image': 'https://image.anitabi.cn/points/1.jpg?plan=h160',
      'origin': 'Anitabi user',
      'originURL': 'https://example.org',
    })!;
    expect(spot.placeKey, 'anitabi:abc');
    expect(spot.name, '宇治橋', reason: 'the original-language name');
    expect(spot.hasLocation, isTrue);
    expect(spot.scene, 'Ep 3 · 4:12');
    expect(spot.imageUrl, endsWith('?plan=h360'));
    expect(AnitabiSpot.fromJson({'id': 'x', 'cn': '只有中文'})!.name, '只有中文');
    expect(AnitabiSpot.fromJson({'id': 'x', 'name': 'No geo'})!.hasLocation, isFalse);
    expect(AnitabiSpot.fromJson({'name': 'No id'}), isNull);
  });

  group('importSpots', () {
    late AppDatabase db;
    late PlaceRepository places;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      places = DriftPlaceRepository(db);
    });
    tearDown(() => db.close());

    test('new spots become saved, labelled places with their frame; others are counted, not changed', () async {
      await db.into(db.places).insert(PlacesCompanion.insert(
            placeKey: 'anitabi:old',
            name: 'My own name for it',
            lat: 1,
            lng: 2,
            visibility: const Value('trip_only'),
          ));
      final downloads = <String>[];
      final summary = await AnitabiImport.importSpots(
        places: places,
        bangumiId: '115908',
        animeName: '響け！ユーフォニアム',
        spots: [
          _spot('new', '宇治橋', image: 'https://image.anitabi.cn/1.jpg'),
          _spot('old', '朝霧橋', image: 'https://image.anitabi.cn/2.jpg'),
          _spot('far', '大吉山', located: false),
        ],
        download: (url) async {
          downloads.add(url);
          return '/frames/${downloads.length}.jpg';
        },
      );
      await summary.frames;

      expect((summary.added, summary.alreadySaved, summary.withoutLocation, summary.framesPending), (1, 1, 1, 1));
      expect(downloads, ['https://image.anitabi.cn/1.jpg'], reason: 'frames only for places that are new');

      final fresh = (await places.getPlace('anitabi:new'))!;
      expect(fresh.visibility, 'saved');
      expect(fresh.source, 'Anitabi');
      final old = (await places.getPlace('anitabi:old'))!;
      expect(old.name, 'My own name for it', reason: 'a saved place keeps its own facts');
      expect(old.visibility, 'saved');
      expect(await places.getPlace('anitabi:far'), isNull);

      final anime = (await places.getLabels(kind: 'anime')).single;
      expect(anime.bangumiId, '115908');
      expect((await places.getLabelsForPlace('anitabi:old')).single.id, anime.id);
      final frame = (await places.getReferenceImagesForPlace('anitabi:new')).single;
      expect(frame.localPath, '/frames/1.jpg');
      expect(frame.episode, '1');
      expect(frame.timestampS, 192);
      expect(frame.source, '©Kyoto Animation');
      expect(frame.animeLabelId, anime.id);
    });

    test('importing again fetches the frames whose download the app closing cut short, and only those', () async {
      final pending = PendingFrames.inMemory();
      final spots = [
        _spot('1', '宇治橋', image: 'https://image.anitabi.cn/1.jpg'),
        _spot('2', '朝霧橋', image: 'https://image.anitabi.cn/2.jpg'),
        _spot('3', '大吉山', image: 'https://image.anitabi.cn/3.jpg'),
      ];
      // 1 arrives, 2 is refused, and 3 is still downloading when the app closes.
      final first = await AnitabiImport.importSpots(
        places: places,
        bangumiId: '115908',
        animeName: '響け！ユーフォニアム',
        spots: spots,
        pending: pending,
        download: (url) async {
          if (url.endsWith('1.jpg')) return '/frames/1.jpg';
          if (url.endsWith('2.jpg')) return null;
          return Completer<String?>().future;
        },
      );
      await pumpEventQueue();
      AnitabiImport.forgetDownloadsInProgress();
      expect(first.framesPending, 3);

      final downloads = <String>[];
      final again = await AnitabiImport.importSpots(
        places: places,
        bangumiId: '115908',
        animeName: '響け！ユーフォニアム',
        spots: spots,
        pending: pending,
        download: (url) async {
          downloads.add(url);
          return '/frames/again.jpg';
        },
      );
      await again.frames;

      expect((again.added, again.alreadySaved, again.framesPending), (0, 3, 1));
      expect(downloads, ['https://image.anitabi.cn/3.jpg'], reason: 'a refused frame is not asked for again');
      expect((await places.getReferenceImagesForPlace('anitabi:1')).single.localPath, '/frames/1.jpg');
      expect(await places.getReferenceImagesForPlace('anitabi:2'), isEmpty);
      expect((await places.getReferenceImagesForPlace('anitabi:3')).single.localPath, '/frames/again.jpg');
      expect(await pending.contains('anitabi:3'), isFalse);
    });

    test('the list of cut-short downloads outlasts the app closing', () async {
      final dir = await Directory.systemTemp.createTemp('pending_frames');
      addTearDown(() => dir.delete(recursive: true));
      Future<File> file() async => File('${dir.path}/pending.json');

      await PendingFrames(file: file).addAll(['anitabi:1', 'anitabi:2']);
      final before = PendingFrames(file: file);
      await before.remove('anitabi:1');

      final after = PendingFrames(file: file);
      expect(await after.contains('anitabi:1'), isFalse);
      expect(await after.contains('anitabi:2'), isTrue);
    });
  });

  testWidgets('find the anime, tick the spots and import them into the library', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    AnitabiImport.pendingFrames = PendingFrames.inMemory();
    final router = GoRouter(initialLocation: '/start', routes: [
      GoRoute(
        path: '/start',
        builder: (context, _) => Scaffold(
          body: TextButton(onPressed: () => context.push('/import'), child: const Text('open import')),
        ),
      ),
      GoRoute(
        path: '/import',
        builder: (_, _) => AnitabiImportScreen(
          searchAnime: (q) async => [const BangumiSubject(id: '115908', name: '響け！ユーフォニアム', nameCn: '吹响吧！上低音号')],
          loadWork: (id) async => AnitabiWork(title: '響け！ユーフォニアム', spots: [
            // Tests have no network: the thumbnail fails and shows its placeholder.
            _spot('1', '宇治橋', image: 'https://image.anitabi.cn/points/1.jpg?plan=h360'),
            _spot('2', '朝霧橋'),
            _spot('3', '大吉山', located: false),
          ]),
        ),
      ),
    ]);
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db), currentUserIdProvider.overrideWithValue('u1')],
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('open import'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('animeSearchField')), 'euphonium');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('吹响吧！上低音号'), findsOneWidget, reason: 'the Chinese title shows under the Japanese one');
    await tester.tap(find.text('響け！ユーフォニアム'));
    await tester.pumpAndSettle();
    expect(find.text('2 spots · 1 without a location'), findsOneWidget);
    expect(find.text('Import 2 spots'), findsOneWidget, reason: 'everything importable starts ticked');

    await tester.tap(find.text('None'));
    await tester.pumpAndSettle();
    expect(find.text('Import 0 spots'), findsOneWidget);
    await tester.tap(find.text('With frames 1'));
    await tester.pumpAndSettle();
    expect(find.text('Import 1 spot'), findsOneWidget, reason: 'only 宇治橋 has a frame');
    await tester.tap(find.byKey(const Key('anitabiImportButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save to the library'));
    await tester.pumpAndSettle();

    final places = DriftPlaceRepository(db);
    expect(await places.getPlace('anitabi:1'), isNotNull);
    expect(await places.getPlace('anitabi:2'), isNull, reason: 'it was unticked');
    expect(find.text('open import'), findsOneWidget, reason: 'back where the import was opened');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('default screen search uses anitabiCatalogSourceProvider and displays spot count fallback', (tester) async {
    final stubCatalog = _FakeAnitabiCatalogSource((query) async {
      expect(query, '上低音号');
      return const [
        CatalogWorkSummary(
          workId: '115908',
          title: '響け！ユーフォニアム',
          localizedTitle: '吹响吧！上低音号',
          spotCount: 2,
          source: CatalogSourceKind.anitabi,
          hasDetails: true,
        ),
      ];
    });

    await tester.pumpWidget(ProviderScope(
      overrides: [
        anitabiCatalogSourceProvider.overrideWithValue(stubCatalog),
      ],
      child: MaterialApp(
        home: AnitabiImportScreen(loadWork: (_) async => null),
      ),
    ));

    await tester.enterText(find.byKey(const Key('animeSearchField')), '上低音号');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(find.text('響け！ユーフォニアム'), findsOneWidget);
    expect(find.text('吹响吧！上低音号'), findsOneWidget);
    expect(find.text('2 spots on Anitabi'), findsOneWidget);
  });

  testWidgets('search error stops spinner and displays inline message', (tester) async {
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        home: AnitabiImportScreen(
          searchAnime: (_) async => throw const SocketException('offline'),
          loadWork: (_) async => null,
        ),
      ),
    ));

    await tester.enterText(find.byKey(const Key('animeSearchField')), 'euphonium');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(
      find.text("Couldn't search anime right now. Check your connection and try again."),
      findsOneWidget,
    );
  });

  testWidgets('real AnitabiCatalogSource shows inline error when Bangumi and Anitabi are offline', (tester) async {
    AnitabiStaticData.resetPreferredHost();
    final tempCache = Directory.systemTemp.createTempSync('import_offline_test_');
    addTearDown(() {
      if (tempCache.existsSync()) tempCache.deleteSync(recursive: true);
    });
    final offlineClient = MockClient((_) async => throw const SocketException('offline'));
    final realSource = AnitabiCatalogSource(
      staticData: AnitabiStaticData(
        client: offlineClient,
        cacheDir: () async => tempCache,
      ),
      client: offlineClient,
    );

    await tester.pumpWidget(ProviderScope(
      overrides: [
        anitabiCatalogSourceProvider.overrideWithValue(realSource),
      ],
      child: MaterialApp(
        home: AnitabiImportScreen(loadWork: (_) async => null),
      ),
    ));

    await tester.enterText(find.byKey(const Key('animeSearchField')), 'euphonium');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    for (var i = 0; i < 20; i++) {
      await tester.pump();
      if (find.text("Couldn't search anime right now. Check your connection and try again.").evaluate().isNotEmpty) {
        break;
      }
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    }
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(
      find.text("Couldn't search anime right now. Check your connection and try again."),
      findsOneWidget,
    );
  });

  for (final (label, locale, searchHint, summary, importTwo, none, importZero, withFrames, importOne) in [
    (
      'zh_Hant',
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      '作品名稱，例如：響け！ユーフォニアム',
      '2 個地點 · 1 個無座標',
      '匯入 2 個地點',
      '無',
      '匯入 0 個地點',
      '有參考圖 1',
      '匯入 1 個地點',
    ),
    (
      'ja',
      const Locale('ja'),
      '作品名（例：響け！ユーフォニアム）',
      'スポット 2 件 · 座標なし 1 件',
      '2 件をインポート',
      'なし',
      '0 件をインポート',
      '比較画像あり 1',
      '1 件をインポート',
    ),
  ]) {
    testWidgets('AnitabiImportScreen renders in $label', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      AnitabiImport.pendingFrames = PendingFrames.inMemory();
      await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db), currentUserIdProvider.overrideWithValue('u1')],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AnitabiImportScreen(
            searchAnime: (q) async => [const BangumiSubject(id: '115908', name: '響け！ユーフォニアム', nameCn: '吹响吧！上低音号')],
            loadWork: (id) async => AnitabiWork(title: '響け！ユーフォニアム', spots: [
              _spot('1', '宇治橋', image: 'https://image.anitabi.cn/points/1.jpg?plan=h360'),
              _spot('2', '朝霧橋'),
              _spot('3', '大吉山', located: false),
            ]),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.text(searchHint), findsOneWidget);

      await tester.enterText(find.byKey(const Key('animeSearchField')), 'euphonium');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      await tester.tap(find.text('響け！ユーフォニアム'));
      await tester.pumpAndSettle();
      expect(find.text(summary), findsOneWidget);
      expect(find.text(importTwo), findsOneWidget);

      await tester.tap(find.text(none));
      await tester.pumpAndSettle();
      expect(find.text(importZero), findsOneWidget);
      await tester.tap(find.text(withFrames));
      await tester.pumpAndSettle();
      expect(find.text(importOne), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}

class _FakeAnitabiCatalogSource extends Fake implements AnitabiCatalogSource {
  final Future<List<CatalogWorkSummary>> Function(String query) _onSearch;

  _FakeAnitabiCatalogSource(this._onSearch);

  @override
  Future<List<CatalogWorkSummary>> searchWorks(
    String query, {
    int limit = 20,
  }) =>
      _onSearch(query);
}
