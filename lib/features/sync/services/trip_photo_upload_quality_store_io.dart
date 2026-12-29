import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'google_drive_frame_service.dart';
import 'trip_photo_upload_quality_store.dart';

/// Persists the user's shared trip photo upload quality in the app's support
/// folder. Defaults to [TripPhotoUploadQuality.original] on missing or unreadable data.
class FileTripPhotoUploadQualityStore implements TripPhotoUploadQualityStore {
  FileTripPhotoUploadQualityStore({Future<Directory> Function()? directory})
      : _directory = directory ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _directory;

  Future<File> _file() async =>
      File(p.join((await _directory()).path, 'trip_photo_upload_quality.txt'));

  @override
  Future<TripPhotoUploadQuality> read() async {
    try {
      final f = await _file();
      if (!await f.exists()) return TripPhotoUploadQuality.original;
      return parseTripPhotoUploadQuality(await f.readAsString());
    } catch (_) {
      return TripPhotoUploadQuality.original;
    }
  }

  @override
  Future<void> write(TripPhotoUploadQuality quality) async {
    final f = await _file();
    await f.parent.create(recursive: true);
    await f.writeAsString(quality.name, flush: true);
  }
}

TripPhotoUploadQualityStore createPlatformTripPhotoUploadQualityStore() =>
    FileTripPhotoUploadQualityStore();
