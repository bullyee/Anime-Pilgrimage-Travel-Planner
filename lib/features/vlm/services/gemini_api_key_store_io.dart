import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'gemini_api_key_store.dart';

/// Stores the user's Gemini API key in a small file inside application support
/// storage (outside `app_flutter/` so `.pilgrimage` backups never include it).
class FileGeminiApiKeyStore implements GeminiApiKeyStore {
  FileGeminiApiKeyStore({Future<Directory> Function()? directory})
      : _directory = directory ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _directory;

  Future<File> _file() async => File(p.join((await _directory()).path, 'gemini_api_key.txt'));

  @override
  Future<String?> read() async {
    try {
      final f = await _file();
      if (!await f.exists()) return null;
      final trimmed = (await f.readAsString()).trim();
      return trimmed.isEmpty ? null : trimmed;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(String? apiKey) async {
    final trimmed = apiKey?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return clear();
    }
    final f = await _file();
    await f.parent.create(recursive: true);
    await f.writeAsString(trimmed, flush: true);
  }

  @override
  Future<void> clear() async {
    try {
      final f = await _file();
      if (await f.exists()) {
        await f.delete();
      }
    } on FileSystemException {
      // Missing or already-removed file is fine.
    }
  }
}

GeminiApiKeyStore createPlatformGeminiApiKeyStore() => FileGeminiApiKeyStore();
