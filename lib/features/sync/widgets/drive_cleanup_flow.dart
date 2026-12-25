import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/database_provider.dart';
import '../../auth/providers/auth_provider.dart' show AuthCancelledException;
import '../providers/drive_cleanup_providers.dart';
import '../services/drive_frame_cleanup.dart';
import '../services/frame_transfer_queue.dart';

/// Where the upload dialogs say the files can be removed again.
const driveRemovalHint =
    'The files stay in your Google Drive until you remove them: in the trip\'s Members tab '
    '(Remove my frames from Google Drive) or in Settings. Deleting, unsharing or leaving the trip '
    'removes them too.';

/// Formats [result] for the snack bar shown after a Drive frame cleanup.
String formatDriveCleanupResult(DriveCleanupResult result, AppLocalizations l10n) {
  final parts = <String>[
    result.deleted == 0
        ? l10n.driveCleanupNothingLeft
        : l10n.driveCleanupRemovedItems(result.deleted),
    if (result.framesReset > 0) l10n.driveCleanupFramesReset(result.framesReset),
    if (result.keptInUse > 0) l10n.driveCleanupKeptInUse(result.keptInUse),
  ];
  return parts.join(' ');
}

/// Asks, then deletes the frames this user put on Google Drive for [trip]
/// and sets them back to "only on this phone". Shows progress, then the outcome.
Future<void> confirmAndRemoveTripFrames(BuildContext context, WidgetRef ref, Trip trip) async {
  final go = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      return AlertDialog(
        title: Text(l10n.driveRemoveTripTitle),
        content: Text(l10n.driveRemoveTripBody(trip.title)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.driveRemoveButton)),
        ],
      );
    },
  );
  if (go != true || !context.mounted) return;
  await _run(
    context,
    ref,
    cancelUploads: () => ref.read(frameTransferQueueProvider.notifier).cancelUploads(tripId: trip.id),
    remove: (cleanup, db) => cleanup.removeTripFramesFromDrive(db, trip.id, interactive: true),
    undoPending: (cleanup) => cleanup.journal.removePendingTrip(trip.id),
  );
}

/// Asks, then deletes everything Trip Planner put on this user's Google
/// Drive (every shared frame, the trip folders and the app's folder) and sets
/// those frames back to "only on this phone". Shows progress, then the outcome.
/// For Settings.
Future<void> confirmAndRemoveAllSharedFrames(BuildContext context, WidgetRef ref) async {
  final go = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      return AlertDialog(
        title: Text(l10n.driveRemoveAllTitle),
        content: Text(l10n.driveRemoveAllBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.driveRemoveAllButton)),
        ],
      );
    },
  );
  if (go != true || !context.mounted) return;
  await _run(
    context,
    ref,
    cancelUploads: () => ref.read(frameTransferQueueProvider.notifier).cancelUploads(),
    remove: (cleanup, db) => cleanup.removeAllSharedFramesFromDrive(db, interactive: true),
    undoPending: (cleanup) => cleanup.journal.setPendingAll(false),
  );
}

Future<void> _run(
  BuildContext context,
  WidgetRef ref, {
  required Future<void> Function() cancelUploads,
  required Future<DriveCleanupResult> Function(DriveFrameCleanup cleanup, AppDatabase db) remove,
  required Future<void> Function(DriveFrameCleanup cleanup) undoPending,
}) async {
  final l10n = context.l10n;
  final navigator = Navigator.of(context, rootNavigator: true);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final cleanup = ref.read(driveFrameCleanupProvider);
  final db = ref.read(databaseProvider);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    useRootNavigator: true,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3)),
            const SizedBox(width: 16),
            Expanded(child: Text(l10n.driveRemovingProgress)),
          ],
        ),
      ),
    ),
  );
  String message;
  try {
    // An upload still running would put files back; let it stop first.
    await cancelUploads();
    message = formatDriveCleanupResult(await remove(cleanup, db), l10n);
  } on AuthCancelledException {
    await undoPending(cleanup);
    message = l10n.driveRemoveSignInCancelled;
  } catch (e) {
    message = l10n.driveRemoveFailed('$e');
  }
  navigator.pop();
  messenger?.showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 6)));
}
