import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/database.dart';
import '../../../core/services/thumbnail_cache_service.dart';
import '../../../core/utils/platform_media.dart';
import '../../sync/services/drive_cleanup_journal.dart';
import '../../sync/services/firestore_sync_v2_service.dart';
import '../../sync/services/google_drive_frame_service.dart';
import '../models/trip_photo.dart';
import 'trip_activity_log.dart';

/// Outcome of removing a shared trip photo via [TripPhotoService.removeSharedPhoto].
@immutable
class TripPhotoRemovalResult {
  /// Whether the backing file in the current user's Google Drive was deleted immediately.
  final bool driveFileDeleted;

  /// Whether deleting the Drive file failed (e.g. offline/auth) and was left in
  /// [DriveCleanupJournal] for background retry by [DriveCleanupRunner].
  final bool driveCleanupDeferred;

  const TripPhotoRemovalResult({
    required this.driveFileDeleted,
    required this.driveCleanupDeferred,
  });
}

/// Shares personal pilgrimage photos one at a time into a shared trip's
/// `tripsV2/{tripId}/photos` collection using the sharer's own Google Drive
/// (`drive.file`), and handles opt-out removal and trip-level cleanup.
class TripPhotoService {
  static const _guestUserId = 'guest_local_user';
  static const int maxCaptionLength = 500;
  static const int maxUploadedByNameLength = 100;
  static const int maxPlaceKeyLength = 200;
  static const Duration defaultCloudDeleteTimeout = Duration(seconds: 10);

  final AppDatabase _db;
  final FirestoreSyncV2Service _firestoreSync;
  final GoogleDriveFrameService _driveService;
  final DriveCleanupJournal? _cleanupJournal;
  final TripActivityLog _activityLog;
  final DriveFileReader _readFile;
  final Duration _cloudDeleteTimeout;
  final Map<String, Future<TripPhoto>> _inFlightShares = {};

  TripPhotoService({
    required AppDatabase db,
    required FirestoreSyncV2Service firestoreSync,
    required GoogleDriveFrameService driveService,
    DriveCleanupJournal? cleanupJournal,
    TripActivityLog? activityLog,
    DriveFileReader? readFile,
    Duration cloudDeleteTimeout = defaultCloudDeleteTimeout,
    Uuid? uuid,
  })  : _db = db,
        _firestoreSync = firestoreSync,
        _driveService = driveService,
        _cleanupJournal = cleanupJournal,
        _activityLog = activityLog ?? TripActivityLog(db, uuid),
        _readFile = readFile ?? _defaultReadFile,
        _cloudDeleteTimeout = cloudDeleteTimeout;

  static Future<Uint8List?> _defaultReadFile(String path) async {
    try {
      if (kIsWeb || isRemoteOrMemoryUri(path)) {
        return await readMediaBytes(path);
      }
      final file = File(path);
      if (!await file.exists()) return null;
      return await file.readAsBytes();
    } catch (_) {
      return null;
    }
  }

  /// Shares [localPhotoId] into shared trip [tripId] via the uploader's Google Drive.
  ///
  /// Validates account, trip state, photo existence, and optional [stopId]/[dayId]
  /// scope before touching Google Drive. If Firestore persistence fails after
  /// uploading, the newly uploaded Drive file is deleted so nothing is orphaned.
  Future<TripPhoto> shareLocalPhoto({
    required String tripId,
    required String localPhotoId,
    required String uploadedBy,
    String? uploadedByName,
    String? stopId,
    String? dayId,
    String? caption,
    TripPhotoUploadQuality? quality,
    bool interactive = true,
  }) {
    final existing = _inFlightShares[localPhotoId];
    if (existing != null) return existing;
    final future = _shareLocalPhotoImpl(
      tripId: tripId,
      localPhotoId: localPhotoId,
      uploadedBy: uploadedBy,
      uploadedByName: uploadedByName,
      stopId: stopId,
      dayId: dayId,
      caption: caption,
      quality: quality,
      interactive: interactive,
    );
    _inFlightShares[localPhotoId] = future;
    return future.whenComplete(() {
      if (identical(_inFlightShares[localPhotoId], future)) {
        _inFlightShares.remove(localPhotoId);
      }
    });
  }

  Future<TripPhoto> _shareLocalPhotoImpl({
    required String tripId,
    required String localPhotoId,
    required String uploadedBy,
    String? uploadedByName,
    String? stopId,
    String? dayId,
    String? caption,
    TripPhotoUploadQuality? quality,
    bool interactive = true,
  }) async {
    if (uploadedBy.trim().isEmpty || uploadedBy == _guestUserId) {
      throw StateError('Sign in with Google to share photos to a trip.');
    }

    final trip = await (_db.select(_db.trips)..where((t) => t.id.equals(tripId))).getSingleOrNull();
    if (trip == null || trip.deletedAt != null) {
      throw StateError('Trip not found or deleted: $tripId');
    }
    if (trip.sharing != 'group') {
      throw StateError('Only shared group trips can receive shared photos.');
    }

    final localPhoto = await (_db.select(_db.photos)..where((p) => p.id.equals(localPhotoId))).getSingleOrNull();
    if (localPhoto == null) {
      throw StateError('Photo not found: $localPhotoId');
    }

    if (stopId != null) {
      final stop = await (_db.select(_db.stops)
            ..where((s) => s.id.equals(stopId) & s.tripId.equals(tripId) & s.deletedAt.isNull()))
          .getSingleOrNull();
      if (stop == null) {
        throw StateError('Stop not found in trip $tripId: $stopId');
      }
    }

    if (dayId != null) {
      final day = await (_db.select(_db.tripDays)
            ..where((d) => d.id.equals(dayId) & d.tripId.equals(tripId) & d.deletedAt.isNull()))
          .getSingleOrNull();
      if (day == null) {
        throw StateError('Day not found in trip $tripId: $dayId');
      }
    }

    final trimmedCaption = caption?.trim();
    final effectiveCaption = (trimmedCaption == null || trimmedCaption.isEmpty) ? null : trimmedCaption;
    if (effectiveCaption != null && effectiveCaption.length > maxCaptionLength) {
      throw ArgumentError.value(effectiveCaption, 'caption', 'Caption exceeds $maxCaptionLength UTF-16 code units.');
    }
    if (uploadedByName != null && uploadedByName.length > maxUploadedByNameLength) {
      throw ArgumentError.value(
        uploadedByName,
        'uploadedByName',
        'Uploader name exceeds $maxUploadedByNameLength UTF-16 code units.',
      );
    }
    if (localPhoto.placeKey.length > maxPlaceKeyLength) {
      throw ArgumentError.value(
        localPhoto.placeKey,
        'placeKey',
        'placeKey exceeds $maxPlaceKeyLength UTF-16 code units.',
      );
    }

    final place = await (_db.select(_db.places)..where((p) => p.placeKey.equals(localPhoto.placeKey))).getSingleOrNull();

    // Idempotent re-share when the same local photo already has a Drive upload for this trip.
    if (localPhoto.isShared) {
      if (localPhoto.tripId != tripId) {
        throw StateError('This photo is already shared to another trip.');
      }
      if (localPhoto.remoteUrl != null) {
        final existingFileId = ThumbnailCacheService.extractGoogleDriveFileId(localPhoto.remoteUrl!);
        if (existingFileId != null && existingFileId.isNotEmpty) {
          final photo = TripPhoto.create(
            id: localPhoto.id,
            tripId: tripId,
            placeKey: localPhoto.placeKey,
            stopId: stopId,
            dayId: dayId,
            driveFileId: existingFileId,
            url: TripPhoto.downloadUrlForFileId(existingFileId),
            caption: effectiveCaption,
            uploadedBy: uploadedBy,
            uploadedByName: uploadedByName,
            takenAt: localPhoto.takenAt,
            createdAt: localPhoto.createdAt,
            updatedAt: DateTime.now(),
          );
          await _firestoreSync.recordTripPhoto(photo);
          await _cleanupJournal?.recordPhotoFile(existingFileId, tripId);
          return photo;
        }
      }
    }
    if (localPhoto.tripId != null && localPhoto.tripId != tripId) {
      throw StateError('This photo belongs to another trip and cannot be shared here.');
    }

    final bytes = await _readFile(localPhoto.localPath);
    if (bytes == null || bytes.isEmpty) {
      throw const GoogleDriveUploadException('Could not read the selected photo file.');
    }

    final uploaded = await _driveService.uploadTripPhotoBytes(
      rawBytes: bytes,
      photoId: localPhoto.id,
      tripId: tripId,
      tripTitle: trip.title,
      stopId: stopId,
      quality: quality,
      interactive: interactive,
    );

    final now = DateTime.now();
    final photo = TripPhoto.create(
      id: localPhoto.id,
      tripId: tripId,
      placeKey: localPhoto.placeKey,
      stopId: stopId,
      dayId: dayId,
      driveFileId: uploaded.fileId,
      url: uploaded.downloadUrl,
      caption: effectiveCaption,
      uploadedBy: uploadedBy,
      uploadedByName: uploadedByName,
      takenAt: localPhoto.takenAt,
      createdAt: localPhoto.createdAt,
      updatedAt: now,
    );

    try {
      await _firestoreSync.recordTripPhoto(photo);
    } catch (_) {
      var deleted = false;
      try {
        final outcome = await _driveService.deleteDriveFile(uploaded.fileId, interactive: false);
        deleted = outcome == DriveDeleteOutcome.deleted || outcome == DriveDeleteOutcome.notFound;
      } catch (_) {}
      if (!deleted) {
        await _cleanupJournal?.recordPhotoFile(uploaded.fileId, tripId);
      }
      rethrow;
    }

    await (_db.update(_db.photos)..where((p) => p.id.equals(localPhoto.id))).write(
      PhotosCompanion(
        tripId: Value(tripId),
        isShared: const Value(true),
        remoteUrl: Value(uploaded.downloadUrl),
      ),
    );

    await _cleanupJournal?.recordPhotoFile(uploaded.fileId, tripId);

    final placeName = place?.name.trim();
    final summary = (placeName != null && placeName.isNotEmpty)
        ? 'shared a photo at $placeName'
        : 'shared a photo';
    await _activityLog.record(
      tripId: tripId,
      actorId: uploadedBy,
      action: TripActivityAction.sharePhoto,
      entityType: 'photo',
      entityId: photo.id,
      summary: summary,
      at: now,
    );

    return photo;
  }

  /// Removes a shared photo from Firestore and resets matching local photo state.
  ///
  /// When [currentUserId] is the sharer, also deletes the Drive file (or leaves
  /// it in [DriveCleanupJournal] for background retry on transient failure).
  /// When [currentUserId] is the trip owner removing another member's photo,
  /// deletes only the Firestore row (cannot delete another user's Drive file).
  Future<TripPhotoRemovalResult> removeSharedPhoto({
    required TripPhoto photo,
    required String currentUserId,
    bool interactive = false,
  }) async {
    final trip = await (_db.select(_db.trips)..where((t) => t.id.equals(photo.tripId))).getSingleOrNull();
    final isSharer = photo.uploadedBy == currentUserId;
    final isOwner = trip != null && trip.ownerId == currentUserId;
    if (!isSharer && !isOwner) {
      throw StateError('Only the sharer or trip owner can remove this shared photo.');
    }

    var timedOut = false;
    try {
      await _firestoreSync
          .deleteTripPhoto(tripId: photo.tripId, photoId: photo.id)
          .timeout(_cloudDeleteTimeout);
    } on TimeoutException {
      // Firestore keeps the offline delete queued and sends it once online.
      // Clear local state and defer Drive deletion via cleanup journal so the
      // photo is not left publicly accessible with no retry path.
      debugPrint('[TripPhotoService] Firestore delete timed out for ${photo.id}; deferring Drive cleanup');
      timedOut = true;
    }

    await (_db.update(_db.photos)
          ..where((p) =>
              (p.id.equals(photo.id) | p.remoteUrl.equals(photo.url)) &
              p.tripId.equals(photo.tripId) &
              p.isShared.equals(true)))
        .write(const PhotosCompanion(isShared: Value(false), remoteUrl: Value(null)));

    var driveDeleted = false;
    var driveDeferred = false;

    if (isSharer && photo.driveFileId.isNotEmpty) {
      if (timedOut) {
        await _cleanupJournal?.recordPhotoFile(photo.driveFileId, photo.tripId);
        driveDeferred = true;
      } else {
        try {
          final outcome = await _driveService.deleteDriveFile(photo.driveFileId, interactive: interactive);
          driveDeleted = outcome == DriveDeleteOutcome.deleted;
          await _cleanupJournal?.forget([photo.driveFileId]);
        } catch (e) {
          debugPrint('[TripPhotoService] Deferred Drive cleanup for ${photo.driveFileId}: $e');
          await _cleanupJournal?.recordPhotoFile(photo.driveFileId, photo.tripId);
          driveDeferred = true;
        }
      }
    }

    await _activityLog.record(
      tripId: photo.tripId,
      actorId: currentUserId,
      action: TripActivityAction.removePhoto,
      entityType: 'photo',
      entityId: photo.id,
      summary: 'removed a shared photo',
    );

    return TripPhotoRemovalResult(
      driveFileDeleted: driveDeleted,
      driveCleanupDeferred: driveDeferred,
    );
  }

  /// Removes all shared photo rows for [tripId] from Firestore and resets any
  /// matching local shared flags while preserving local photo files.
  Future<int> deleteAllPhotosForTrip(String tripId) async {
    final count = await _firestoreSync.deleteAllTripPhotos(tripId);
    await (_db.update(_db.photos)..where((p) => p.tripId.equals(tripId) & p.isShared.equals(true))).write(
      const PhotosCompanion(
        isShared: Value(false),
        remoteUrl: Value(null),
      ),
    );
    return count;
  }
}
