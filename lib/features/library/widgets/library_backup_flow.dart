import 'dart:async';
import 'dart:io';

import 'package:file_selector/file_selector.dart' as fs;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/providers/database_provider.dart';
import '../services/library_backup_service.dart';

final libraryBackupServiceProvider = Provider<LibraryBackupService>((ref) => const LibraryBackupService());

/// Lets the user pick a backup file; null when they back out.
final pickBackupFileProvider = Provider<Future<String?> Function()>((ref) => () async {
      final file = await fs.openFile();
      return file?.path;
    });

/// Hands a finished backup to the system share sheet (Drive, Files, another app).
final shareBackupFileProvider = Provider<Future<void> Function(String path)>((ref) => (path) async {
      await SharePlus.instance.share(ShareParams(
        files: [XFile(path, mimeType: 'application/zip')],
        subject: 'Pilgrimage backup',
      ));
    });

/// Where a backup is written before it's shared.
final backupFolderProvider = Provider<Future<Directory> Function()>((ref) => () async {
      final dir = Directory(p.join((await getTemporaryDirectory()).path, 'backups'));
      await dir.create(recursive: true);
      return dir;
    });

/// Settings → Back up to a file: confirm, write the file with progress, then share it.
Future<void> backUpLibrary(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  if (kIsWeb) {
    await tellArchiveMessage(
      context,
      l10n.backupWebUnavailableTitle,
      l10n.backupWebBackupBody,
    );
    return;
  }
  final svc = ref.read(libraryBackupServiceProvider);
  final db = ref.read(databaseProvider);
  final contents = await svc.describeExport(db);
  if (!context.mounted) return;
  final go = await showDialog<bool>(
    context: context,
    builder: (context) {
      final dL10n = context.l10n;
      return AlertDialog(
        title: Text(dL10n.settingsBackupTitle),
        content: Text(
          dL10n.backupConfirmBody(
            describeContents(contents, l10n: dL10n),
            formatBytes(contents.bytes, l10n: dL10n),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(dL10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(dL10n.backupConfirmButton)),
        ],
      );
    },
  );
  if (go != true || !context.mounted) return;

  final dir = await ref.read(backupFolderProvider)();
  // An earlier backup has been shared by now, so its copy here can go.
  for (final old in dir.listSync().whereType<File>()) {
    try {
      old.deleteSync();
    } catch (_) {}
  }
  final now = DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  final name = 'pilgrimage-backup-${now.year}-${two(now.month)}-${two(now.day)}.${LibraryBackupService.fileExtension}';
  if (!context.mounted) return;
  final runL10n = context.l10n;
  final file = await runArchiveWithProgress<File>(
    context,
    title: runL10n.backupProgressTitle,
    failure: runL10n.backupFailedTitle,
    run: (onProgress, cancel) =>
        svc.exportLibraryArchive(db, targetPath: p.join(dir.path, name), onProgress: onProgress, cancel: cancel),
  );
  if (file == null) return;
  await ref.read(shareBackupFileProvider)(file.path);
}

/// Settings → Restore from a file (also on the empty library): pick, read what's in it, confirm, restore with progress.
Future<void> restoreLibrary(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  if (kIsWeb) {
    await tellArchiveMessage(
      context,
      l10n.backupWebUnavailableTitle,
      l10n.backupWebRestoreBody,
    );
    return;
  }
  final svc = ref.read(libraryBackupServiceProvider);
  final path = await ref.read(pickBackupFileProvider)();
  if (path == null || !context.mounted) return;
  final BackupContents contents;
  try {
    contents = await svc.readContents(File(path));
  } on BackupFormatException catch (e) {
    if (context.mounted) {
      await tellArchiveMessage(context, context.l10n.backupCannotRestoreTitle, e.message);
    }
    return;
  }
  if (!context.mounted) return;
  final when = contents.exportedAt;
  final go = await showDialog<bool>(
    context: context,
    builder: (context) {
      final dL10n = context.l10n;
      final desc = describeContents(contents, l10n: dL10n);
      final body = when == null
          ? dL10n.backupRestoreConfirmBodyUndated(desc)
          : dL10n.backupRestoreConfirmBodyDated(
              '${MaterialLocalizations.of(context).formatMediumDate(when)}, ${when.year}',
              desc,
            );
      return AlertDialog(
        title: Text(dL10n.backupRestoreConfirmTitle),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(dL10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(dL10n.backupRestoreButton)),
        ],
      );
    },
  );
  if (go != true || !context.mounted) return;
  final db = ref.read(databaseProvider);
  final runL10n = context.l10n;
  final summary = await runArchiveWithProgress<LibraryImportSummary>(
    context,
    title: runL10n.backupRestoringTitle,
    failure: runL10n.backupRestoreFailedTitle,
    run: (onProgress, cancel) => svc.importLibraryArchive(db, File(path), onProgress: onProgress, cancel: cancel),
  );
  if (summary == null || !context.mounted) return;
  final doneL10n = context.l10n;
  await tellArchiveMessage(context, doneL10n.backupRestoredTitle, restoreSummaryText(summary, l10n: doneL10n));
}

/// "312 places, 2 private trips, 86 photos and 2,800 frames".
String describeContents(BackupContents c, {AppLocalizations? l10n}) => _list([
      _countPlaces(c.places, l10n),
      if (c.privateTrips > 0) _countPrivateTrips(c.privateTrips, l10n),
      _countPhotos(c.photos, l10n),
      _countFrames(c.frames, l10n),
    ], l10n);

String restoreSummaryText(LibraryImportSummary s, {AppLocalizations? l10n}) {
  final added = [
    if (s.places > 0) _countPlaces(s.places, l10n),
    if (s.privateTrips > 0) _countPrivateTrips(s.privateTrips, l10n),
    if (s.photos > 0) _countPhotos(s.photos, l10n),
    if (s.frames > 0) _countFrames(s.frames, l10n),
  ];
  final items = _list(added, l10n);
  return [
    added.isEmpty
        ? (l10n?.backupRestoreNothingNew ?? 'Nothing new to add: this phone already had everything in the backup.')
        : (l10n?.backupRestoreAdded(items) ?? 'Added $items.'),
    if (s.alreadyHere > 0 && added.isNotEmpty)
      l10n?.backupRestoreAlreadyHere(s.alreadyHere, _thousands(s.alreadyHere)) ??
          '${s.alreadyHere == 1 ? 'One place or trip was' : '${_thousands(s.alreadyHere)} places and trips were'} already here and left as ${s.alreadyHere == 1 ? 'it was' : 'they were'}.',
    l10n?.backupRestoreSharedNote ?? 'Shared trips come back when you sign in.',
  ].join(' ');
}

String formatBytes(int bytes, {AppLocalizations? l10n}) {
  if (bytes < 1024 * 1024) return l10n?.backupUnder1Mb ?? 'under 1 MB';
  if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).round()} MB';
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
}

String _thousands(int n) => n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
String _count(int n, String noun) => '${_thousands(n)} $noun${n == 1 ? '' : 's'}';
String _countPlaces(int n, AppLocalizations? l10n) =>
    l10n?.backupCountPlaces(n, _thousands(n)) ?? _count(n, 'place');
String _countPrivateTrips(int n, AppLocalizations? l10n) =>
    l10n?.backupCountPrivateTrips(n, _thousands(n)) ?? _count(n, 'private trip');
String _countPhotos(int n, AppLocalizations? l10n) =>
    l10n?.backupCountPhotos(n, _thousands(n)) ?? _count(n, 'photo');
String _countFrames(int n, AppLocalizations? l10n) =>
    l10n?.backupCountFrames(n, _thousands(n)) ?? _count(n, 'frame');
String _countFiles(int n, AppLocalizations? l10n) =>
    l10n?.backupCountFiles(n, _thousands(n)) ?? _count(n, 'file');
String _list(List<String> parts, AppLocalizations? l10n) {
  final sep = l10n?.backupListSeparator ?? ', ';
  final lastSep = l10n?.backupListLastSeparator ?? ' and ';
  return parts.length < 2 ? parts.join() : '${parts.sublist(0, parts.length - 1).join(sep)}$lastSep${parts.last}';
}

Future<void> tellArchiveMessage(BuildContext context, String title, String message) => showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.backupOkButton))],
      ),
    );

/// Shows a progress dialog while [run] works; null when cancelled or failed
/// (a failure is shown to the user).
Future<T?> runArchiveWithProgress<T>(
  BuildContext context, {
  required String title,
  required String failure,
  required Future<T> Function(BackupProgress onProgress, BackupCancel cancel) run,
}) async {
  final outcome = await showDialog<(T?, Object?)>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ProgressDialog<T>(title: title, run: run),
  );
  if (outcome == null) return null;
  final (value, error) = outcome;
  if (error != null && error is! BackupCancelled && context.mounted) {
    await tellArchiveMessage(context, failure, error is BackupFormatException ? error.message : '$error');
  }
  return value;
}

class _ProgressDialog<T> extends StatefulWidget {
  final String title;
  final Future<T> Function(BackupProgress onProgress, BackupCancel cancel) run;

  const _ProgressDialog({required this.title, required this.run, super.key});

  @override
  State<_ProgressDialog<T>> createState() => _ProgressDialogState<T>();
}

class _ProgressDialogState<T> extends State<_ProgressDialog<T>> {
  final _cancel = BackupCancel();
  int _done = 0;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    widget.run((done, total) {
      if (mounted) {
        setState(() {
          _done = done;
          _total = total;
        });
      }
    }, _cancel).then(
      (value) => _close((value, null)),
      onError: (Object e) => _close((null, e)),
    );
  }

  void _close((T?, Object?) outcome) {
    if (mounted) Navigator.pop(context, outcome);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text(widget.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(value: _total == 0 ? null : _done / _total),
            const SizedBox(height: 12),
            Text(
              _total == 0
                  ? l10n.backupGettingReady
                  : l10n.backupFileProgress(_thousands(_done), _countFiles(_total, l10n)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _cancel.isCancelled ? null : () => setState(_cancel.cancel),
            child: Text(l10n.commonCancel),
          ),
        ],
      ),
    );
  }
}
