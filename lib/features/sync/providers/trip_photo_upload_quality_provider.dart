import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/google_drive_frame_service.dart';
import '../services/trip_photo_upload_quality_store.dart';

final tripPhotoUploadQualityStoreProvider = Provider<TripPhotoUploadQualityStore>(
  (ref) => createDefaultTripPhotoUploadQualityStore(),
);

/// The upload quality the user chose for photos shared to trips via Google
/// Drive ([TripPhotoUploadQuality.original] by default; downscaling is opt-in).
final tripPhotoUploadQualityProvider =
    NotifierProvider<TripPhotoUploadQualityNotifier, TripPhotoUploadQuality>(
  TripPhotoUploadQualityNotifier.new,
);

class TripPhotoUploadQualityNotifier extends Notifier<TripPhotoUploadQuality> {
  late Future<void> _loaded;
  bool _chosenHere = false;

  @override
  TripPhotoUploadQuality build() {
    final store = ref.watch(tripPhotoUploadQualityStoreProvider);
    _chosenHere = false;
    _loaded = store.read().then((saved) {
      if (!_chosenHere) state = saved;
    }, onError: (Object _) {});
    return TripPhotoUploadQuality.original;
  }

  /// Returns the saved choice once the initial read has completed.
  Future<TripPhotoUploadQuality> current() async {
    await _loaded;
    return state;
  }

  /// Updates the active upload quality and persists it for future uploads.
  Future<void> choose(TripPhotoUploadQuality quality) async {
    _chosenHere = true;
    state = quality;
    try {
      await ref.read(tripPhotoUploadQualityStoreProvider).write(quality);
    } catch (e) {
      debugPrint('[TripPhotoUploadQuality] could not save the choice: $e');
    }
  }
}
