import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Platform abstraction over Firebase Analytics so tests and unsupported
/// environments never touch native channels or throw.
abstract class AnalyticsBackend {
  Future<void> setCollectionEnabled(bool enabled);
  Future<void> logAppOpen();
  Future<void> logScreenView(String screenName);
  Future<void> logEvent(String name, {Map<String, Object>? parameters});
}

/// No-op backend for tests and desktop platforms.
class NoopAnalyticsBackend implements AnalyticsBackend {
  const NoopAnalyticsBackend();

  @override
  Future<void> setCollectionEnabled(bool enabled) async {}

  @override
  Future<void> logAppOpen() async {}

  @override
  Future<void> logScreenView(String screenName) async {}

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {}
}

/// Live Firebase Analytics backend guarded for supported platforms and
/// initialized Firebase apps.
class FirebaseAnalyticsBackend implements AnalyticsBackend {
  const FirebaseAnalyticsBackend();

  /// Returns true when the current platform supports Firebase Analytics and
  /// has the required configuration (Web requires a non-empty `measurementId`).
  static bool isPlatformConfigured({
    String? webMeasurementId,
    bool isWeb = kIsWeb,
    TargetPlatform? platform,
  }) {
    if (isWeb) {
      return webMeasurementId != null && webMeasurementId.trim().isNotEmpty;
    }
    return switch (platform ?? defaultTargetPlatform) {
      TargetPlatform.android || TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    };
  }

  bool get _isSupported {
    if (Firebase.apps.isEmpty) return false;
    return isPlatformConfigured(
      webMeasurementId: kIsWeb ? Firebase.app().options.measurementId : null,
    );
  }

  FirebaseAnalytics? get _instance => _isSupported ? FirebaseAnalytics.instance : null;

  @override
  Future<void> setCollectionEnabled(bool enabled) async {
    try {
      await _instance?.setAnalyticsCollectionEnabled(enabled);
    } catch (e) {
      debugPrint('[Analytics] setCollectionEnabled failed: $e');
    }
  }

  @override
  Future<void> logAppOpen() async {
    try {
      await _instance?.logAppOpen();
    } catch (e) {
      debugPrint('[Analytics] logAppOpen failed: $e');
    }
  }

  @override
  Future<void> logScreenView(String screenName) async {
    try {
      await _instance?.logScreenView(screenName: screenName);
    } catch (e) {
      debugPrint('[Analytics] logScreenView failed: $e');
    }
  }

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    try {
      await _instance?.logEvent(name: name, parameters: parameters);
    } catch (e) {
      debugPrint('[Analytics] logEvent failed: $e');
    }
  }
}

/// Opt-in, zero-ad usage analytics service.
///
/// Enforces two hard privacy guardrails regardless of caller input:
/// 1. Collection is strictly disabled until the user explicitly opts in.
/// 2. Location, place/trip names, notes, emails, URLs, and file paths are
///    stripped from all event parameters before forwarding to the backend.
class AnalyticsService {
  static const int maxStringValueLength = 64;

  static const Set<String> _blockedParamKeys = {
    'lat',
    'lng',
    'latitude',
    'longitude',
    'place_name',
    'placename',
    'spot_name',
    'spotname',
    'address',
    'note',
    'private_note',
    'email',
    'uid',
    'user_id',
    'trip_title',
    'title',
    'url',
    'photo_path',
    'local_path',
  };

  final AnalyticsBackend _backend;
  bool _enabled;

  AnalyticsService({
    AnalyticsBackend backend = const NoopAnalyticsBackend(),
    bool enabled = false,
  })  : _backend = backend,
        _enabled = enabled;

  bool get isEnabled => _enabled;

  /// Strips sensitive/location keys and normalizes parameter value types.
  static Map<String, Object>? sanitizeParameters(Map<String, Object>? params) {
    if (params == null || params.isEmpty) return null;
    final clean = <String, Object>{};
    for (final entry in params.entries) {
      final key = entry.key.trim();
      if (key.isEmpty || _blockedParamKeys.contains(key.toLowerCase())) {
        continue;
      }
      final val = entry.value;
      if (val is String) {
        clean[key] = val.length > maxStringValueLength
            ? val.substring(0, maxStringValueLength)
            : val;
      } else if (val is int || val is double || val is bool) {
        clean[key] = val;
      }
    }
    return clean.isEmpty ? null : clean;
  }

  Future<void> setEnabled(bool enabled) async {
    _enabled = enabled;
    await _backend.setCollectionEnabled(enabled);
  }

  Future<void> logAppOpen() async {
    if (!_enabled) return;
    await _backend.logAppOpen();
  }

  Future<void> logScreenView(String screenName) async {
    if (!_enabled) return;
    final trimmed = screenName.trim();
    if (trimmed.isEmpty) return;
    await _backend.logScreenView(
      trimmed.length > maxStringValueLength
          ? trimmed.substring(0, maxStringValueLength)
          : trimmed,
    );
  }

  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    if (!_enabled) return;
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    await _backend.logEvent(
      trimmed,
      parameters: sanitizeParameters(parameters),
    );
  }
}
