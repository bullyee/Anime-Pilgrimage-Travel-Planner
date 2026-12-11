import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/database_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../sync/providers/drive_cleanup_providers.dart';
import '../../sync/providers/frame_transfer_providers.dart';
import '../../sync/providers/sync_v2_providers.dart';
import '../models/trip_photo.dart';
import '../services/trip_photo_service.dart';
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
