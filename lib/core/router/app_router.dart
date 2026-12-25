import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// Add this
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_planner/features/auth/providers/auth_provider.dart'; // Add this
import 'package:trip_planner/features/auth/screens/login_screen.dart'; // Add this

import '../../features/catalog/screens/explore_nearby_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/photos/providers/photos_providers.dart';
import '../../features/photos/screens/photo_screen.dart';
import '../../features/photos/screens/photos_screen.dart';
import '../../features/poi/screens/photo_edit_screen.dart';
import '../../features/camera/screens/camera_screen.dart';
import '../../features/camera/screens/shot_series_screen.dart';
import '../../features/camera/services/photo_edit_route.dart';
import '../../features/library/screens/anitabi_import_screen.dart';
import '../../features/library/screens/labels_screen.dart';
import '../../features/library/screens/library_screen.dart';
import '../../features/library/screens/place_screen.dart';
import '../../features/routes/models/example_route.dart' show exampleRouteRedirect;
import '../../features/routes/screens/example_routes_screen.dart';
import '../../features/sharing/invite_links.dart';
import '../../features/sharing/screens/join_trip_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/trip/screens/library_picker_screen.dart';
import '../../features/trip/screens/new_spot_screen.dart';
import '../../features/trip/screens/pilgrimage_day_map_screen.dart';
import '../../features/trip/screens/stop_screen.dart';
import '../../features/trip/screens/trip_place_screen.dart';
import '../../features/trip/screens/trip_list_screen.dart';
import '../../features/trip/screens/trip_activity_screen.dart';
import '../../features/trip/screens/trip_schedule_screen.dart';
import '../../features/trip/screens/trip_screen.dart';
import '../../features/trip/screens/trip_trash_screen.dart';

import '../database/database.dart';
import '../providers/database_provider.dart';
import 'app_frame.dart';

part 'app_router.g.dart';

/// The app's one router. It lives as long as the app: signing in or out
/// only re-runs [GoRouter.redirect] (through `refreshListenable`), so the
/// screen the user signed in from, and everything under it, stays where it
/// was, with its back button. (Rebuilding the router on sign-in used to
/// restart navigation at that screen with nothing to go back to.)
@Riverpod(keepAlive: true)
GoRouter router(RouterRef ref) {
  final authChanged = ValueNotifier<int>(0);
  ref.listen(authStateChangesProvider, (_, _) => authChanged.value++);

  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: authChanged,
    
    // AUTH REDIRECT LOGIC
    redirect: (context, state) {
      // Hosting serves a route's link page as a folder (`/t/<id>/`), so a
      // link may arrive with a trailing slash; the routes have none.
      final path = state.uri.path;
      if (path.length > 1 && path.endsWith('/')) {
        return state.uri.replace(path: path.replaceFirst(RegExp(r'/+$'), '')).toString();
      }

      final authState = ref.read(authStateChangesProvider);
      
      // 1. Loading state: Do not force redirect, wait for resolution.
      if (authState.isLoading) return null; 

      // 2. Safely check if user is logged in (handles both data and error states cleanly).
      final isLoggedIn = authState.valueOrNull != null;

      // 3. Define explicit cloud-only routes that require authentication.
      final isCloudRoute = state.uri.path.startsWith('/cloud-share');

      // 4. Gatekeeper: Unauthenticated users trying to access cloud routes.
      if (!isLoggedIn && isCloudRoute) {
        return '/login';
      }

      // 5. Anti-bounce: Authenticated users should not see the login screen.
      if (isLoggedIn && state.uri.path == '/login') {
        return '/';
      }

      // 6. DEFAULT (Offline-first core): Allow all other navigation (e.g., '/', '/library', '/trips').
      return null;
    },
    routes: [
      // Add the new Login route
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),

      // --- Your Existing Routes Start Here ---
      // The main tabs, inside the app's frame (its bottom bar). Every other
      // route opens full screen over the frame.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppFrame(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/trips', builder: (context, state) => const TripListScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/library', builder: (context, state) => const LibraryScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/photos',
              builder: (context, state) => PhotosScreen(filter: PhotosFilter.fromQuery(state.uri.queryParameters['filter'])),
            ),
          ]),
        ],
      ),
      GoRoute(path: '/settings', builder: (context, state) => const SettingsScreen()),
      GoRoute(path: '/trips/deleted', builder: (context, state) => const DeletedTripsScreen()),
      GoRoute(
        path: '/trips/:tripId/trash',
        builder: (context, state) => TripTrashScreen(tripId: state.pathParameters['tripId']!),
      ),
      GoRoute(
        path: '/trips/:tripId/activity',
        builder: (context, state) => TripActivityScreen(tripId: state.pathParameters['tripId']!),
      ),
      GoRoute(
        path: '/trips/:tripId',
        builder: (context, state) => TripScreen(
          tripId: state.pathParameters['tripId']!,
          initialTab: TripTab.fromQuery(state.uri.queryParameters['tab']),
        ),
      ),
      GoRoute(
        path: '/trips/:tripId/schedule',
        builder: (context, state) => TripScheduleScreen(tripId: state.pathParameters['tripId']!),
      ),
      GoRoute(
        path: '/trips/:tripId/map',
        builder: (context, state) => PilgrimageDayMapScreen(
          tripId: state.pathParameters['tripId']!,
          initialDayId: state.uri.queryParameters['day'],
        ),
      ),
      GoRoute(
        path: '/trips/:tripId/stops',
        builder: (context, state) => TripScreen(
          tripId: state.pathParameters['tripId']!,
          initialTab: TripTab.places,
        ),
      ),
      GoRoute(
        path: '/trips/:tripId/stops/add',
        builder: (context, state) => LibraryPickerScreen(
          tripId: state.pathParameters['tripId']!,
          initialDayId: state.uri.queryParameters['day'],
        ),
      ),
      GoRoute(
        path: '/trips/:tripId/stops/new',
        builder: (context, state) => NewSpotScreen(
          tripId: state.pathParameters['tripId']!,
        ),
      ),
      GoRoute(
        // A place of the trip: the group of [stopId], or the stop itself
        // when it's in no group.
        path: '/trips/:tripId/places/:stopId',
        builder: (context, state) => TripPlaceScreen(
          tripId: state.pathParameters['tripId']!,
          stopId: state.pathParameters['stopId']!,
        ),
      ),
      GoRoute(
        path: '/trips/:tripId/stops/:stopId',
        builder: (context, state) => StopScreen(
          tripId: state.pathParameters['tripId']!,
          stopId: state.pathParameters['stopId']!,
        ),
      ),
      GoRoute(
        // Joining a trip: the code screen, or an invite link's preview
        // (`/join?token=…`, or `?code=` from the web page's button).
        path: '/join',
        builder: (context, state) => JoinTripScreen(invite: inviteFromQuery(state.uri.queryParameters)),
      ),
      GoRoute(
        // `/join/K7MQ2P`, which the web page understands too.
        path: '/join/:invite',
        builder: (context, state) => JoinTripScreen(
          invite: inviteFromQuery({'token': state.pathParameters['invite']!, 'code': state.pathParameters['invite']!}),
        ),
      ),
      // Example routes: the list, and one route, which anyone can open and
      // copy into a private trip (`trip-planner-2775c.web.app/t/<id>`).
      GoRoute(path: '/t', builder: (context, state) => const ExampleRoutesScreen()),
      GoRoute(
        path: '/t/:routeId',
        redirect: (context, state) => exampleRouteRedirect(state.pathParameters['routeId']),
        builder: (context, state) => ExampleRouteScreen(routeId: state.pathParameters['routeId']!),
      ),
      GoRoute(
        path: '/library/labels',
        builder: (context, state) => const LabelsScreen(),
      ),
      GoRoute(
        // A place picked on the map and saved to the library.
        path: '/library/new',
        // `?pick=1`: hand the new place's key back instead of opening it.
        builder: (context, state) => NewSpotScreen(returnsPlaceKey: state.uri.queryParameters['pick'] == '1'),
      ),
      GoRoute(
        path: '/library/import',
        builder: (context, state) => const AnitabiImportScreen(),
      ),
      GoRoute(
        path: '/explore',
        builder: (context, state) {
          final q = state.uri.queryParameters;
          return ExploreNearbyScreen(
            initialLat: double.tryParse(q['lat'] ?? ''),
            initialLng: double.tryParse(q['lng'] ?? ''),
            initialLabel: q['label'],
            initialRadiusMeters: double.tryParse(q['radius'] ?? '') ?? 5000,
          );
        },
      ),
      GoRoute(
        path: '/library/places/:placeKey',
        builder: (context, state) => PlaceScreen(placeKey: state.pathParameters['placeKey']!),
      ),
      GoRoute(
        path: '/library/places/:placeKey/location',
        builder: (context, state) => NewSpotScreen(movePlaceKey: state.pathParameters['placeKey']!),
      ),
      GoRoute(
        // The photo editor, for a place or for none yet: see PhotoEditArgs.
        path: '/photo-edit',
        builder: (context, state) => _photoEditScreen(state),
      ),
      GoRoute(
        // The photos kept on the spot, waiting to be edited at home: now a
        // filter of the Photos tab.
        path: '/photos-to-edit',
        redirect: (context, state) => '/photos?filter=edit',
      ),
      GoRoute(
        // One photo next to its frame.
        path: '/photo/:photoId',
        builder: (context, state) => PhotoScreen(photoId: state.pathParameters['photoId']!),
      ),
      GoRoute(
        // Several shots at a spot, against its frames, then keep the ones you want.
        path: '/shots',
        builder: (context, state) => ShotSeriesScreen(args: ShotSeriesArgs.fromQuery(state.uri.queryParametersAll)),
      ),
      GoRoute(
        path: '/camera',
        builder: (context, state) => CameraScreen(
          placeKey: state.uri.queryParameters['place'],
          tripId: state.uri.queryParameters['trip'],
          stopId: state.uri.queryParameters['stop'],
          frameId: state.uri.queryParameters['frame'],
        ),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    authChanged.dispose();
  });
  return router;
}

/// The photo editor, from the query ([PhotoEditArgs]).
Widget _photoEditScreen(GoRouterState state) {
  final args = PhotoEditArgs.fromQuery(state.uri.queryParameters);
  if (args == null) {
    return const Scaffold(
      body: Center(child: Text('Missing source path.')),
    );
  }
  if (args.path.isEmpty && args.photoId != null) {
    return _PhotoEditFromDb(args: args);
  }
  if (args.referencePath == null && args.referenceImageId != null) {
    return _PhotoEditWithFrameLookup(args: args);
  }
  return PhotoEditScreen(
    placeKey: args.placeKey,
    tripId: args.tripId,
    derivedFromId: args.photoId,
    sourcePath: args.path,
    referencePath: args.referencePath,
    referenceImageId: args.referenceImageId,
    wasUpload: args.upload,
    isCapture: args.capture,
  );
}

class _PhotoEditFromDb extends ConsumerWidget {
  final PhotoEditArgs args;
  const _PhotoEditFromDb({required this.args});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entry = ref.watch(photoEntryProvider(args.photoId!));
    return entry.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text("Couldn't load photo: $e"))),
      data: (data) {
        if (data == null) {
          return const Scaffold(body: Center(child: Text('Photo not found.')));
        }
        final refPath = args.referencePath ??
            ((data.frame?.localPath?.isNotEmpty ?? false)
                ? data.frame!.localPath
                : (kIsWeb ? data.frame?.remoteUrl : null));
        return PhotoEditScreen(
          placeKey: args.placeKey ?? data.photo.placeKey,
          tripId: args.tripId ?? data.photo.tripId,
          derivedFromId: data.photo.id,
          sourcePath: data.photo.localPath,
          referencePath: refPath,
          referenceImageId: args.referenceImageId ?? data.frame?.id,
          wasUpload: args.upload,
          isCapture: args.capture,
        );
      },
    );
  }
}

final frameLookupProvider = FutureProvider.autoDispose.family<NewReferenceImage?, String>((ref, frameId) async {
  final db = ref.watch(databaseProvider);
  return (db.select(db.newReferenceImages)..where((t) => t.id.equals(frameId))).getSingleOrNull();
});

class _PhotoEditWithFrameLookup extends ConsumerWidget {
  final PhotoEditArgs args;
  const _PhotoEditWithFrameLookup({required this.args});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final frameAsync = ref.watch(frameLookupProvider(args.referenceImageId!));
    return frameAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text("Couldn't load frame: $e"))),
      data: (frame) {
        final refPath = args.referencePath ??
            (frame == null
                ? null
                : ((frame.localPath?.isNotEmpty ?? false)
                    ? frame.localPath
                    : (kIsWeb ? frame.remoteUrl : null)));
        return PhotoEditScreen(
          placeKey: args.placeKey,
          tripId: args.tripId,
          derivedFromId: args.photoId,
          sourcePath: args.path,
          referencePath: refPath,
          referenceImageId: args.referenceImageId,
          wasUpload: args.upload,
          isCapture: args.capture,
        );
      },
    );
  }
}
