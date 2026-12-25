import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/gemini_api_key_store.dart';
import '../services/gemini_vlm_service.dart';

/// Persistence provider for the user's BYOK Gemini API key.
final geminiApiKeyStoreProvider = Provider<GeminiApiKeyStore>(
  (ref) => createDefaultGeminiApiKeyStore(),
);

/// Holds and persists the user's Gemini API key.
final geminiApiKeyProvider = AsyncNotifierProvider<GeminiApiKeyNotifier, String?>(
  GeminiApiKeyNotifier.new,
);

class GeminiApiKeyNotifier extends AsyncNotifier<String?> {
  @override
  Future<String?> build() => ref.watch(geminiApiKeyStoreProvider).read();

  Future<void> setKey(String? apiKey) async {
    final trimmed = apiKey?.trim();
    final normalized = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    await ref.read(geminiApiKeyStoreProvider).write(normalized);
    state = AsyncData(normalized);
  }

  Future<void> clear() => setKey(null);
}

/// Provides a [GeminiVlmService] and closes its HTTP client on dispose.
final geminiVlmServiceProvider = Provider.autoDispose<GeminiVlmService>((ref) {
  final service = GeminiVlmService();
  ref.onDispose(service.close);
  return service;
});
