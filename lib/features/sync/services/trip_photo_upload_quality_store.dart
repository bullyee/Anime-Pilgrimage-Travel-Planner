import 'google_drive_frame_service.dart';
import 'trip_photo_upload_quality_store_io.dart'
    if (dart.library.js_interop) 'trip_photo_upload_quality_store_web.dart' as platform_store;

/// Parses a stored [TripPhotoUploadQuality] name, defaulting to
/// [TripPhotoUploadQuality.original] when unset or unrecognized.
TripPhotoUploadQuality parseTripPhotoUploadQuality(String? name) =>
    TripPhotoUploadQuality.values.firstWhere(
      (q) => q.name == name?.trim(),
      orElse: () => TripPhotoUploadQuality.original,
    );

/// Persists the user's chosen upload quality for shared trip photos.
abstract class TripPhotoUploadQualityStore {
  Future<TripPhotoUploadQuality> read();
  Future<void> write(TripPhotoUploadQuality quality);
}

/// In-memory store for tests and isolated environments.
class InMemoryTripPhotoUploadQualityStore implements TripPhotoUploadQualityStore {
  InMemoryTripPhotoUploadQualityStore([this.value = TripPhotoUploadQuality.original]);

  TripPhotoUploadQuality value;

  @override
  Future<TripPhotoUploadQuality> read() async => value;

  @override
  Future<void> write(TripPhotoUploadQuality quality) async => value = quality;
}

/// Creates the platform-appropriate persistent store (IO file or Web localStorage).
TripPhotoUploadQualityStore createDefaultTripPhotoUploadQualityStore() =>
    platform_store.createPlatformTripPhotoUploadQualityStore();
