import 'package:web/web.dart' as web;

import 'analytics_consent_store.dart';

const _analyticsOptInStorageKey = 'trip_planner_analytics_opt_in';

/// Stores the opt-in analytics preference in browser `localStorage`, falling
/// back to an in-memory `false` value when storage access is blocked.
class WebAnalyticsConsentStore implements AnalyticsConsentStore {
  bool _fallback = false;

  @override
  Future<bool> read() async {
    try {
      final saved = web.window.localStorage.getItem(_analyticsOptInStorageKey);
      if (saved == null) return _fallback;
      final parsed = parseAnalyticsOptIn(saved);
      _fallback = parsed;
      return parsed;
    } catch (_) {
      return _fallback;
    }
  }

  @override
  Future<void> write(bool enabled) async {
    _fallback = enabled;
    try {
      web.window.localStorage.setItem(
        _analyticsOptInStorageKey,
        enabled ? 'true' : 'false',
      );
    } catch (_) {
      // Ignore storage quota / private-browsing exceptions; in-memory state stays updated.
    }
  }
}

AnalyticsConsentStore createPlatformAnalyticsConsentStore() =>
    WebAnalyticsConsentStore();
