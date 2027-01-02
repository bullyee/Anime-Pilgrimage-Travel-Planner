import 'analytics_consent_store_io.dart'
    if (dart.library.js_interop) 'analytics_consent_store_web.dart' as platform_store;

/// Parses a stored analytics opt-in flag.
///
/// Fails safe to `false` (disabled) on missing, empty, or unrecognized values.
bool parseAnalyticsOptIn(String? raw) => raw?.trim().toLowerCase() == 'true';

/// Persists whether the user explicitly opted in to anonymous usage analytics.
abstract class AnalyticsConsentStore {
  Future<bool> read();
  Future<void> write(bool enabled);
}

/// In-memory consent store for tests and isolated environments.
class InMemoryAnalyticsConsentStore implements AnalyticsConsentStore {
  InMemoryAnalyticsConsentStore([this.value = false]);

  bool value;

  @override
  Future<bool> read() async => value;

  @override
  Future<void> write(bool enabled) async => value = enabled;
}

/// Creates the platform-appropriate persistent consent store (IO file or Web localStorage).
AnalyticsConsentStore createDefaultAnalyticsConsentStore() =>
    platform_store.createPlatformAnalyticsConsentStore();
