import 'gemini_api_key_store_io.dart'
    if (dart.library.js_interop) 'gemini_api_key_store_web.dart' as platform_store;

/// Persists the user's own Gemini API key (BYOK) locally on this device.
/// Never included in `.pilgrimage` backups or Firestore sync.
abstract class GeminiApiKeyStore {
  Future<String?> read();
  Future<void> write(String? apiKey);
  Future<void> clear();
}

/// In-memory store for tests and isolated environments.
class InMemoryGeminiApiKeyStore implements GeminiApiKeyStore {
  InMemoryGeminiApiKeyStore([String? initial]) : _value = _normalize(initial);

  String? _value;

  static String? _normalize(String? raw) {
    final trimmed = raw?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  @override
  Future<String?> read() async => _value;

  @override
  Future<void> write(String? apiKey) async => _value = _normalize(apiKey);

  @override
  Future<void> clear() async => _value = null;
}

/// Masks a Gemini API key for display so the full secret is never rendered in UI.
String maskGeminiApiKey(String apiKey) {
  final trimmed = apiKey.trim();
  if (trimmed.length <= 8) return '••••';
  return '${trimmed.substring(0, 4)}••••${trimmed.substring(trimmed.length - 4)}';
}

/// Creates the platform-appropriate key store (support dir file or Web localStorage).
GeminiApiKeyStore createDefaultGeminiApiKeyStore() => platform_store.createPlatformGeminiApiKeyStore();
