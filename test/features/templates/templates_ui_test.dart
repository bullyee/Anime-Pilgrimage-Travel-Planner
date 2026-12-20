import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:trip_planner/core/database/database.dart';
import 'package:trip_planner/core/providers/database_provider.dart';
import 'package:trip_planner/features/auth/providers/auth_provider.dart';
import 'package:trip_planner/features/routes/models/example_route.dart';
import 'package:trip_planner/features/routes/providers/example_routes_providers.dart';
import 'package:trip_planner/features/routes/screens/example_routes_screen.dart';
import 'package:trip_planner/features/routes/widgets/web_route_app_banner.dart';
import 'package:trip_planner/features/sharing/web_join_help.dart';
import 'package:trip_planner/features/templates/models/published_template.dart';
import 'package:trip_planner/features/templates/providers/template_providers.dart';
import 'package:trip_planner/features/templates/repositories/template_repository.dart';
import 'package:trip_planner/features/templates/screens/template_detail_screen.dart';
import 'package:trip_planner/features/templates/widgets/publish_template_sheet.dart';
import 'package:trip_planner/features/library/repositories/place_repository.dart';
import 'package:trip_planner/features/trip/repositories/trip_repository.dart';
import 'package:trip_planner/l10n/app_localizations.dart';
import 'package:trip_planner/shared/map/app_map.dart';

class _FakeUser extends Fake implements User {
  @override
  final String uid;
  @override
  final String? displayName;
  @override
  final String? email;

  _FakeUser({required this.uid, this.displayName, this.email});
}

class _RecordedReport {
  final String code;
  final String reporterId;
  final TemplateReportReason reason;
  final String? note;
  const _RecordedReport(this.code, this.reporterId, this.reason, this.note);
}

class _FakeTemplateRepository implements TemplateRepository {
  final Map<String, PublishedTemplate> store = {};
  final List<_RecordedReport> reports = [];
  int _nextCode = 0;

  @override
  Future<PublishedTemplate?> getTemplate(String code) async => store[code.toUpperCase()];

  @override
  Future<void> incrementCopyCount(String code) async {
    final upper = code.toUpperCase();
    final cur = store[upper];
    if (cur == null) return;
    store[upper] = PublishedTemplate(
      code: cur.code,
      authorId: cur.authorId,
      authorName: cur.authorName,
      sourceTripHash: cur.sourceTripHash,
      title: cur.title,
      description: cur.description,
      area: cur.area,
      anime: cur.anime,
      coverUrl: cur.coverUrl,
      placeCount: cur.placeCount,
      frameCount: cur.frameCount,
      copyCount: cur.copyCount + 1,
      hidden: cur.hidden,
      createdAt: cur.createdAt,
      updatedAt: cur.updatedAt,
      route: cur.route,
    );
  }

  @override
  Future<List<PublishedTemplate>> listMyTemplates(String authorId, {int limit = 50}) async =>
      store.values.where((t) => t.authorId == authorId).take(limit).toList();

  @override
  Future<List<PublishedTemplate>> listPublishedTemplates({int limit = 100}) async =>
      store.values.where((t) => !t.hidden).take(limit).toList();

  @override
  Future<PublishedTemplate> publishTemplate({
    required String authorId,
    required String authorName,
    String? sourceTripHash,
    required ExampleRoute route,
    String? area,
    String? coverUrl,
  }) async {
    final codes = ['M7NP2Q', 'R8TW3V', 'X9YZ4K'];
    final code = codes[_nextCode++ % codes.length];
    final tpl = PublishedTemplate.fromRoute(
      code: code,
      authorId: authorId,
      authorName: authorName,
      sourceTripHash: sourceTripHash,
      route: route,
      area: area,
      coverUrl: coverUrl,
      createdAt: DateTime.utc(2026, 12, 20, 10, 0),
      updatedAt: DateTime.utc(2026, 12, 20, 10, 0),
    );
    store[code] = tpl;
    return tpl;
  }

  @override
  Future<void> reportTemplate({
    required String code,
    required String reporterId,
    required TemplateReportReason reason,
    String? note,
  }) async {
    reports.add(_RecordedReport(code, reporterId, reason, note?.trim().isEmpty ?? true ? null : note!.trim()));
  }

  @override
  Future<PublishedTemplate> republishTemplate({
    required String code,
    required String authorId,
    required String authorName,
    String? sourceTripHash,
    required ExampleRoute route,
    String? area,
    String? coverUrl,
    required PublishedTemplate existing,
  }) async {
    final tpl = PublishedTemplate.fromRoute(
      code: code,
      authorId: authorId,
      authorName: authorName,
      sourceTripHash: sourceTripHash ?? existing.sourceTripHash,
      route: route,
      area: area,
      coverUrl: coverUrl,
      copyCount: existing.copyCount,
      hidden: existing.hidden,
      createdAt: existing.createdAt,
      updatedAt: existing.updatedAt.add(const Duration(minutes: 5)),
    );
    store[code] = tpl;
    return tpl;
  }

  @override
  Future<void> unpublishTemplate({required String code}) async {
    store.remove(code.toUpperCase());
  }
}

void main() {
  late AppDatabase db;
  late _FakeTemplateRepository repo;

  PublishedTemplate sampleTemplate({
    String code = 'K7MN2P',
    String authorId = 'alice',
    String authorName = 'Alice',
    String title = 'Uji Euphonium Walk',
    String anime = 'Hibike! Euphonium',
    String area = 'Uji, Kyoto',
    int copyCount = 4,
    bool hidden = false,
    DateTime? updatedAt,
  }) {
    final ts = updatedAt ?? DateTime.utc(2026, 12, 18);
    return PublishedTemplate.fromRoute(
      code: code,
      authorId: authorId,
      authorName: authorName,
      route: ExampleRoute(
        id: code.toLowerCase(),
        title: title,
        description: 'Classic river walk along Uji River.',
        anime: [anime],
        area: area,
        groups: const [
          RouteGroup(
            title: 'Morning',
            places: [
              RoutePlace(
                name: 'Uji Bridge',
                lat: 34.8921,
                lng: 135.8075,
                frames: [
                  RouteFrame(
                    episode: '1',
                    shot: RouteShot(lat: 34.8920, lng: 135.8079, note: 'San-no-ma'),
                  ),
                ],
              ),
            ],
          ),
        ],
        credits: const [RouteCredit.anitabi],
      ),
      copyCount: copyCount,
      hidden: hidden,
      createdAt: ts,
      updatedAt: ts,
    );
  }

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = _FakeTemplateRepository();
  });

  tearDown(() => db.close());

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  Future<GoRouter> pumpApp(
    WidgetTester tester, {
    required String location,
    User? user,
    Locale? locale,
    double textScale = 1.0,
    Widget? homeOverride,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    if (textScale != 1.0) {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }

    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: '/host',
          builder: (_, _) => homeOverride ?? const SizedBox(),
        ),
        GoRoute(
          path: '/t',
          builder: (_, s) => ExampleRoutesScreen(
            initialTab: s.uri.queryParameters['tab'] == 'community' ? 1 : 0,
          ),
        ),
        GoRoute(
          path: '/t/:id',
          builder: (_, s) => TemplateDetailScreen(code: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/trips/:id',
          builder: (_, s) => Scaffold(body: Text('trip ${s.pathParameters['id']}')),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          templateRepositoryProvider.overrideWithValue(repo),
          authStateChangesProvider.overrideWith((_) => Stream.value(user)),
          currentUserIdProvider.overrideWithValue(user?.uid ?? 'guest_local_user'),
          mapTilesProvider.overrideWithValue(false),
          exampleRouteIndexProvider.overrideWith((_) async => const <ExampleRouteSummary>[]),
        ],
        child: MaterialApp.router(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('community tab: browse, search, sort, mine filter, and open by code', (tester) async {
    final alice = _FakeUser(uid: 'alice', displayName: 'Alice', email: 'alice@secret.test');
    repo.store['K7MN2P'] = sampleTemplate(
      code: 'K7MN2P',
      authorId: 'alice',
      title: 'Uji Euphonium Walk',
      anime: 'Hibike! Euphonium',
      area: 'Uji',
      copyCount: 2,
      updatedAt: DateTime.utc(2026, 12, 10),
    );
    repo.store['B8CR3K'] = sampleTemplate(
      code: 'B8CR3K',
      authorId: 'bob',
      authorName: 'Bob',
      title: 'Enoshima Afternoon',
      anime: 'Bocchi the Rock!',
      area: 'Kamakura',
      copyCount: 18,
      updatedAt: DateTime.utc(2026, 12, 20),
    );
    repo.store['H9DN4M'] = sampleTemplate(
      code: 'H9DN4M',
      authorId: 'alice',
      title: 'Hidden Draft',
      anime: 'Hyouka',
      area: 'Takayama',
      hidden: true,
    );

    await pumpApp(tester, location: '/t?tab=community', user: alice);
    expect(find.text('Uji Euphonium Walk'), findsOneWidget);
    expect(find.text('Enoshima Afternoon'), findsOneWidget);
    expect(find.text('Hidden Draft'), findsNothing);

    // Search filters by anime
    await tester.enterText(find.byKey(const Key('communitySearchInput')), 'bocchi');
    await tester.pumpAndSettle();
    expect(find.text('Enoshima Afternoon'), findsOneWidget);
    expect(find.text('Uji Euphonium Walk'), findsNothing);

    // Clear search & sort by most copied
    await tester.enterText(find.byKey(const Key('communitySearchInput')), '');
    await tester.tap(find.byKey(const Key('templateSortMostCopied')));
    await tester.pumpAndSettle();
    expect(find.text('Enoshima Afternoon'), findsOneWidget);

    // Filter Mine shows hidden draft too
    await tester.ensureVisible(find.byKey(const Key('templateFilterMine')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('templateFilterMine')));
    await tester.pumpAndSettle();
    expect(find.text('Uji Euphonium Walk'), findsOneWidget);
    expect(find.text('Hidden Draft'), findsOneWidget);
    expect(find.text('Hidden'), findsOneWidget);
    expect(find.text('Enoshima Afternoon'), findsNothing);

    // Open by code dialog normalizes /t/ link
    await tester.tap(find.byKey(const Key('openTemplateByCode')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('templateCodeInput')), 'https://trip-planner-2775c.web.app/t/b8cr3k');
    await tester.tap(find.byKey(const Key('templateCodeOpenConfirm')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('templateDetail')), findsOneWidget);
    expect(find.text('Enoshima Afternoon'), findsWidgets);

    await close(tester);
  });

  testWidgets('detail screen copies route into private trip and increments copyCount when signed in', (tester) async {
    final bob = _FakeUser(uid: 'bob', displayName: 'Bob');
    repo.store['K7MN2P'] = sampleTemplate(copyCount: 4);

    await pumpApp(tester, location: '/t/K7MN2P', user: bob);
    expect(find.byKey(const Key('templateMap')), findsOneWidget);
    expect(find.textContaining('By Alice · K7MN2P'), findsOneWidget);
    expect(find.textContaining('4 copies'), findsOneWidget);
    expect(find.byKey(const Key('templateReportAction')), findsOneWidget);
    expect(find.byKey(const Key('templateUnpublishAction')), findsNothing);

    await tester.tap(find.byKey(const Key('templateCopy')));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();

    final trips = await tester.runAsync(() => db.select(db.trips).get());
    expect(trips!.single.title, 'Uji Euphonium Walk');
    expect(repo.store['K7MN2P']!.copyCount, 5);
    expect(find.text('trip ${trips.single.id}'), findsOneWidget);

    await close(tester);
  });

  testWidgets('signed-out copy still creates private trip without crashing', (tester) async {
    repo.store['K7MN2P'] = sampleTemplate(copyCount: 4);

    await pumpApp(tester, location: '/t/K7MN2P', user: null);
    await tester.tap(find.byKey(const Key('templateCopy')));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();

    final trips = await tester.runAsync(() => db.select(db.trips).get());
    expect(trips!.single.title, 'Uji Euphonium Walk');
    expect(repo.store['K7MN2P']!.copyCount, 4, reason: 'signed-out copy does not write copyCount');

    await close(tester);
  });

  testWidgets('non-author can report template; author can unpublish with confirmation', (tester) async {
    final bob = _FakeUser(uid: 'bob', displayName: 'Bob');
    repo.store['K7MN2P'] = sampleTemplate(authorId: 'alice');

    await pumpApp(tester, location: '/t/K7MN2P', user: bob);
    await tester.tap(find.byKey(const Key('templateReportAction')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('templateReportNoteInput')), 'Duplicate route');
    await tester.tap(find.byKey(const Key('templateReportSubmit')));
    await tester.pumpAndSettle();

    expect(repo.reports.length, 1);
    expect(repo.reports.single.code, 'K7MN2P');
    expect(repo.reports.single.reporterId, 'bob');
    expect(repo.reports.single.reason, TemplateReportReason.spam);
    expect(repo.reports.single.note, 'Duplicate route');
    await close(tester);

    // Author sees Unpublish (not Report) and confirms removal
    final alice = _FakeUser(uid: 'alice', displayName: 'Alice');
    await pumpApp(tester, location: '/t/K7MN2P', user: alice);
    expect(find.byKey(const Key('templateUnpublishAction')), findsOneWidget);
    expect(find.byKey(const Key('templateReportAction')), findsNothing);

    await tester.tap(find.byKey(const Key('templateUnpublishAction')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('templateUnpublishConfirm')));
    await tester.pumpAndSettle();
    expect(repo.store.containsKey('K7MN2P'), isFalse);

    await close(tester);
  });

  testWidgets('PublishTemplateSheet prompts sign-in when signed out', (tester) async {
    final tripRepo = DriftTripRepository(db, null, 'guest_local_user', DriftPlaceRepository(db));
    final trip = await tester.runAsync(() => tripRepo.createTrip(title: 'My Uji Trip', ownerId: 'guest_local_user'));

    await pumpApp(
      tester,
      location: '/host',
      user: null,
      homeOverride: Builder(
        builder: (context) => Scaffold(
          body: ElevatedButton(
            onPressed: () => showPublishTemplateSheet(context, trip!),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('templateSignInButton')), findsOneWidget);
    expect(find.textContaining('Sign in with Google'), findsWidgets);
    await close(tester);
  });

  testWidgets('PublishTemplateSheet publishes (stripping email/private image), republishes, and unpublishes',
      (tester) async {
    final alice = _FakeUser(uid: 'alice', displayName: 'Alice', email: 'alice@private.example');
    final tripRepo = DriftTripRepository(db, null, 'alice', DriftPlaceRepository(db));
    final trip = await tester.runAsync(() async {
      final t = await tripRepo.createTrip(title: 'Kyoto Weekend', ownerId: 'alice', dayCount: 1);
      final day = (await tripRepo.getDaysForTrip(t.id)).first;
      final stop = await tripRepo.createTripOnlySpot(
        tripId: t.id,
        name: 'Uji Bridge',
        lat: 34.8921,
        lng: 135.8075,
        addedBy: 'alice',
      );
      await tripRepo.scheduleStop(tripId: t.id, stopId: stop.id, dayId: day.id);
      await db.into(db.newReferenceImages).insert(NewReferenceImagesCompanion.insert(
            id: 'f-private',
            stopId: Value(stop.id),
            remoteUrl: const Value('https://drive.google.com/uc?id=secret'),
            lat: const Value(34.8920),
            lng: const Value(135.8079),
            note: const Value('Spot only'),
          ));
      return t;
    });

    await pumpApp(
      tester,
      location: '/host',
      user: alice,
      homeOverride: Builder(
        builder: (context) => Scaffold(
          body: ElevatedButton(
            onPressed: () => showPublishTemplateSheet(context, trip!),
            child: const Text('Open'),
          ),
        ),
      ),
    );

    // First publish
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.textContaining('alice@private.example'), findsNothing);
    await tester.enterText(find.byKey(const Key('templateAreaInput')), 'Uji, Kyoto');
    await tester.tap(find.byKey(const Key('templatePublishSubmit')));
    await tester.pumpAndSettle();

    expect(find.text('M7NP2Q'), findsOneWidget);
    final saved = repo.store['M7NP2Q']!;
    expect(saved.authorName, 'Alice');
    expect(saved.area, 'Uji, Kyoto');
    expect(saved.route.places.single.frames.single.image, isNull, reason: 'Drive image stripped');

    // Close and reopen sheet → shows existing code + Publish update & Unpublish
    Navigator.of(tester.element(find.byKey(const Key('templatePublishedCode')))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('M7NP2Q'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('templateTitleInput')), 'Kyoto Weekend v2');
    await tester.ensureVisible(find.byKey(const Key('templatePublishSubmit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('templatePublishSubmit')));
    await tester.pumpAndSettle();
    expect(repo.store['M7NP2Q']!.title, 'Kyoto Weekend v2');
    expect(repo.store.length, 1, reason: 'republish updates in place');

    // Switch back to manage view and unpublish
    await tester.tap(find.text('Manage published template'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('templateUnpublishButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('templateUnpublishButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Unpublish'));
    await tester.pumpAndSettle();
    expect(repo.store.isEmpty, isTrue);

    await close(tester);
  });

  testWidgets('zh_Hant and ja render community templates cleanly at 2x text scale', (tester) async {
    repo.store['K7MN2P'] = sampleTemplate(copyCount: 7);
    for (final locale in [
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      const Locale('ja'),
    ]) {
      await pumpApp(tester, location: '/t?tab=community', locale: locale, textScale: 2.0);
      expect(tester.takeException(), isNull, reason: 'no overflow in $locale');
      expect(find.text('Uji Euphonium Walk'), findsOneWidget);
      await close(tester);
    }
  });

  testWidgets('PublishTemplateSheet cover picker persists chosen frame and shows route preview', (tester) async {
    final alice = _FakeUser(uid: 'alice', displayName: 'Alice');
    final tripRepo = DriftTripRepository(db, null, 'alice', DriftPlaceRepository(db));
    final trip = await tester.runAsync(() async {
      final t = await tripRepo.createTrip(title: 'Cover Test Trip', ownerId: 'alice', dayCount: 1);
      final day = (await tripRepo.getDaysForTrip(t.id)).first;
      final stop = await tripRepo.createTripOnlySpot(
        tripId: t.id,
        name: 'Kisenbashi',
        lat: 34.8901,
        lng: 135.8065,
        addedBy: 'alice',
      );
      await tripRepo.scheduleStop(tripId: t.id, stopId: stop.id, dayId: day.id);
      await db.into(db.newReferenceImages).insert(NewReferenceImagesCompanion.insert(
            id: 'f1',
            stopId: Value(stop.id),
            remoteUrl: const Value('https://image.anitabi.cn/points/1/first.jpg'),
          ));
      await db.into(db.newReferenceImages).insert(NewReferenceImagesCompanion.insert(
            id: 'f2',
            stopId: Value(stop.id),
            remoteUrl: const Value('https://img-tc.anitabi.cn/points/1/second.jpg'),
          ));
      return t;
    });

    await pumpApp(
      tester,
      location: '/host',
      user: alice,
      homeOverride: Builder(
        builder: (context) => Scaffold(
          body: ElevatedButton(
            onPressed: () => showPublishTemplateSheet(context, trip!),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('templateCoverChoice:0')), findsOneWidget);
    expect(find.byKey(const ValueKey('templateCoverChoice:1')), findsOneWidget);
    expect(find.byKey(const Key('templateRoutePreview')), findsOneWidget);
    expect(find.textContaining('Kisenbashi'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('templateCoverChoice:1')));
    await tester.tap(find.byKey(const ValueKey('templateCoverChoice:1')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('templatePublishSubmit')));
    await tester.tap(find.byKey(const Key('templatePublishSubmit')));
    await tester.pumpAndSettle();

    expect(repo.store['M7NP2Q']!.coverUrl, 'https://img-tc.anitabi.cn/points/1/second.jpg');
    await close(tester);
  });

  testWidgets('WebRouteAppBanner adapts to Android web, desktop web, and native app', (tester) async {
    final opened = <Uri>[];
    Future<void> pumpBanner(WebJoinBrowser? browser) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            webJoinBrowserProvider.overrideWithValue(browser),
            webRouteOpenUrlProvider.overrideWithValue((uri) async => opened.add(uri)),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: WebRouteAppBanner(routeId: 'K7MN2P')),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    // Native app (browser == null): banner hidden.
    await pumpBanner(null);
    expect(find.byKey(const Key('webRouteAppBanner')), findsNothing);

    // Desktop web: Get the app only.
    await pumpBanner(const WebJoinBrowser(android: false, inApp: false));
    expect(find.byKey(const Key('webRouteAppBanner')), findsOneWidget);
    expect(find.byKey(const Key('webRouteOpenInApp')), findsNothing);
    expect(find.byKey(const Key('webRouteGetApp')), findsOneWidget);
    await tester.tap(find.byKey(const Key('webRouteGetApp')));
    expect(opened.last.toString(), apkReleasesUrl);

    // Android web: Open in app + Get the app.
    await pumpBanner(const WebJoinBrowser(android: true, inApp: false));
    expect(find.byKey(const Key('webRouteOpenInApp')), findsOneWidget);
    expect(find.byKey(const Key('webRouteGetApp')), findsOneWidget);
    await tester.tap(find.byKey(const Key('webRouteOpenInApp')));
    expect(opened.last.toString(), openRouteInAppUrl('K7MN2P'));
  });
}
