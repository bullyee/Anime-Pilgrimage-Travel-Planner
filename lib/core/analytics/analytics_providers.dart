import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../firebase_options.dart';
import 'analytics_consent_store.dart';
import 'analytics_service.dart';

/// Whether Firebase Analytics is supported and configured on this platform.
/// False on Web when `measurementId` is missing, and on Windows/Linux.
final analyticsAvailableProvider = Provider<bool>(
  (ref) => FirebaseAnalyticsBackend.isPlatformConfigured(
    webMeasurementId: DefaultFirebaseOptions.web.measurementId,
  ),
);

final analyticsConsentStoreProvider = Provider<AnalyticsConsentStore>(
  (ref) => createDefaultAnalyticsConsentStore(),
);

final analyticsBackendProvider = Provider<AnalyticsBackend>(
  (ref) => const FirebaseAnalyticsBackend(),
);

/// Persisted opt-in choice for anonymous usage analytics.
///
/// Strictly `false` by default until the user enables it in Settings.
final analyticsOptInProvider = NotifierProvider<AnalyticsOptInNotifier, bool>(
  AnalyticsOptInNotifier.new,
);

class AnalyticsOptInNotifier extends Notifier<bool> {
  late Future<void> _loaded;
  bool _chosenHere = false;

  @override
  bool build() {
    final store = ref.watch(analyticsConsentStoreProvider);
    final backend = ref.watch(analyticsBackendProvider);
    _chosenHere = false;
    _loaded = store.read().then((saved) async {
      if (_chosenHere) return;
      state = saved;
      await backend.setCollectionEnabled(saved);
      if (saved) {
        await backend.logAppOpen();
      }
    }, onError: (Object _) {});
    return false;
  }

  /// Returns the persisted opt-in value once cold load has completed.
  Future<bool> current() async {
    await _loaded;
    return state;
  }

  /// Updates the active opt-in state, propagates to [AnalyticsBackend], and
  /// persists the choice on device.
  Future<void> setOptIn(bool enabled) async {
    _chosenHere = true;
    state = enabled;
    final backend = ref.read(analyticsBackendProvider);
    await backend.setCollectionEnabled(enabled);
    try {
      await ref.read(analyticsConsentStoreProvider).write(enabled);
    } catch (e) {
      debugPrint('[AnalyticsOptIn] could not save choice: $e');
    }
  }
}

/// Privacy-guarded [AnalyticsService] reflecting the user's current opt-in state.
final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService(
    backend: ref.watch(analyticsBackendProvider),
    enabled: ref.watch(analyticsOptInProvider),
  );
});
