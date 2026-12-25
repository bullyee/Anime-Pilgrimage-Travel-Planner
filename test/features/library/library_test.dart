import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:trip_planner/core/database/database.dart';
import 'package:trip_planner/core/l10n/l10n.dart';
import 'package:trip_planner/core/providers/database_provider.dart';
import 'package:trip_planner/core/utils/app_result.dart';
import 'package:trip_planner/features/auth/providers/auth_provider.dart';
import 'package:trip_planner/features/library/controllers/library_controller.dart';
import 'package:trip_planner/features/library/models/library_entry.dart';
import 'package:trip_planner/features/library/providers/library_providers.dart';
import 'package:trip_planner/features/library/providers/place_providers.dart';
import 'package:trip_planner/features/library/repositories/place_repository.dart';
import 'package:trip_planner/features/library/screens/library_screen.dart';
import 'package:trip_planner/features/library/screens/place_screen.dart';
import 'package:trip_planner/features/trip/repositories/trip_repository.dart';

Future<void> _savePlace(
  AppDatabase db,
  String key,
  String name, {
  String? chineseName,
  String visibility = 'saved',
  String? address,
}) =>
    db.into(db.places).insert(PlacesCompanion.insert(
          placeKey: key,
          name: name,
          chineseName: Value(chineseName),
          lat: 34.89,
          lng: 135.80,
          address: Value(address),
          visibility: Value(visibility),
        ));

Place _place(
  String key,
  String name, {
  String? chineseName,
  String visibility = 'saved',
  String? address,
}) =>
    Place(
      placeKey: key,
      name: name,
      chineseName: chineseName,
      lat: 0,
      lng: 0,
      address: address,
      visibility: visibility,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

Label _label(String id, String kind, String name) => Label(id: id, kind: kind, name: name, createdAt: DateTime(2026));

void main() {
  group('library entries and filters', () {
    final euph = _label('a1', 'anime', 'Hibike! Euphonium');
    final yuru = _label('a2', 'anime', 'Yuru Camp');
    final night = _label('t1', 'tag', 'night shot');
    final uji = _label('r1', 'region', 'Uji');
    final labels = [euph, yuru, night, uji];

    final entries = buildLibraryEntries(
      places: [
        _place('p1', 'Uji Bridge', address: 'Uji, Kyoto'),
        _place('p2', 'asagiri bridge'),
        _place('p3', 'Lake Motosu'),
        _place('p4', 'Trip-only spot', visibility: 'trip_only'),
      ],
      labels: labels,
      links: [
        const PlaceLabel(placeKey: 'p1', labelId: 'r1'),
        const PlaceLabel(placeKey: 'p1', labelId: 'a1'),
        const PlaceLabel(placeKey: 'p2', labelId: 'a1'),
        const PlaceLabel(placeKey: 'p2', labelId: 't1'),
        const PlaceLabel(placeKey: 'p3', labelId: 'a2'),
      ],
      stops: [('p1', 'trip_a'), ('p1', 'trip_b'), ('p1', 'trip_a')],
    );

    List<String> names(LibraryFilter f) => [for (final e in filterLibrary(entries, f, labels)) e.place.name];

    test('entries are sorted by name and know their labels and trips', () {
      expect(entries.map((e) => e.place.name), ['asagiri bridge', 'Lake Motosu', 'Trip-only spot', 'Uji Bridge']);
      final bridge = entries.last;
      expect(bridge.labels.map((l) => l.name), ['Hibike! Euphonium', 'Uji'], reason: 'anime before regions');
      expect(bridge.tripIds, {'trip_a', 'trip_b'});
    });

    test('trip-only places are hidden unless asked for', () {
      expect(names(const LibraryFilter()), isNot(contains('Trip-only spot')));
      expect(names(const LibraryFilter(includeTripOnly: true)), contains('Trip-only spot'));
    });

    test('search matches names, addresses and labels', () {
      expect(names(const LibraryFilter(query: 'BRIDGE')), ['asagiri bridge', 'Uji Bridge']);
      expect(names(const LibraryFilter(query: 'kyoto')), ['Uji Bridge']);
      expect(names(const LibraryFilter(query: 'yuru')), ['Lake Motosu']);
    });

    test('search matches chineseName and folds Traditional, Simplified, and Japanese Kanji', () {
      final bilingual = buildLibraryEntries(
        places: [
          _place('p_kamakura', '鎌倉高校前駅', chineseName: '镰仓高校前车站'),
          _place('p_uji', '宇治駅', chineseName: '宇治车站'),
        ],
        labels: const [],
        links: const [],
        stops: const [],
      );
      List<String> keys(String q) => [
            for (final e in filterLibrary(bilingual, LibraryFilter(query: q), const []))
              e.place.placeKey,
          ];

      expect(keys('鎌倉高校前'), ['p_kamakura']);
      expect(keys('镰仓高校前'), ['p_kamakura']);
      expect(keys('高校前駅'), ['p_kamakura']);
      expect(keys('宇治車站'), ['p_uji']);
      expect(keys('宇治站'), ['p_uji']);
    });

    test('picked labels: any within a kind, all kinds together', () {
      expect(names(const LibraryFilter(labelIds: {'a1', 'a2'})), ['asagiri bridge', 'Lake Motosu', 'Uji Bridge']);
      expect(names(const LibraryFilter(labelIds: {'a1', 'r1'})), ['Uji Bridge']);
      expect(names(const LibraryFilter(labelIds: {'a1', 't1'})), ['asagiri bridge']);
    });
  });

  group('LibraryController', () {
    late AppDatabase db;
    late ProviderContainer container;
    late PlaceRepository places;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      container = ProviderContainer(overrides: [
        databaseProvider.overrideWithValue(db),
        currentUserIdProvider.overrideWithValue('u1'),
      ]);
      places = container.read(placeRepositoryProvider);
    });
    tearDown(() async {
      container.dispose();
      await db.close();
    });

    LibraryController controller() => container.read(libraryControllerProvider.notifier);

    test('a new place needs a name and is saved to the library', () async {
      expect(await controller().createPlace(name: '  ', lat: 1, lng: 2), isA<Failure<Place>>());
      final created = await controller().createPlace(name: ' Uji Bridge ', lat: 34.89, lng: 135.80, address: ' ');
      final place = (created as Success<Place>).value;
      expect(place.name, 'Uji Bridge');
      expect(place.address, isNull);
      expect(place.visibility, 'saved');
    });

    test('labels are reused by name, and renaming onto another label merges them', () async {
      await _savePlace(db, 'p1', 'Uji Bridge');
      await _savePlace(db, 'p2', 'Byodoin');
      final first = (await controller().addLabel('p1', kind: 'tag', name: 'night shot') as Success<Label>).value;
      final again = (await controller().addLabel('p2', kind: 'tag', name: 'night shot') as Success<Label>).value;
      expect(again.id, first.id);

      final other = (await controller().addLabel('p2', kind: 'tag', name: 'sunset') as Success<Label>).value;
      final renamed = (await controller().renameLabel(other.id, 'night shot') as Success<Label>).value;
      expect(renamed.id, first.id, reason: 'the existing label survives');
      expect((await places.getLabels(kind: 'tag')).map((l) => l.name), ['night shot']);
      expect((await places.getLabelsForPlace('p2')).map((l) => l.name), ['night shot']);
    });

    test('merging moves the places over; labels of different kinds do not merge', () async {
      await _savePlace(db, 'p1', 'Uji Bridge');
      final a = (await controller().addLabel('p1', kind: 'anime', name: 'Euphonium') as Success<Label>).value;
      final b = (await controller().createLabel(kind: 'anime', name: 'Hibike! Euphonium') as Success<Label>).value;
      final region = (await controller().createLabel(kind: 'region', name: 'Uji') as Success<Label>).value;
      expect(await controller().mergeLabels(source: a, target: region), isA<Failure<void>>());

      await controller().mergeLabels(source: a, target: b);
      expect((await places.getLabelsForPlace('p1')).map((l) => l.id), [b.id]);
      expect(await places.getLabel(a.id), isNull);
    });

    test('a label nothing uses any more goes away; one a frame still uses stays', () async {
      await _savePlace(db, 'p1', 'Uji Bridge');
      await _savePlace(db, 'p2', 'Byodoin');
      final solo = (await controller().addLabel('p1', kind: 'tag', name: 'Dusk') as Success<Label>).value;
      final framed = (await controller().addLabel('p1', kind: 'anime', name: 'Euphonium') as Success<Label>).value;
      await places.addReferenceImage(placeKey: 'p2', localPath: '/nowhere/frame.png', animeLabelId: framed.id);
      final spare = (await controller().createLabel(kind: 'region', name: 'Uji') as Success<Label>).value;

      await controller().removeLabel('p1', solo.id);
      expect(await places.getLabel(solo.id), isNull, reason: 'no place, stop or frame used it any more');
      await controller().removeLabel('p1', framed.id);
      expect(await places.getLabel(framed.id), isNotNull, reason: 'a frame still names it');
      expect(await places.getLabel(spare.id), isNotNull, reason: 'made for later, and no change touched it');

      expect((await controller().deleteUnusedLabels() as Success<int>).value, 1);
      expect(await places.getLabel(spare.id), isNull);
      expect(await places.getLabel(framed.id), isNotNull);
    });

    test('labels go on and off several places at once', () async {
      for (final key in ['p1', 'p2', 'p3']) {
        await _savePlace(db, key, 'Place $key');
      }
      final label = (await controller().addLabelToPlaces(['p1', 'p2'], kind: 'region', name: 'Uji') as Success<Label>).value;
      expect((await places.getPlacesByLabel(label.id)).map((p) => p.placeKey).toSet(), {'p1', 'p2'});
      // Adding again is harmless, and removing touches only the given places.
      await controller().addLabelToPlaces(['p2', 'p3'], kind: 'region', name: 'Uji');
      await controller().removeLabelFromPlaces(['p1', 'p2'], label.id);
      expect((await places.getPlacesByLabel(label.id)).map((p) => p.placeKey), ['p3']);
    });

    test('several places leave the library at once: hidden when in a trip, deleted otherwise', () async {
      final trips = DriftTripRepository(db);
      final trip = await trips.createTrip(title: 'Uji', ownerId: 'u1', dayCount: 1);
      for (final key in ['p1', 'p2', 'p3']) {
        await _savePlace(db, key, 'Place $key');
      }
      await trips.addPlaceToTrip(tripId: trip.id, placeKey: 'p1', addedBy: 'u1');
      final sub = container.listen(libraryEntriesProvider, (_, _) {});
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final entries = container.read(libraryEntriesProvider).requireValue;

      final result = await controller().removeManyFromLibrary(entries);
      expect((result as Success<(int, int)>).value, (1, 2));
      expect((await places.getPlace('p1'))!.visibility, 'trip_only');
      expect(await places.getPlace('p2'), isNull);
      expect(await places.getPlace('p3'), isNull);
      sub.close();
    });

    test('merging moves labels, frames, photos, visits and notes to the kept place, and leaves trips alone', () async {
      final trips = DriftTripRepository(db);
      final trip = await trips.createTrip(title: 'Uji', ownerId: 'u1', dayCount: 1);
      await _savePlace(db, 'keep', 'Uji Bridge');
      await _savePlace(db, 'dupe', '宇治橋');
      await places.updatePlace(const PlacesCompanion(placeKey: Value('keep'), privateNote: Value('Tripod.')));
      await places.updatePlace(const PlacesCompanion(placeKey: Value('dupe'), privateNote: Value('East bank at dusk.')));
      final a = (await controller().addLabel('keep', kind: 'tag', name: 'Bridge') as Success<Label>).value;
      final b = (await controller().addLabel('dupe', kind: 'anime', name: 'Euphonium') as Success<Label>).value;
      await places.addPhoto(placeKey: 'dupe', localPath: '/nowhere/photo.jpg');
      await places.addReferenceImage(placeKey: 'dupe', localPath: '/nowhere/frame.png');
      await places.addVisit(placeKey: 'keep', date: '2026-11-01');
      await places.addVisit(placeKey: 'dupe', date: '2026-11-01'); // the same visit
      await places.addVisit(placeKey: 'dupe', date: '2025-04-29');
      // Added by a trip mate; the merge is this user's edit.
      await trips.addPlaceToTrip(tripId: trip.id, placeKey: 'dupe', addedBy: 'u2');

      expect(await controller().mergePlaces(keep: 'keep', others: ['keep', 'dupe']), isA<Success<void>>());

      expect((await places.getPlace('dupe'))!.visibility, 'trip_only', reason: 'a trip has it: hidden, not deleted');
      final kept = (await places.getPlace('keep'))!;
      expect(kept.name, 'Uji Bridge', reason: 'the kept facts stay');
      expect(kept.privateNote, 'Tripod.\n\nEast bank at dusk.');
      expect((await places.getLabelsForPlace('keep')).map((l) => l.id).toSet(), {a.id, b.id});
      expect((await places.getPhotosForPlace('keep')), hasLength(1));
      expect((await places.getReferenceImagesForPlace('keep')), hasLength(1));
      expect((await places.getVisitsForPlace('keep')).map((v) => v.date).toSet(), {'2026-11-01', '2025-04-29'});
      final stop = (await trips.getStopsForTrip(trip.id)).single;
      expect((stop.placeKey, stop.name), ('dupe', '宇治橋'), reason: "the trip's stop is its own");
      expect(stop.updatedBy, isNot('u1'), reason: 'not an edit of the shared trip');
      expect(await controller().mergePlaces(keep: 'keep', others: ['keep']), isA<Failure<void>>());

      await _savePlace(db, 'loose', 'Uji Bridge (again)');
      expect(await controller().mergePlaces(keep: 'keep', others: ['loose']), isA<Success<void>>());
      expect(await places.getPlace('loose'), isNull, reason: 'in no trip: deleted');
    });

    test('removing a place in a trip only hides it; otherwise it is deleted', () async {
      final trips = DriftTripRepository(db);
      final trip = await trips.createTrip(title: 'Uji', ownerId: 'u1', dayCount: 1);
      await _savePlace(db, 'p1', 'Uji Bridge');
      await _savePlace(db, 'p2', 'Byodoin');
      await trips.addPlaceToTrip(tripId: trip.id, placeKey: 'p1', addedBy: 'u1');

      final sub = container.listen(libraryEntriesProvider, (_, _) {});
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final entries = container.read(libraryEntriesProvider).requireValue;
      LibraryEntry entry(String key) => entries.firstWhere((e) => e.place.placeKey == key);
      expect(entry('p1').tripIds, {trip.id});

      expect((await controller().removeFromLibrary(entry('p1')) as Success<RemovedPlace>).value, RemovedPlace.hidden);
      expect((await places.getPlace('p1'))!.visibility, 'trip_only');
      expect((await trips.getStopsForTrip(trip.id)).single.placeKey, 'p1', reason: 'the trip keeps its stop');

      expect((await controller().removeFromLibrary(entry('p2')) as Success<RemovedPlace>).value, RemovedPlace.deleted);
      expect(await places.getPlace('p2'), isNull);
      sub.close();
    });
  });

  group('LibraryScreen', () {
    late AppDatabase db;

    setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
    tearDown(() => db.close());

    Future<void> pump(WidgetTester tester, {Locale? locale}) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final router = GoRouter(initialLocation: '/library', routes: [
        GoRoute(path: '/library', builder: (_, _) => const LibraryScreen()),
        GoRoute(path: '/library/new', builder: (_, _) => const Scaffold(body: Text('new place'))),
        GoRoute(path: '/library/labels', builder: (_, _) => const Scaffold(body: Text('labels'))),
        GoRoute(path: '/library/places/:placeKey', builder: (_, s) => PlaceScreen(placeKey: s.pathParameters['placeKey']!)),
      ]);
      await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db), currentUserIdProvider.overrideWithValue('u1')],
        child: MaterialApp.router(
          locale: locale,
          localizationsDelegates: locale == null ? null : AppLocalizations.localizationsDelegates,
          supportedLocales: locale == null ? const [Locale('en')] : AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ));
      await tester.pumpAndSettle();
    }

    Future<void> disposeApp(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('an empty library offers to add a place', (tester) async {
      await pump(tester);
      expect(find.text('Your library is empty'), findsOneWidget);
      await tester.tap(find.text('Add a place'));
      await tester.pumpAndSettle();
      expect(find.text('new place'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('search and a label filter narrow the list', (tester) async {
      final places = DriftPlaceRepository(db);
      await _savePlace(db, 'p1', 'Uji Bridge');
      await _savePlace(db, 'p2', 'Lake Motosu');
      final euph = await places.getOrCreateLabel(kind: 'anime', name: 'Hibike! Euphonium');
      await places.attachLabelToPlace('p1', euph.id);
      await pump(tester);
      expect(find.text('Uji Bridge'), findsOneWidget);
      expect(find.text('Lake Motosu'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'motosu');
      await tester.pumpAndSettle();
      expect(find.text('Uji Bridge'), findsNothing);
      expect(find.text('Lake Motosu'), findsOneWidget);
      await tester.tap(find.byTooltip('Clear the search'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilterChip, 'Anime'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(CheckboxListTile, 'Hibike! Euphonium'));
      await tester.tap(find.text('Show places'));
      await tester.pumpAndSettle();
      expect(find.text('Anime · 1'), findsOneWidget);
      expect(find.text('Uji Bridge'), findsOneWidget);
      expect(find.text('Lake Motosu'), findsNothing);
      await disposeApp(tester);
    });

    testWidgets('holding a place starts picking; picked places get a label and leave together', (tester) async {
      await _savePlace(db, 'p1', 'Uji Bridge');
      await _savePlace(db, 'p2', 'Byodoin');
      await _savePlace(db, 'p3', 'Lake Motosu');
      await pump(tester);

      await tester.longPress(find.text('Uji Bridge'));
      await tester.pumpAndSettle();
      expect(find.text('1 selected'), findsOneWidget);
      expect(find.text('Add place'), findsNothing);
      await tester.tap(find.text('Byodoin'));
      await tester.pumpAndSettle();
      expect(find.text('2 selected'), findsOneWidget);

      await tester.tap(find.byTooltip('Edit labels'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add a label to all'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Regions'));
      await tester.enterText(find.byKey(const Key('labelNameField')), 'Uji');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create “Uji”'));
      await tester.pumpAndSettle();
      expect(find.text('On 2 of 2'), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      final places = DriftPlaceRepository(db);
      final uji = (await places.getLabels(kind: 'region')).single;
      expect((await places.getPlacesByLabel(uji.id)).map((p) => p.placeKey).toSet(), {'p1', 'p2'});

      await tester.tap(find.byTooltip('Remove from library'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(await places.getPlace('p1'), isNull);
      expect(await places.getPlace('p2'), isNull);
      expect(find.text('Lake Motosu'), findsOneWidget);
      expect(find.text('Add place'), findsOneWidget, reason: 'picking ends after the places are removed');
      await disposeApp(tester);
    });

    testWidgets('a place opens on its page: a filler for the missing frames, then visits and a note', (tester) async {
      await _savePlace(db, 'anitabi:42', 'Uji Bridge');
      await pump(tester);
      await tester.tap(find.text('Uji Bridge'));
      await tester.pumpAndSettle();
      expect(find.text('No anime frames yet'), findsOneWidget);
      expect(find.text('Not visited yet'), findsOneWidget);

      await tester.tap(find.text("I'm here"));
      await tester.pumpAndSettle();
      expect(find.textContaining('Visited once · last'), findsOneWidget);
      await tester.tap(find.text("I'm here"));
      await tester.pumpAndSettle();
      expect(find.text('Today is on record already.'), findsOneWidget);

      // Notes, like the facts, are written in the page's edit mode.
      expect(find.byKey(const Key('placeNoteField')), findsNothing);
      await tester.tap(find.byTooltip('Edit'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('placeNoteField')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('placeNoteField')), 'Bring the tripod.');
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Bring the tripod.'), findsOneWidget);
      expect(find.byKey(const Key('placeNoteField')), findsNothing);
      final places = DriftPlaceRepository(db);
      expect((await places.getPlace('anitabi:42'))!.privateNote, 'Bring the tripod.');
      expect((await places.getVisitsForPlace('anitabi:42')), hasLength(1));
      await disposeApp(tester);
    });

    testWidgets('a label is added to a place on its page', (tester) async {
      await _savePlace(db, 'p1', 'Uji Bridge');
      await pump(tester);
      await tester.tap(find.text('Uji Bridge'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ActionChip, 'Label'), findsNothing, reason: 'labels are changed in edit mode');
      await tester.tap(find.byTooltip('Edit'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ActionChip, 'Label'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Regions'));
      await tester.enterText(find.byKey(const Key('labelNameField')), 'Uji');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create “Uji”'));
      await tester.pumpAndSettle();

      final labels = await DriftPlaceRepository(db).getLabelsForPlace('p1');
      expect(labels.single.kind, 'region');
      expect(labels.single.name, 'Uji');
      await disposeApp(tester);
    });

    testWidgets('shows Traditional Chinese spot names in zh_Hant, searches both names, and keeps rename-safe edits', (tester) async {
      const zhHant = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant');
      await _savePlace(
        db,
        'p_kamakura',
        '鎌倉高校前駅',
        chineseName: '镰仓高校前车站',
        address: 'Kamakura',
      );
      await pump(tester, locale: zhHant);

      expect(find.text('鎌倉高校前車站'), findsOneWidget);
      expect(find.textContaining('鎌倉高校前駅'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '镰仓');
      await tester.pumpAndSettle();
      expect(find.text('鎌倉高校前車站'), findsOneWidget);

      await tester.tap(find.text('鎌倉高校前車站'));
      await tester.pumpAndSettle();
      // PlaceScreen displays Traditional Chinese headline + original Japanese subtitle.
      expect(find.text('鎌倉高校前車站'), findsAtLeastNWidgets(1));
      expect(find.text('鎌倉高校前駅'), findsOneWidget);

      // Editing only address must preserve original place.name and chineseName.
      await tester.tap(find.byTooltip('編輯'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('placeField_address')), 'Kanagawa, Japan');
      await tester.tap(find.text('完成'));
      await tester.pumpAndSettle();

      final places = DriftPlaceRepository(db);
      final afterAddr = (await places.getPlace('p_kamakura'))!;
      expect(afterAddr.address, 'Kanagawa, Japan');
      expect(afterAddr.name, '鎌倉高校前駅');
      expect(afterAddr.chineseName, '镰仓高校前车站');

      // Explicitly renaming clears chineseName so the user's custom name is shown.
      await tester.tap(find.byTooltip('編輯'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('placeField_name')), '灌籃高手平交道');
      await tester.tap(find.text('完成'));
      await tester.pumpAndSettle();

      final afterRename = (await places.getPlace('p_kamakura'))!;
      expect(afterRename.name, '灌籃高手平交道');
      expect(afterRename.chineseName, isNull);
      expect(find.text('灌籃高手平交道'), findsAtLeastNWidgets(1));
      expect(find.text('鎌倉高校前駅'), findsNothing);
      await disposeApp(tester);
    });

    testWidgets('empty and populated library render in zh_Hant and ja', (tester) async {
      const zhHant = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant');
      const ja = Locale('ja');

      await pump(tester, locale: zhHant);
      expect(find.text('你的景點庫還是空的'), findsOneWidget);
      expect(find.widgetWithText(FloatingActionButton, '新增地點'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, '新增地點'), findsOneWidget);
      expect(find.text('從備份檔還原'), findsOneWidget);
      await disposeApp(tester);

      await pump(tester, locale: ja);
      expect(find.text('ライブラリはまだ空です'), findsOneWidget);
      expect(find.widgetWithText(FloatingActionButton, '場所を追加'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, '場所を追加'), findsOneWidget);
      expect(find.text('バックアップから復元'), findsOneWidget);
      await disposeApp(tester);

      final places = DriftPlaceRepository(db);
      await _savePlace(db, 'p1', 'Uji Bridge');
      await _savePlace(db, 'p2', 'Lake Motosu');
      final euph = await places.getOrCreateLabel(kind: 'anime', name: 'Hibike! Euphonium');
      await places.attachLabelToPlace('p1', euph.id);

      await pump(tester, locale: zhHant);
      await tester.enterText(find.byType(TextField), 'motosu');
      await tester.pumpAndSettle();
      expect(find.text('Lake Motosu'), findsOneWidget);
      await tester.tap(find.byTooltip('清除搜尋'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, '作品'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(CheckboxListTile, 'Hibike! Euphonium'));
      await tester.tap(find.text('顯示地點'));
      await tester.pumpAndSettle();
      expect(find.text('作品 · 1'), findsOneWidget);
      expect(find.text('新增地點'), findsOneWidget);
      await disposeApp(tester);

      await pump(tester, locale: ja);
      await tester.enterText(find.byType(TextField), 'motosu');
      await tester.pumpAndSettle();
      expect(find.text('Lake Motosu'), findsOneWidget);
      await tester.tap(find.byTooltip('検索をクリア'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'アニメ'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(CheckboxListTile, 'Hibike! Euphonium'));
      await tester.tap(find.text('場所を表示'));
      await tester.pumpAndSettle();
      expect(find.text('アニメ · 1'), findsOneWidget);
      expect(find.text('場所を追加'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('place page empty hero, visits, and edit mode render in zh_Hant and ja', (tester) async {
      await _savePlace(db, 'anitabi:42', 'Uji Bridge');
      const zhHant = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant');
      const ja = Locale('ja');

      await pump(tester, locale: zhHant);
      await tester.tap(find.text('Uji Bridge'));
      await tester.pumpAndSettle();
      expect(find.text('還沒有動漫參考圖'), findsOneWidget);
      expect(find.text('尚未造訪'), findsOneWidget);
      await tester.tap(find.text('我來過這裡'));
      await tester.pumpAndSettle();
      expect(find.textContaining('造訪過 1 次'), findsOneWidget);
      await tester.tap(find.byTooltip('編輯'));
      await tester.pumpAndSettle();
      expect(find.text('完成'), findsOneWidget);
      await disposeApp(tester);

      await pump(tester, locale: ja);
      await tester.tap(find.text('Uji Bridge'));
      await tester.pumpAndSettle();
      expect(find.text('比較画像はまだありません'), findsOneWidget);
      expect(find.textContaining('1 回訪問'), findsOneWidget);
      await tester.tap(find.byTooltip('編集'));
      await tester.pumpAndSettle();
      expect(find.text('完了'), findsOneWidget);
      await disposeApp(tester);
    });
  });
}
