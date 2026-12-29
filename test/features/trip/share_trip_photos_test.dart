import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trip_planner/core/database/database.dart';
import 'package:trip_planner/core/l10n/l10n.dart';
import 'package:trip_planner/core/providers/database_provider.dart';
import 'package:trip_planner/core/providers/thumbnail_cache_provider.dart';
import 'package:trip_planner/core/services/thumbnail_cache_service.dart';
import 'package:trip_planner/features/auth/providers/auth_provider.dart';
import 'package:trip_planner/features/library/repositories/place_repository.dart';
import 'package:trip_planner/features/photos/screens/photo_screen.dart';
import 'package:trip_planner/features/sharing/models/trip_member.dart';
import 'package:trip_planner/features/sharing/providers/group_sharing_providers.dart';
import 'package:trip_planner/features/sync/providers/sync_v2_providers.dart';
import 'package:trip_planner/features/sync/providers/trip_photo_upload_quality_provider.dart';
import 'package:trip_planner/features/sync/services/drive_cleanup_journal.dart';
import 'package:trip_planner/features/sync/services/google_drive_frame_service.dart';
import 'package:trip_planner/features/sync/services/trip_photo_upload_quality_store.dart';
import 'package:trip_planner/features/trip/models/shared_photo_places.dart';
import 'package:trip_planner/features/trip/models/trip_photo.dart';
import 'package:trip_planner/features/trip/providers/trip_photo_providers.dart';
import 'package:trip_planner/features/trip/repositories/trip_repository.dart';
import 'package:trip_planner/features/trip/screens/trip_activity_screen.dart';
import 'package:trip_planner/features/trip/screens/trip_place_screen.dart';
import 'package:trip_planner/features/trip/screens/trip_screen.dart';
import 'package:trip_planner/features/trip/services/trip_photo_service.dart';
import 'package:trip_planner/shared/map/app_map.dart';
import 'package:trip_planner/shared/theme/app_theme.dart';

import '../sync/sync_engine_v2_test.dart' show FakeFirestoreSyncV2Service;

class _User extends Fake implements User {
  @override
  String? get displayName => 'Mika';
  @override
  String? get photoURL => null;
  @override
  String? get email => 'mika@example.com';
}

/// Google Drive, as far as sharing a photo goes.
class _Drive extends Fake implements GoogleDriveFrameService {
  final uploads = <({String tripId, String photoId, String? stopId})>[];
  final deleted = <String>[];
  Object? uploadError;
  Object? deleteError;
  Completer<void>? hold;

  @override
  Future<GoogleDriveUploadedFile> uploadTripPhotoBytes({
    required Uint8List rawBytes,
    required String photoId,
    required String tripId,
    String? tripTitle,
    String? stopId,
    TripPhotoUploadQuality? quality,
    bool interactive = true,
    Object? cancel,
  }) async {
    await hold?.future;
    if (uploadError case final e?) throw e;
    uploads.add((tripId: tripId, photoId: photoId, stopId: stopId));
    final id = 'drive_$photoId';
    return GoogleDriveUploadedFile(fileId: id, downloadUrl: TripPhoto.downloadUrlForFileId(id));
  }

  @override
  Future<DriveDeleteOutcome> deleteDriveFile(String fileId, {bool interactive = false, Object? cancel}) async {
    if (deleteError case final e?) throw e;
    deleted.add(fileId);
    return DriveDeleteOutcome.deleted;
  }
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  late AppDatabase db;
  late DriftTripRepository trips;
  late DriftPlaceRepository places;
  late FakeFirestoreSyncV2Service cloud;
  late _Drive drive;
  late InMemoryDriveCleanupJournal journal;
  late List<String> visited;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    places = DriftPlaceRepository(db);
    trips = DriftTripRepository(db, null, 'me', places);
    cloud = FakeFirestoreSyncV2Service();
    drive = _Drive();
    journal = InMemoryDriveCleanupJournal();
    visited = [];
  });
  tearDown(() => db.close());

  TripMember member(String tripId, String id, TripMemberRole role, String name) =>
      TripMember(userId: id, tripId: tripId, role: role, displayName: name, joinedAt: DateTime(2026, 11));

  TripPhoto shared(
    String id,
    String tripId, {
    String by = 'ken',
    String? byName = 'Ken',
    String? stopId,
    String? placeKey,
    DateTime? at,
    String? caption,
  }) =>
      TripPhoto.create(
        id: id,
        tripId: tripId,
        placeKey: placeKey,
        stopId: stopId,
        driveFileId: 'file_$id',
        uploadedBy: by,
        uploadedByName: byName,
        caption: caption,
        takenAt: at ?? DateTime(2026, 11, 20, 14),
      );

  /// A trip with 宇治橋 in it.
  Future<({Trip trip, Stop stop})> seedTrip({String title = 'Kansai', bool group = true, String owner = 'me'}) async {
    final trip = await trips.createTrip(title: title, ownerId: owner, dayCount: 1);
    if (group) {
      await (db.update(db.trips)..where((t) => t.id.equals(trip.id))).write(const TripsCompanion(sharing: Value('group')));
    }
    if (await places.getPlace('uji') == null) {
      await db.into(db.places).insert(PlacesCompanion.insert(placeKey: 'uji', name: '宇治橋', lat: 34.892, lng: 135.808));
    }
    final stop = await trips.addPlaceToTrip(tripId: trip.id, placeKey: 'uji', addedBy: owner);
    return (trip: (await trips.getTrip(trip.id))!, stop: stop);
  }

  Future<void> seedPhoto(String id, {String? tripId, String? frameId}) => db.into(db.photos).insert(PhotosCompanion.insert(
        id: id,
        placeKey: 'uji',
        localPath: '/photos/$id.jpg',
        tripId: Value(tripId),
        referenceImageId: Value(frameId),
        takenAt: Value(DateTime(2026, 11, 20, 14)),
      ));

  Future<void> open(
    WidgetTester tester,
    String location, {
    Map<String, List<TripMember>> members = const {},
    Size size = const Size(360, 800),
    double textScale = 1,
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(path: '/photo/:id', builder: (_, s) => PhotoScreen(photoId: s.pathParameters['id']!)),
        GoRoute(
          path: '/photos',
          builder: (_, _) {
            visited.add('/photos');
            return const Scaffold(body: Text('photos tab'));
          },
        ),
        GoRoute(
          path: '/trips/:id',
          builder: (_, s) => TripScreen(
            tripId: s.pathParameters['id']!,
            initialTab: TripTab.fromQuery(s.uri.queryParameters['tab']),
          ),
        ),
        GoRoute(path: '/trips/:id/activity', builder: (_, s) => TripActivityScreen(tripId: s.pathParameters['id']!)),
        GoRoute(
          path: '/trips/:id/places/:stop',
          builder: (_, s) => TripPlaceScreen(tripId: s.pathParameters['id']!, stopId: s.pathParameters['stop']!),
        ),
      ],
    );
    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        currentUserIdProvider.overrideWithValue('me'),
        authStateChangesProvider.overrideWith((ref) => Stream<User?>.value(_User())),
        firestoreSyncV2ServiceProvider.overrideWithValue(cloud),
        mapTilesProvider.overrideWithValue(false),
        tripPhotoUploadQualityStoreProvider.overrideWithValue(InMemoryTripPhotoUploadQualityStore()),
        thumbnailCacheServiceProvider.overrideWithValue(ThumbnailCacheService(
          client: MockClient((_) async => http.Response('', 404)),
          overrideCacheDir: Directory.systemTemp,
        )),
        tripPhotoServiceProvider.overrideWithValue(TripPhotoService(
          db: db,
          firestoreSync: cloud,
          driveService: drive,
          cleanupJournal: journal,
          readFile: (_) async => Uint8List.fromList([1, 2, 3]),
        )),
        for (final MapEntry(key: tripId, value: list) in members.entries)
          tripMembersProvider(tripId).overrideWith((ref) => Stream.value(list)),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => Consumer(
          builder: (context, ref, _) {
            // The app's router follows who is signed in, whatever page is open.
            ref.watch(authStateChangesProvider);
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            );
          },
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  Future<Photo> photoRow(WidgetTester tester, String id) async =>
      (await tester.runAsync(() => (db.select(db.photos)..where((p) => p.id.equals(id))).getSingle()))!;

  final shareButton = find.byKey(const Key('photoShareToTrip'));

  group('on a photo\'s page', () {
    testWidgets('sharing: says where it goes, uploads with the caption and the place, and can be taken back', (tester) async {
      final t = (await tester.runAsync(() async {
        final t = await seedTrip();
        await seedPhoto('p1');
        return t;
      }))!;
      await open(tester, '/photo/p1', members: {
        t.trip.id: [member(t.trip.id, 'me', TripMemberRole.owner, 'Mika')],
      });
      expect(find.text('Share to “Kansai”'), findsOneWidget);

      await tester.tap(shareButton);
      await tester.pumpAndSettle();
      expect(find.textContaining('your own Google Drive'), findsOneWidget);
      expect(find.textContaining('Anyone with its link can open it'), findsOneWidget);
      expect(find.text('Original'), findsOneWidget, reason: 'the upload quality, original by default');
      expect(drive.uploads, isEmpty, reason: 'nothing goes up before Share');

      drive.hold = Completer<void>();
      await tester.enterText(find.byKey(const Key('photoShareCaption')), '  Sunset  ');
      await tester.tap(find.byKey(const Key('photoShareConfirm')));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Sharing…'), findsOneWidget);
      expect(shareButton, findsNothing, reason: 'not twice');
      drive.hold!.complete();
      await tester.pumpAndSettle();

      expect(drive.uploads.single, (tripId: t.trip.id, photoId: 'p1', stopId: t.stop.id));
      final row = cloud.tripPhotos[t.trip.id]!['p1']!;
      expect((row.caption, row.uploadedBy, row.uploadedByName, row.placeKey), ('Sunset', 'me', 'Mika', 'uji'));
      expect(find.byKey(const Key('photoSharedTo')), findsOneWidget);
      expect((await photoRow(tester, 'p1')).isShared, isTrue);

      await tester.pumpAndSettle(const Duration(seconds: 5));
      await tester.tap(find.byKey(const Key('photoUnshare')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Your original photo isn\'t touched'), findsOneWidget);
      await tester.tap(find.byKey(const Key('sharedPhotoRemoveConfirm')));
      await tester.pumpAndSettle();
      expect(drive.deleted, ['drive_p1']);
      expect(cloud.tripPhotos[t.trip.id], isEmpty);
      expect(find.text('Removed from the trip.'), findsOneWidget);
      expect(shareButton, findsOneWidget, reason: 'it can be shared again');
      await close(tester);
    });

    testWidgets('cancelling the sheet or the question changes nothing', (tester) async {
      final t = (await tester.runAsync(() async {
        final t = await seedTrip();
        await seedPhoto('p1', tripId: t.trip.id);
        return t;
      }))!;
      await open(tester, '/photo/p1', members: {
        t.trip.id: [member(t.trip.id, 'me', TripMemberRole.editor, 'Mika')],
      });
      await tester.tap(shareButton);
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(drive.uploads, isEmpty);
      expect(shareButton, findsOneWidget);
      await close(tester);
    });

    testWidgets('a failed upload says why, and it can be tried again', (tester) async {
      final t = (await tester.runAsync(() async {
        final t = await seedTrip();
        await seedPhoto('p1', tripId: t.trip.id);
        return t;
      }))!;
      drive.uploadError = const GoogleDriveUploadException('Drive is full');
      await open(tester, '/photo/p1', members: {
        t.trip.id: [member(t.trip.id, 'me', TripMemberRole.editor, 'Mika')],
      });
      await tester.tap(shareButton);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('photoShareConfirm')));
      await tester.pumpAndSettle();
      expect(find.text("Couldn't share the photo: Drive is full"), findsOneWidget);
      expect((await photoRow(tester, 'p1')).isShared, isFalse);
      expect(shareButton, findsOneWidget);
      await close(tester);
    });

    testWidgets('no button on a private trip, or for a member who can only view', (tester) async {
      final ids = (await tester.runAsync(() async {
        final private = await seedTrip(title: 'Mine', group: false);
        final viewed = await seedTrip(title: 'Theirs', owner: 'ken');
        await seedPhoto('private', tripId: private.trip.id);
        await seedPhoto('viewed', tripId: viewed.trip.id);
        return viewed.trip.id;
      }))!;
      final members = {
        ids: [member(ids, 'ken', TripMemberRole.owner, 'Ken'), member(ids, 'me', TripMemberRole.viewer, 'Mika')],
      };
      await open(tester, '/photo/private', members: members);
      expect(find.byType(PhotoScreen), findsOneWidget);
      expect(shareButton, findsNothing);
      await close(tester);
      await open(tester, '/photo/viewed', members: members);
      expect(find.byType(PhotoScreen), findsOneWidget);
      expect(shareButton, findsNothing);
      await close(tester);
    });

    testWidgets('a photo of no trip, at a place in two shared trips: asks which', (tester) async {
      final ids = (await tester.runAsync(() async {
        final a = await seedTrip(title: 'Kansai A');
        final b = await seedTrip(title: 'Kansai B');
        await seedPhoto('p1');
        return (a: a.trip.id, b: b.trip.id);
      }))!;
      await open(tester, '/photo/p1', members: {
        for (final id in [ids.a, ids.b]) id: [member(id, 'me', TripMemberRole.owner, 'Mika')],
      });
      await tester.tap(shareButton);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('shareTo-${ids.b}')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('photoShareConfirm')));
      await tester.pumpAndSettle();
      expect(drive.uploads.single.tripId, ids.b);
      await close(tester);
    });

    testWidgets('a photo of a frame whose stop was folded goes to the place it went into', (tester) async {
      final t = (await tester.runAsync(() async {
        final t = await seedTrip();
        final other = await trips.createTripOnlySpot(tripId: t.trip.id, name: '三の間', lat: 34.8921, lng: 135.8075, addedBy: 'me');
        await db.into(db.newReferenceImages).insert(
            NewReferenceImagesCompanion.insert(id: 'f1', stopId: Value(other.id), localPath: const Value('missing.png')));
        await (db.update(db.stops)..where((s) => s.id.equals(other.id)))
            .write(StopsCompanion(deletedAt: Value(DateTime(2026, 12)), mergedInto: Value(t.stop.id)));
        await seedPhoto('p1', tripId: t.trip.id, frameId: 'f1');
        return t;
      }))!;
      await open(tester, '/photo/p1', members: {
        t.trip.id: [member(t.trip.id, 'me', TripMemberRole.owner, 'Mika')],
      });
      await tester.tap(shareButton);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('photoShareConfirm')));
      await tester.pumpAndSettle();
      expect(drive.uploads.single.stopId, t.stop.id);
      await close(tester);
    });

    testWidgets('a photo of no trip: a trip where its place was folded into a stop since deleted isn\'t offered', (tester) async {
      final id = (await tester.runAsync(() async {
        final t = await seedTrip();
        final other = await trips.createTripOnlySpot(tripId: t.trip.id, name: '三の間', lat: 34.8921, lng: 135.8075, addedBy: 'me');
        await (db.update(db.stops)..where((s) => s.id.equals(t.stop.id)))
            .write(StopsCompanion(deletedAt: Value(DateTime(2026, 12)), mergedInto: Value(other.id)));
        await seedPhoto('p1');
        return (trip: t.trip.id, other: other.id);
      }))!;
      final members = {
        id.trip: [member(id.trip, 'me', TripMemberRole.owner, 'Mika')],
      };
      await open(tester, '/photo/p1', members: members);
      expect(shareButton, findsOneWidget, reason: 'its place lives on in the other stop');
      await tester.runAsync(() => (db.update(db.stops)..where((s) => s.id.equals(id.other)))
          .write(StopsCompanion(deletedAt: Value(DateTime(2026, 12, 2)))));
      await tester.pumpAndSettle();
      expect(shareButton, findsNothing);
      await close(tester);
    });

    testWidgets('confirming the same share twice uploads once', (tester) async {
      final t = (await tester.runAsync(() async {
        final t = await seedTrip();
        await seedPhoto('p1', tripId: t.trip.id);
        return t;
      }))!;
      drive.hold = Completer<void>();
      await open(tester, '/photo/p1', members: {
        t.trip.id: [member(t.trip.id, 'me', TripMemberRole.owner, 'Mika')],
      });
      // Two taps before the sheet is up open two sheets.
      final tap = tester.widget<FilledButton>(shareButton).onPressed!;
      tap();
      tap();
      await tester.pumpAndSettle();
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byKey(const Key('photoShareConfirm')).last);
        await tester.pump(const Duration(milliseconds: 500));
      }
      drive.hold!.complete();
      await tester.pumpAndSettle();
      expect(drive.uploads, hasLength(1));
      expect(find.textContaining("Couldn't share"), findsNothing);
      await close(tester);
    });

    testWidgets('fits a narrow phone with large text, in Chinese', (tester) async {
      final t = (await tester.runAsync(() async {
        final t = await seedTrip(title: '關西聖地巡禮之旅二〇二六年秋天');
        await seedPhoto('p1', tripId: t.trip.id);
        return t;
      }))!;
      await open(
        tester,
        '/photo/p1',
        members: {
          t.trip.id: [member(t.trip.id, 'me', TripMemberRole.owner, 'Mika')],
        },
        size: const Size(320, 700),
        textScale: 2,
        locale: const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      );
      expect(find.textContaining('分享到「關西'), findsOneWidget);
      await tester.tap(shareButton);
      await tester.pumpAndSettle();
      expect(find.textContaining('Google 雲端硬碟'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await close(tester);
    });
  });

  group('in the trip', () {
    testWidgets('a private trip has no Photos tab; a shared one does, and opens on it from a link', (tester) async {
      final ids = (await tester.runAsync(() async {
        final private = await seedTrip(title: 'Mine', group: false);
        final group = await seedTrip();
        return (private: private.trip.id, group: group.trip.id);
      }))!;
      final members = {
        ids.group: [member(ids.group, 'me', TripMemberRole.owner, 'Mika')],
      };
      await open(tester, '/trips/${ids.private}?tab=photos', members: members);
      expect(find.widgetWithText(Tab, 'Photos'), findsNothing);
      expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 0);
      await close(tester);

      await open(tester, '/trips/${ids.group}?tab=photos', members: members);
      expect(find.text('No shared photos yet'), findsOneWidget);
      expect(find.textContaining('share it to this trip'), findsOneWidget);
      await tester.tap(find.text('Choose a photo'));
      await tester.pumpAndSettle();
      expect(visited, ['/photos']);
      await close(tester);
    });

    testWidgets('sharing a trip while it\'s open adds the tab and keeps the open one', (tester) async {
      final t = (await tester.runAsync(() => seedTrip(group: false)))!;
      await open(tester, '/trips/${t.trip.id}?tab=members', members: {
        t.trip.id: [member(t.trip.id, 'me', TripMemberRole.owner, 'Mika')],
      });
      TabController tabs() => tester.widget<TabBar>(find.byType(TabBar)).controller!;
      expect((tabs().length, tabs().index), (2, 1));
      await tester.runAsync(() => (db.update(db.trips)..where((x) => x.id.equals(t.trip.id)))
          .write(const TripsCompanion(sharing: Value('group'))));
      await tester.pumpAndSettle();
      expect((tabs().length, tabs().index), (3, 2), reason: 'still on Members');
      expect(find.widgetWithText(Tab, 'Photos'), findsOneWidget);
      await tester.runAsync(() => (db.update(db.trips)..where((x) => x.id.equals(t.trip.id)))
          .write(const TripsCompanion(sharing: Value('private'))));
      await tester.pumpAndSettle();
      expect((tabs().length, tabs().index), (2, 1));
      expect(tester.takeException(), isNull);
      await close(tester);
    });

    testWidgets('by day and by place; the owner can take someone else\'s out', (tester) async {
      final t = (await tester.runAsync(() => seedTrip()))!;
      final id = t.trip.id;
      cloud.tripPhotos[id] = {
        'a': shared('a', id, stopId: t.stop.id, at: DateTime(2025, 11, 20, 9), caption: 'Morning'),
        'b': shared('b', id, placeKey: 'uji', at: DateTime(2025, 11, 21, 9)),
        'c': shared('c', id, by: 'gone', byName: 'Aya', placeKey: 'elsewhere', at: DateTime(2025, 11, 21, 10)),
      };
      await open(tester, '/trips/$id?tab=photos', members: {
        id: [member(id, 'me', TripMemberRole.owner, 'Mika'), member(id, 'ken', TripMemberRole.editor, 'Ken')],
      });
      expect(find.text('Fri, Nov 21, 2025'), findsOneWidget);
      expect(find.text('Thu, Nov 20, 2025'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^Ken, 宇治橋, Nov 20, Morning')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^Aya, Nov 21')), findsOneWidget, reason: 'who left keeps their name');

      await tester.tap(find.byKey(const Key('tripPhotosByPlace')));
      await tester.pumpAndSettle();
      expect(find.text('宇治橋'), findsOneWidget);
      expect(find.text('Other places'), findsOneWidget);
      expect(tester.getTopLeft(find.text('宇治橋')).dy, lessThan(tester.getTopLeft(find.text('Other places')).dy));

      await tester.tap(find.byKey(const ValueKey('sharedPhoto:a')));
      await tester.pumpAndSettle();
      expect(find.text('Morning'), findsOneWidget);
      expect(find.text('Open the original'), findsOneWidget);
      expect(find.text('Open the place'), findsOneWidget);
      await tester.tap(find.byKey(const Key('sharedPhotoRemove')));
      await tester.pumpAndSettle();
      expect(find.textContaining("Ken's app deletes the copy in their Google Drive"), findsOneWidget);
      await tester.tap(find.byKey(const Key('sharedPhotoRemoveConfirm')));
      await tester.pumpAndSettle();
      expect(cloud.tripPhotos[id]!.keys, ['b', 'c']);
      expect(drive.deleted, isEmpty, reason: "Ken's file isn't the owner's to delete");
      expect(find.byKey(const ValueKey('sharedPhoto:a')), findsNothing);
      await close(tester);
    });

    testWidgets('an editor can take out only their own', (tester) async {
      final t = (await tester.runAsync(() => seedTrip(owner: 'ken')))!;
      final id = t.trip.id;
      cloud.tripPhotos[id] = {
        'theirs': shared('theirs', id, stopId: t.stop.id),
        'mine': shared('mine', id, by: 'me', byName: 'Mika', stopId: t.stop.id),
      };
      drive.deleteError = Exception('offline');
      await open(tester, '/trips/$id?tab=photos', members: {
        id: [member(id, 'ken', TripMemberRole.owner, 'Ken'), member(id, 'me', TripMemberRole.editor, 'Mika')],
      });
      await tester.tap(find.byKey(const ValueKey('sharedPhoto:theirs')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sharedPhotoRemove')), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('sharedPhoto:mine')));
      await tester.pumpAndSettle();
      expect(find.text('You'), findsOneWidget);
      await tester.tap(find.byKey(const Key('sharedPhotoRemove')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sharedPhotoRemoveConfirm')));
      await tester.pumpAndSettle();
      expect(cloud.tripPhotos[id]!.keys, ['theirs']);
      expect(find.textContaining('will be deleted once it can be reached'), findsOneWidget);
      await close(tester);
    });

    testWidgets('the place\'s page shows the photos of that place, and nothing without any', (tester) async {
      final ids = (await tester.runAsync(() async {
        final t = await seedTrip();
        final other = await trips.createTripOnlySpot(tripId: t.trip.id, name: '平等院', lat: 34.889, lng: 135.807, addedBy: 'me');
        return (trip: t.trip.id, uji: t.stop.id, other: other.id);
      }))!;
      cloud.tripPhotos[ids.trip] = {'a': shared('a', ids.trip, stopId: ids.uji)};
      final members = {
        ids.trip: [member(ids.trip, 'me', TripMemberRole.owner, 'Mika'), member(ids.trip, 'ken', TripMemberRole.editor, 'Ken')],
      };
      await open(tester, '/trips/${ids.trip}/places/${ids.uji}', members: members, size: const Size(360, 1400));
      await tester.scrollUntilVisible(find.byKey(const ValueKey('sharedPhoto:a')), 200,
          scrollable: find.descendant(of: find.byKey(const Key('placePage')), matching: find.byType(Scrollable)).first);
      expect(find.textContaining('Shared photos'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('sharedPhoto:a')));
      await tester.pumpAndSettle();
      expect(find.text('Open the place'), findsNothing, reason: 'it was opened from there');
      await close(tester);

      await open(tester, '/trips/${ids.trip}/places/${ids.other}', members: members, size: const Size(360, 1400));
      expect(find.byKey(const Key('placeSharedPhotos')), findsNothing);
      expect(find.textContaining('Shared photos'), findsNothing);
      await close(tester);
    });

    testWidgets('What changed leads from a shared photo to the trip\'s photos', (tester) async {
      final t = (await tester.runAsync(() async {
        final t = await seedTrip();
        await db.into(db.tripActivities).insert(TripActivitiesCompanion.insert(
              id: 'x1',
              tripId: t.trip.id,
              actorId: 'ken',
              action: 'share_photo',
              entityType: 'photo',
              entityId: 'a',
              summary: 'shared a photo at 宇治橋',
              createdAt: DateTime.now(),
            ));
        return t;
      }))!;
      await open(tester, '/trips/${t.trip.id}/activity', members: {
        t.trip.id: [member(t.trip.id, 'me', TripMemberRole.owner, 'Mika'), member(t.trip.id, 'ken', TripMemberRole.editor, 'Ken')],
      });
      await tester.tap(find.byKey(const Key('activity_x1')));
      await tester.pumpAndSettle();
      expect(find.text('No shared photos yet'), findsOneWidget);
      await close(tester);
    });
  });

  test('a photo\'s place: its stop, the stop that one was folded into, else its place', () {
    Stop stop(String id, String key, {String? into, bool gone = false}) => Stop(
          id: id,
          tripId: 't',
          placeKey: key,
          name: id,
          lat: 0,
          lng: 0,
          addedBy: 'me',
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026),
          deletedAt: gone || into != null ? DateTime(2026) : null,
          mergedInto: into,
          syncStatus: 0,
        );
    final stops = TripStopLookup([
      stop('a', 'ka'),
      stop('b', 'kb', into: 'c'),
      stop('c', 'kc', into: 'a'),
      stop('d', 'kd', gone: true),
      stop('loop1', 'kl', into: 'loop2'),
      stop('loop2', 'kl2', into: 'loop1'),
    ]);
    expect(stops.stopFor(stopId: 'a')?.id, 'a');
    expect(stops.stopFor(stopId: 'b')?.id, 'a', reason: 'folded twice');
    expect(stops.stopFor(placeKey: 'kb')?.id, 'a');
    expect(stops.stopFor(stopId: 'd', placeKey: 'ka')?.id, 'a', reason: 'its stop is gone, its place is not');
    expect(stops.stopFor(stopId: 'd', placeKey: 'kd'), isNull);
    expect(stops.stopFor(stopId: 'loop1', placeKey: 'kl'), isNull);

    final photos = [
      shared('1', 't', placeKey: 'nowhere'),
      shared('2', 't', stopId: 'b'),
      shared('3', 't', placeKey: 'ka'),
    ];
    final groups = groupSharedPhotosByPlace(photos, stops);
    expect([for (final g in groups) (g.stop?.id, [for (final p in g.photos) p.id])].toString(), '[(a, [2, 3]), (null, [1])]');
    expect([for (final p in sharedPhotosAt(photos, stops, {'a'})) p.id], ['2', '3']);
  });

  group('small copies of a Drive photo', () {
    final url = TripPhoto.downloadUrlForFileId('abc');
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('shared_photos_test'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('asks Google for the size shown, once per size', () async {
      final asked = <String>[];
      final cache = ThumbnailCacheService(
        client: MockClient((req) async {
          asked.add('${req.url}');
          return http.Response.bytes([1], 200, headers: {'content-type': 'image/jpeg'});
        }),
        overrideCacheDir: dir,
      );
      final small = await cache.getOrFetchDriveImage(url, width: 480);
      expect(await cache.getOrFetchDriveImage(url, width: 480), small);
      final large = await cache.getOrFetchDriveImage(url, width: 2048);
      expect(large, isNot(small));
      expect(asked, ['https://lh3.googleusercontent.com/d/abc=w480', 'https://lh3.googleusercontent.com/d/abc=w2048']);
    });

    test('the original when Google has no small copy; frames still ask for the original first', () async {
      final asked = <String>[];
      final cache = ThumbnailCacheService(
        client: MockClient((req) async {
          asked.add(req.url.host);
          return req.url.host == 'lh3.googleusercontent.com' ? http.Response('', 404) : http.Response.bytes([1], 200);
        }),
        overrideCacheDir: dir,
      );
      expect(await cache.getOrFetchDriveImage(url, width: 480), isNotNull);
      expect(asked, ['lh3.googleusercontent.com', 'drive.google.com']);
      asked.clear();
      expect(await cache.getOrFetchThumbnail(url), isNotNull);
      expect(asked, ['drive.google.com']);
    });
  });
}
