import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'analytics_consent_store.dart';

/// Persists the user's opt-in analytics choice in the app support directory.
/// Defaults to `false` (disabled) when the file is missing or unreadable.
class FileAnalyticsConsentStore implements AnalyticsConsentStore {
  FileAnalyticsConsentStore({Future<Directory> Function()? directory})
      : _directory = directory ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _directory;

  Future<File> _file() async =>
      File(p.join((await _directory()).path, 'analytics_opt_in.txt'));

  @override
  Future<bool> read() async {
    try {
      final f = await _file();
      if (!await f.exists()) return false;
      return parseAnalyticsOptIn(await f.readAsString());
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> write(bool enabled) async {
    final f = await _file();
    await f.parent.create(recursive: true);
    await f.writeAsString(enabled ? 'true' : 'false', flush: true);
  }
}

AnalyticsConsentStore createPlatformAnalyticsConsentStore() =>
    FileAnalyticsConsentStore();
