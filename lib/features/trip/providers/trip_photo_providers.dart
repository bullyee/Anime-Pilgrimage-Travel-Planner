import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/providers/database_provider.dart';
import '../../../core/utils/app_result.dart';
import '../../auth/providers/auth_provider.dart';
import '../../sharing/providers/group_sharing_providers.dart';
import '../../sync/providers/drive_cleanup_providers.dart';
import '../../sync/providers/frame_transfer_providers.dart';
import '../../sync/providers/sync_v2_providers.dart';
import '../models/shared_photo_places.dart';
import '../models/stop_group.dart' show clampText;
import '../models/trip_photo.dart';
import '../services/trip_photo_service.dart';
import 'trip_place_providers.dart';
import 'trip_providers.dart';

/// Provides [TripPhotoService] for opt-in sharing and removal of trip photos via Google Drive.
final tripPhotoServiceProvider = Provider<TripPhotoService>((ref) {
  return TripPhotoService(
    db: ref.watch(databaseProvider),
    firestoreSync: ref.watch(firestoreSyncV2ServiceProvider),
    driveService: ref.watch(googleDriveFrameServiceProvider),
    cleanupJournal: ref.watch(driveCleanupJournalProvider),
  );
});

/// Streams all active shared photos under `tripsV2/{tripId}/photos` (newest first).
/// Emits an empty list when signed out or when the trip is local-private so callers
/// don't trigger permission-denied reads.
final sharedTripPhotosProvider = StreamProvider.autoDispose.family<List<TripPhoto>, String>((ref, tripId) {
  final user = ref.watch(authStateChangesProvider).valueOrNull;
  if (user == null) {
    return Stream.value(const []);
  }
  final localTrip = ref.watch(tripDetailProvider(tripId)).valueOrNull;
  if (localTrip != null && localTrip.sharing != 'group') {
    return Stream.value(const []);
  }
  return ref.watch(firestoreSyncV2ServiceProvider).watchTripPhotos(tripId);
});

/// Groups shared photos for [tripId] by local calendar day, newest day first.
final tripPhotosByDayProvider =
    Provider.autoDispose.family<AsyncValue<List<(DateTime, List<TripPhoto>)>>, String>((ref, tripId) {
  return ref.watch(sharedTripPhotosProvider(tripId)).whenData(groupTripPhotosByDay);
});

/// Groups shared photos for [tripId] by `placeKey`, newest photo group first.
final tripPhotosByPlaceProvider =
    Provider.autoDispose.family<AsyncValue<List<(String?, List<TripPhoto>)>>, String>((ref, tripId) {
  return ref.watch(sharedTripPhotosProvider(tripId)).whenData(groupTripPhotosByPlace);
});

/// Filters shared photos for a specific stop (or place when `stopId` is unset).
final stopSharedPhotosProvider = Provider.autoDispose
    .family<AsyncValue<List<TripPhoto>>, ({String tripId, String stopId, String? placeKey})>((ref, args) {
  return ref.watch(sharedTripPhotosProvider(args.tripId)).whenData(
        (photos) => filterTripPhotosForStop(photos, stopId: args.stopId, placeKey: args.placeKey),
      );
});

/// [tripId]'s stops, to find the place a shared photo belongs to.
final tripStopLookupProvider = StreamProvider.autoDispose.family<TripStopLookup, String>((ref, tripId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.stops)
        ..where((s) => s.tripId.equals(tripId))
        ..orderBy([(s) => OrderingTerm(expression: s.createdAt), (s) => OrderingTerm(expression: s.id)]))
      .watch()
      .map(TripStopLookup.new);
});

/// The files on this device of the user's own photos of [tripId], by photo
/// id: a photo they shared shows from its file, without downloading it.
final ownTripPhotoPathsProvider = Provider.autoDispose.family<Map<String, String>, String>((ref, tripId) {
  final photos = ref.watch(tripPhotosProvider(tripId)).valueOrNull ?? const <Photo>[];
  return {for (final p in photos) p.id: p.localPath};
});

/// The shared trips a photo can go to: the trip it's filed under, or, for a
/// photo filed under none, those that have its place, also when its stop was
/// folded into another one. Only the ones the user
/// can edit take it; [canEditTripProvider] tells which.
final photoShareTripsProvider = StreamProvider.autoDispose.family<List<Trip>, String>((ref, photoId) {
  final db = ref.watch(databaseProvider);
  return db
      .customSelect(
        '''
        WITH RECURSIVE here(id) AS (
          SELECT s.id FROM stops s JOIN photos p ON p.place_key = s.place_key WHERE p.id = ?1
          UNION
          SELECT s.merged_into FROM stops s JOIN here ON s.id = here.id
          WHERE s.deleted_at IS NOT NULL AND s.merged_into IS NOT NULL
        )
        SELECT t.* FROM trips t JOIN photos p ON p.id = ?1
        WHERE t.sharing = 'group' AND t.deleted_at IS NULL AND (
          t.id = p.trip_id OR (p.trip_id IS NULL AND EXISTS (
            SELECT 1 FROM stops s JOIN here ON s.id = here.id
            WHERE s.trip_id = t.id AND s.deleted_at IS NULL
          ))
        )
        ORDER BY t.start_date DESC, t.title
        ''',
        variables: [Variable.withString(photoId)],
        readsFrom: {db.trips, db.photos, db.stops},
      )
      .watch()
      .map((rows) => [for (final row in rows) db.trips.map(row.data)]);
});

/// What is happening to a photo right now.
enum PhotoSharingStep { sharing, removing }

/// Shares the user's photos to a trip and takes them back, one at a time.
/// The state is the photos on their way, by id, so a photo's page still says
/// so after leaving it and coming back.
final photoSharingProvider =
    NotifierProvider<PhotoSharingController, Map<String, PhotoSharingStep>>(PhotoSharingController.new);

class PhotoSharingController extends Notifier<Map<String, PhotoSharingStep>> {
  @override
  Map<String, PhotoSharingStep> build() => const {};

  /// The photo is on its way: a second tap does nothing.
  bool isBusy(String photoId) => state.containsKey(photoId);

  Future<AppResult<T>> _run<T>(String photoId, PhotoSharingStep step, Future<T> Function() work) async {
    state = {...state, photoId: step};
    try {
      return Success(await work());
    } on StateError catch (e, stack) {
      return Failure(e.message, stack);
    } catch (e, stack) {
      return Failure('$e', stack);
    } finally {
      state = {...state}..remove(photoId);
    }
  }

  /// Uploads the photo to the user's own Google Drive and shows it to
  /// everyone in [tripId]. Google may ask for access the first time.
  Future<AppResult<TripPhoto>> share({required String photoId, required String tripId, String? caption}) =>
      _run(photoId, PhotoSharingStep.sharing, () async {
        final name = ref.read(sharingProfileProvider).name?.trim();
        return ref.read(tripPhotoServiceProvider).shareLocalPhoto(
              tripId: tripId,
              localPhotoId: photoId,
              uploadedBy: ref.read(currentUserIdProvider),
              uploadedByName:
                  name == null || name.isEmpty ? null : clampText(name, TripPhotoService.maxUploadedByNameLength),
              stopId: await _stopOf(photoId, tripId),
              caption: caption,
            );
      });

  /// Takes a shared photo out of its trip, and out of the user's Google
  /// Drive when it's theirs.
  Future<AppResult<TripPhotoRemovalResult>> remove(TripPhoto photo) => _run(
        photo.id,
        PhotoSharingStep.removing,
        () => ref.read(tripPhotoServiceProvider).removeSharedPhoto(
              photo: photo,
              currentUserId: ref.read(currentUserIdProvider),
            ),
      );

  /// The stop of [tripId] the photo is of: its frame's, else its place's.
  Future<String?> _stopOf(String photoId, String tripId) async {
    final db = ref.read(databaseProvider);
    final photo = await (db.select(db.photos)..where((p) => p.id.equals(photoId))).getSingleOrNull();
    if (photo == null) return null;
    final frameId = photo.referenceImageId;
    final frame = frameId == null
        ? null
        : await (db.select(db.newReferenceImages)..where((f) => f.id.equals(frameId))).getSingleOrNull();
    final stops = await (db.select(db.stops)
          ..where((s) => s.tripId.equals(tripId))
          ..orderBy([(s) => OrderingTerm(expression: s.createdAt), (s) => OrderingTerm(expression: s.id)]))
        .get();
    return TripStopLookup(stops).stopFor(stopId: frame?.stopId, placeKey: photo.placeKey)?.id;
  }
}
