import 'package:web/web.dart' as web;

import 'gemini_api_key_store.dart';

const _storageKey = 'trip_planner_gemini_api_key';

/// Stores the user's Gemini API key in browser `localStorage`, falling back to
/// memory when storage is unavailable (e.g. private browsing restrictions).
class WebGeminiApiKeyStore implements GeminiApiKeyStore {
  String? _fallback;

  @override
  Future<String?> read() async {
    try {
      final saved = web.window.localStorage.getItem(_storageKey)?.trim();
      if (saved == null || saved.isEmpty) return _fallback;
      _fallback = saved;
      return saved;
    } catch (_) {
      return _fallback;
    }
  }

  @override
  Future<void> write(String? apiKey) async {
    final trimmed = apiKey?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return clear();
    }
    _fallback = trimmed;
    try {
      web.window.localStorage.setItem(_storageKey, trimmed);
    } catch (_) {
      // Ignore storage quota / private-browsing exceptions.
    }
  }

  @override
  Future<void> clear() async {
    _fallback = null;
    try {
      web.window.localStorage.removeItem(_storageKey);
    } catch (_) {
      // Ignore storage access errors.
    }
  }
}

GeminiApiKeyStore createPlatformGeminiApiKeyStore() => WebGeminiApiKeyStore();
