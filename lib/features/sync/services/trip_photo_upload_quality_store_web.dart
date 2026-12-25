import 'package:web/web.dart' as web;

import 'google_drive_frame_service.dart';
import 'trip_photo_upload_quality_store.dart';

const _tripPhotoQualityStorageKey = 'trip_planner_trip_photo_upload_quality';

/// Stores the shared trip photo upload quality in browser `localStorage`,
/// falling back to an in-memory value when storage access is blocked
/// (e.g. private browsing tabs).
class WebTripPhotoUploadQualityStore implements TripPhotoUploadQualityStore {
  TripPhotoUploadQuality _fallback = TripPhotoUploadQuality.original;

  @override
  Future<TripPhotoUploadQuality> read() async {
    try {
      final saved = web.window.localStorage.getItem(_tripPhotoQualityStorageKey);
      if (saved == null) return _fallback;
      final parsed = parseTripPhotoUploadQuality(saved);
      _fallback = parsed;
      return parsed;
    } catch (_) {
      return _fallback;
    }
  }

  @override
  Future<void> write(TripPhotoUploadQuality quality) async {
    _fallback = quality;
    try {
      web.window.localStorage.setItem(_tripPhotoQualityStorageKey, quality.name);
    } catch (_) {
      // Ignore storage quota / private-browsing exceptions; in-memory state stays updated.
    }
  }
}

TripPhotoUploadQualityStore createPlatformTripPhotoUploadQualityStore() =>
    WebTripPhotoUploadQualityStore();
