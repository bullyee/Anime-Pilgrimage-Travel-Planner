import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/database_provider.dart';
import '../../../core/utils/archive_isolate.dart';
import '../../../core/utils/platform_media.dart';
import '../../auth/providers/auth_provider.dart';
import '../../library/providers/place_providers.dart' show placeRepositoryProvider;
import '../../library/widgets/library_backup_flow.dart';
import '../../sharing/providers/group_sharing_providers.dart' show canEditTripProvider, guestUserId;
import '../../sync/providers/drive_cleanup_providers.dart';
import '../../sync/providers/frame_transfer_providers.dart';
import '../../sync/services/frame_transfer_jobs.dart';
import '../../sync/services/frame_transfer_queue.dart';
import '../../sync/services/google_drive_frame_service.dart';
import '../../sync/widgets/drive_upload_quality_picker.dart';
import '../services/trip_frames_pack_service.dart';

export '../../sync/providers/frame_transfer_providers.dart'
    show googleDriveFrameServiceProvider, tripFramesPackServiceProvider;
export '../../sync/services/frame_transfer_jobs.dart' show driveSyncSummaryText, tripFramesImportSummaryText;

/// Says that a transfer went to the background, where the user can see it.
void _tellQueued(BuildContext context, String text) {
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(text)));
}

/// A frames pack problem in the UI language; other archive errors as they are.
String _packErrorText(AppLocalizations l10n, BackupFormatException e) {
  if (e is! FramesPackFormatException) return e.message;
  return switch (e.problem) {
    FramesPackProblem.listMissing => l10n.framesPackErrorListMissing,
    FramesPackProblem.listUnreadable => l10n.framesPackErrorListUnreadable,
    FramesPackProblem.tripGone => l10n.framesPackErrorTripGone,
    FramesPackProblem.notAPack => l10n.framesPackErrorNotAPack,
    FramesPackProblem.newerVersion => l10n.framesPackErrorNewerVersion,
    FramesPackProblem.invalid => l10n.framesPackErrorInvalid,
  };
}

/// Members tab → Share local frames: exports only the local-only stop frames in [trip]
/// into a `.pilgrimage-frames` file and hands it to the system share sheet.
Future<void> shareTripLocalFrames(BuildContext context, WidgetRef ref, Trip trip) async {
  final l10n = context.l10n;
  if (kIsWeb) {
    await tellArchiveMessage(context, l10n.framesPackNotOnWebTitle, l10n.framesPackShareNotOnWeb);
    return;
  }
  final svc = ref.read(tripFramesPackServiceProvider);
  final db = ref.read(databaseProvider);
  final TripFramesPackContents contents;
  try {
    contents = await svc.describeExport(db, trip.id);
  } on BackupFormatException catch (e) {
    if (context.mounted) await tellArchiveMessage(context, l10n.framesPackCantPrepare, _packErrorText(l10n, e));
    return;
  }
  if (!context.mounted) return;
  if (contents.frames == 0) {
    await tellArchiveMessage(context, l10n.framesPackNoLocalTitle, l10n.framesPackAllLinked(trip.title));
    return;
  }

  final go = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.framesPackShareLocal),
      content: Text(
        l10n.framesPackShareBody(
          l10n.framesPackFrames(contents.frames),
          l10n.framesPackStops(contents.stops),
          formatBytes(contents.bytes),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.commonCancel)),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.framesPackExportShare)),
      ],
    ),
  );
  if (go != true || !context.mounted) return;

  final dir = await ref.read(backupFolderProvider)();
  for (final old in dir.listSync().whereType<File>()) {
    try {
      old.deleteSync();
    } catch (_) {}
  }
  final slug = _safeFileSlug(trip.title);
  final name = '$slug-frames.${TripFramesPackService.fileExtension}';
  if (!context.mounted) return;
  final file = await runArchiveWithProgress<File>(
    context,
    title: l10n.framesPackPacking,
    failure: l10n.framesPackExportFailed,
    run: (onProgress, cancel) => svc.exportFramesPack(
      db,
      tripId: trip.id,
      targetPath: p.join(dir.path, name),
      onProgress: onProgress,
      cancel: cancel,
    ),
  );
  if (file == null) return;
  await ref.read(shareBackupFileProvider)(file.path);
}

/// Members tab → Import local frames: picks a `.pilgrimage-frames` file and attaches
/// its frames to matching stops of [trip].
Future<void> importTripLocalFrames(BuildContext context, WidgetRef ref, Trip trip) async {
  final l10n = context.l10n;
  if (kIsWeb) {
    await tellArchiveMessage(context, l10n.framesPackNotOnWebTitle, l10n.framesPackImportNotOnWeb);
    return;
  }
  final svc = ref.read(tripFramesPackServiceProvider);
  final path = await ref.read(pickBackupFileProvider)();
  if (path == null || !context.mounted) return;
  final TripFramesPackContents contents;
  try {
    contents = await svc.readContents(File(path));
  } on BackupFormatException catch (e) {
    if (context.mounted) await tellArchiveMessage(context, l10n.framesPackCantRead, _packErrorText(l10n, e));
    return;
  }
  if (!context.mounted) return;

  final otherTrip = contents.tripId.isNotEmpty && contents.tripId != trip.id;
  final when = contents.exportedAt;
  final go = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.framesPackImportTitle),
      content: Text(
        [
          when == null
              ? l10n.framesPackImportFrom(
                  contents.tripTitle, l10n.framesPackFrames(contents.frames), l10n.framesPackStops(contents.stops))
              : l10n.framesPackImportFromDated(
                  DateFormat.yMMMEd(context.dateLocale).format(when),
                  contents.tripTitle,
                  l10n.framesPackFrames(contents.frames),
                  l10n.framesPackStops(contents.stops),
                ),
          if (otherTrip) l10n.framesPackImportOtherTrip(trip.title),
          l10n.framesPackImportKeeps,
        ].join('\n\n'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.commonCancel)),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.framesPackImport)),
      ],
    ),
  );
  if (go != true || !context.mounted) return;

  final db = ref.read(databaseProvider);
  ref.read(frameTransferQueueProvider.notifier).enqueue(
        framesPackImportJob(db: db, packs: svc, trip: trip, zip: File(path)),
      );
  _tellQueued(context, l10n.framesPackImporting(contents.frames));
}

/// Uploads all local-only frames on [trip] through the signed-in user's Google
/// Drive (`drive.file`) in the background: writes back `remoteUrl` and marks
/// stops dirty for Firestore sync. The Drive token is fetched here, while the
/// screen is up, so the background run never has to show Google's sign-in.
///
/// [confirm] false skips the explanation (Resume after an interrupted run).
Future<void> syncTripLocalFramesViaDrive(BuildContext context, WidgetRef ref, Trip trip, {bool confirm = true}) async {
  final l10n = context.l10n;
  final canEdit = ref.read(canEditTripProvider(trip.id));
  if (!canUploadTripFramesToDrive(trip, canEdit: canEdit)) {
    await tellArchiveMessage(context, l10n.framesPackCannotSyncTitle, l10n.framesPackCannotSync);
    return;
  }
  if (ref.read(currentUserIdProvider) == guestUserId) {
    await tellArchiveMessage(context, l10n.framesPackSignInTitle, l10n.framesPackSignInToSync);
    return;
  }
  if (ref.read(frameTransferQueueProvider).jobFor(trip.id, TransferKind.driveUpload) != null) {
    _tellQueued(context, l10n.framesPackAlreadyUploading(trip.title));
    return;
  }
  final db = ref.read(databaseProvider);
  final svc = ref.read(googleDriveFrameServiceProvider);
  final relinked = await _resetGoneLinks(context, ref, db, trip);
  if (!context.mounted) return;
  final count = await svc.countTripLocalFrames(db, trip.id);
  if (!context.mounted) return;
  if (count == 0) {
    await tellArchiveMessage(context, l10n.framesPackAllSyncedTitle, l10n.framesPackAllLinked(trip.title));
    return;
  }

  if (confirm) {
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.framesPackSyncTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                [
                  [
                    if (relinked > 0) l10n.framesPackRelinked(relinked),
                    l10n.framesPackSyncBody(count, trip.title, GoogleDriveFrameService.appFolderName),
                  ].join(' '),
                  l10n.framesPackLinkPrivacy,
                  l10n.framesPackDriveRemovalHint,
                  l10n.framesPackSyncBackground,
                ].join('\n\n'),
              ),
              const SizedBox(height: 12),
              Text(l10n.framesPackUploadQuality, style: Theme.of(context).textTheme.titleSmall),
              const DriveUploadQualityOptions(),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.framesPackUploadSync)),
        ],
      ),
    );
    if (go != true || !context.mounted) return;
  }

  // Google's consent (if any) has to happen now, with the app on screen.
  try {
    await svc.prepareToken();
  } on AuthCancelledException {
    return;
  } catch (e) {
    if (context.mounted) await tellArchiveMessage(context, l10n.framesPackDriveConnectFailed, '$e');
    return;
  }
  if (!context.mounted) return;
  ref.read(frameTransferQueueProvider.notifier).enqueue(
        driveUploadJob(db: db, drive: svc, trip: trip, canEdit: canEdit),
      );
  _tellQueued(context, l10n.framesPackUploading(count));
}

/// Before an upload: frames of [trip] whose Drive link is gone (the file was
/// deleted in Drive) but whose image is on this phone go back to local-only,
/// so they are uploaded again. Shows a progress dialog while links are
/// checked; returns how many frames were reset.
Future<int> _resetGoneLinks(BuildContext context, WidgetRef ref, AppDatabase db, Trip trip) async {
  final cleanup = ref.read(driveFrameCleanupProvider);
  final Set<String> ids;
  try {
    ids = await cleanup.linksToCheck(db, trip.id);
  } catch (e) {
    // Never in the way of the upload itself.
    debugPrint('[DriveFrameCleanup] could not list links to check: $e');
    return 0;
  }
  if (ids.isEmpty || !context.mounted) return 0;
  final l10n = context.l10n;
  final progress = ValueNotifier<int>(0);
  final navigator = Navigator.of(context, rootNavigator: true);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text(l10n.framesPackCheckingLinks),
        content: ValueListenableBuilder<int>(
          valueListenable: progress,
          builder: (context, done, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinearProgressIndicator(value: ids.isEmpty ? null : done / ids.length),
              const SizedBox(height: 12),
              Text(l10n.framesPackCheckedLinks(done, ids.length)),
            ],
          ),
        ),
      ),
    ),
  );
  try {
    return await cleanup.resetGoneLinks(db, ids, onProgress: (done, _) => progress.value = done);
  } catch (_) {
    return 0;
  } finally {
    navigator.pop();
  }
}

/// Members tab → Download frames for offline: brings every linked frame of
/// [trip] that isn't on this phone into the cache, in the background.
Future<void> downloadTripFramesForOffline(BuildContext context, WidgetRef ref, Trip trip) async {
  final l10n = context.l10n;
  final queue = ref.read(frameTransferQueueProvider.notifier);
  if (ref.read(frameTransferQueueProvider).jobFor(trip.id, TransferKind.download) != null) {
    _tellQueued(context, l10n.framesPackAlreadyDownloading(trip.title));
    return;
  }
  final db = ref.read(databaseProvider);
  final downloader = ref.read(tripFrameDownloaderProvider);
  final urls = await downloader.pendingUrls(db, trip.id);
  if (!context.mounted) return;
  if (urls.isEmpty) {
    _tellQueued(context, l10n.framesPackAllOnPhone(trip.title));
    return;
  }
  queue.enqueue(frameDownloadJob(db: db, downloader: downloader, tripId: trip.id, tripTitle: trip.title));
  _tellQueued(context, l10n.framesPackDownloading(urls.length));
}

Future<List<String>> _stagePickedFrames(List<XFile> picked) async {
  if (kIsWeb) {
    return [for (final file in picked) await encodePickedMediaAsDataUrl(file)];
  }
  final docsDir = await getApplicationDocumentsDirectory();
  final refDir = Directory(p.join(docsDir.path, 'reference_images'));
  if (!await refDir.exists()) await refDir.create(recursive: true);
  const uuid = Uuid();
  final paths = <String>[];
  for (final file in picked) {
    final ext = p.extension(file.path).isEmpty ? '.jpg' : p.extension(file.path);
    final targetPath = p.join(refDir.path, 'ref_${uuid.v4()}$ext');
    await File(file.path).copy(targetPath);
    paths.add(targetPath);
  }
  return paths;
}

Future<void> _deleteStagedFrame(String path) async {
  if (kIsWeb || isRemoteOrMemoryUri(path)) return;
  try {
    await File(path).delete();
  } catch (_) {}
}

/// Picks gallery photos and stores copies locally on [stopId] without uploading
/// to the cloud. Returns how many frames were added.
Future<int> addLocalStopFrames(BuildContext context, WidgetRef ref, {required String stopId}) async {
  final picked = await ImagePicker().pickMultiImage();
  if (picked.isEmpty) return 0;
  final repo = ref.read(placeRepositoryProvider);
  final staged = await _stagePickedFrames(picked);

  var count = 0;
  for (final targetPath in staged) {
    try {
      await repo.addReferenceImage(stopId: stopId, localPath: targetPath, source: 'You');
    } catch (_) {
      for (final remaining in staged.skip(count)) {
        await _deleteStagedFrame(remaining);
      }
      rethrow;
    }
    count++;
  }
  return count;
}

/// Picks gallery photos and uploads them to the user's Google Drive in the
/// background, attaching synced frames onto [stopId] of a shared trip.
/// Returns how many photos were queued (0 if cancelled).
Future<int> uploadStopGalleryFramesViaDrive(
  BuildContext context,
  WidgetRef ref, {
  required Trip trip,
  required String stopId,
}) async {
  final l10n = context.l10n;
  final canEdit = ref.read(canEditTripProvider(trip.id));
  if (!canUploadTripFramesToDrive(trip, canEdit: canEdit)) {
    await tellArchiveMessage(context, l10n.framesPackCannotUploadTitle, l10n.framesPackCannotUpload);
    return 0;
  }
  if (ref.read(currentUserIdProvider) == guestUserId) {
    await tellArchiveMessage(context, l10n.framesPackSignInTitle, l10n.framesPackSignInToUpload);
    return 0;
  }
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.framesPackUploadTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                l10n.framesPackUploadBody(GoogleDriveFrameService.appFolderName),
                l10n.framesPackLinkPrivacyShort,
                l10n.framesPackDriveRemovalHint,
              ].join('\n\n'),
            ),
            const SizedBox(height: 12),
            Text(l10n.framesPackUploadQuality, style: Theme.of(context).textTheme.titleSmall),
            const DriveUploadQualityOptions(),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.commonCancel)),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.framesPackChoosePhotos)),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return 0;

  final picked = await ImagePicker().pickMultiImage();
  if (picked.isEmpty || !context.mounted) return 0;

  final db = ref.read(databaseProvider);
  final svc = ref.read(googleDriveFrameServiceProvider);
  try {
    await svc.prepareToken();
  } on AuthCancelledException {
    return 0;
  } catch (e) {
    if (context.mounted) await tellArchiveMessage(context, l10n.framesPackDriveConnectFailed, '$e');
    return 0;
  }

  final paths = await _stagePickedFrames(picked);
  if (!context.mounted) {
    for (final path in paths) {
      await _deleteStagedFrame(path);
    }
    return 0;
  }
  ref.read(frameTransferQueueProvider.notifier).enqueue(
        stopUploadJob(db: db, drive: svc, trip: trip, canEdit: canEdit, stopId: stopId, localPaths: paths),
      );
  return paths.length;
}

String _safeFileSlug(String raw) {
  final cleaned = raw.trim().replaceAll(RegExp(r'[^a-zA-Z0-9_-]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
  return cleaned.isEmpty ? 'trip' : cleaned.toLowerCase();
}
