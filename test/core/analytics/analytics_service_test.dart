import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/core/analytics/analytics_consent_store.dart';
import 'package:trip_planner/core/analytics/analytics_consent_store_io.dart';
import 'package:trip_planner/core/analytics/analytics_providers.dart';
import 'package:trip_planner/core/analytics/analytics_service.dart';

class _RecordingBackend implements AnalyticsBackend {
  final List<bool> enabledCalls = [];
  int appOpens = 0;
  final List<String> screens = [];
  final List<(String, Map<String, Object>?)> events = [];

  @override
  Future<void> setCollectionEnabled(bool enabled) async => enabledCalls.add(enabled);

  @override
  Future<void> logAppOpen() async => appOpens++;

  @override
  Future<void> logScreenView(String screenName) async => screens.add(screenName);

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    events.add((name, parameters));
  }
}

class _DelayedConsentStore implements AnalyticsConsentStore {
  _DelayedConsentStore(this._readCompleter);

  final Completer<bool> _readCompleter;
  bool? written;

  @override
  Future<bool> read() => _readCompleter.future;

  @override
  Future<void> write(bool enabled) async => written = enabled;
}

void main() {
  group('FileAnalyticsConsentStore', () {
    test('defaults to false, persists true/false, and fails safe on corrupt values', () async {
      final dir = await Directory.systemTemp.createTemp('analytics_consent_');
      addTearDown(() => dir.delete(recursive: true));

      final store = FileAnalyticsConsentStore(directory: () async => dir);
      expect(await store.read(), isFalse);

      await store.write(true);
      expect(await FileAnalyticsConsentStore(directory: () async => dir).read(), isTrue);

      await store.write(false);
      expect(await FileAnalyticsConsentStore(directory: () async => dir).read(), isFalse);

      await File('${dir.path}/analytics_opt_in.txt').writeAsString('yes_please');
      expect(await store.read(), isFalse);
    });
  });

  group('AnalyticsService privacy guards', () {
    test('does not emit any event while disabled (default)', () async {
      final backend = _RecordingBackend();
      final service = AnalyticsService(backend: backend);

      expect(service.isEnabled, isFalse);
      await service.logAppOpen();
      await service.logScreenView('home');
      await service.logEvent('trip_created', parameters: {'days': 3});

      expect(backend.appOpens, 0);
      expect(backend.screens, isEmpty);
      expect(backend.events, isEmpty);
    });

    test('strips PII/location parameters and truncates long strings when enabled', () async {
      final backend = _RecordingBackend();
      final service = AnalyticsService(backend: backend, enabled: true);

      await service.logEvent('spot_imported', parameters: {
        'count': 5,
        'source': 'x' * 100,
        'lat': 34.89,
        'lng': 135.80,
        'latitude': 34.89,
        'longitude': 135.80,
        'place_name': 'Secret Spot',
        'spot_name': 'Another Spot',
        'address': 'Kyoto',
        'note': 'Private note',
        'email': 'a@b.com',
        'uid': 'user123',
        'trip_title': 'My Trip',
        'url': 'https://example.com',
        'local_path': '/secret/photo.jpg',
      });

      expect(backend.events, hasLength(1));
      final (name, params) = backend.events.single;
      expect(name, 'spot_imported');
      expect(params, {
        'count': 5,
        'source': 'x' * AnalyticsService.maxStringValueLength,
      });
    });
  });

  group('analyticsOptInProvider', () {
    test('defaults to false on cold load and does not log app_open', () async {
      final backend = _RecordingBackend();
      final container = ProviderContainer(overrides: [
        analyticsConsentStoreProvider.overrideWithValue(InMemoryAnalyticsConsentStore(false)),
        analyticsBackendProvider.overrideWithValue(backend),
      ]);
      addTearDown(container.dispose);

      expect(await container.read(analyticsOptInProvider.notifier).current(), isFalse);
      expect(backend.enabledCalls, [false]);
      expect(backend.appOpens, 0);
    });

    test('enables collection and logs app_open once when persisted opt-in is true', () async {
      final backend = _RecordingBackend();
      final container = ProviderContainer(overrides: [
        analyticsConsentStoreProvider.overrideWithValue(InMemoryAnalyticsConsentStore(true)),
        analyticsBackendProvider.overrideWithValue(backend),
      ]);
      addTearDown(container.dispose);

      expect(await container.read(analyticsOptInProvider.notifier).current(), isTrue);
      expect(backend.enabledCalls, [true]);
      expect(backend.appOpens, 1);
    });

    test('does not let a slow cold read overwrite an explicit user toggle', () async {
      final readCompleter = Completer<bool>();
      final store = _DelayedConsentStore(readCompleter);
      final backend = _RecordingBackend();
      final container = ProviderContainer(overrides: [
        analyticsConsentStoreProvider.overrideWithValue(store),
        analyticsBackendProvider.overrideWithValue(backend),
      ]);
      addTearDown(container.dispose);

      expect(container.read(analyticsOptInProvider), isFalse);
      await container.read(analyticsOptInProvider.notifier).setOptIn(true);
      expect(store.written, isTrue);

      readCompleter.complete(false);
      expect(await container.read(analyticsOptInProvider.notifier).current(), isTrue);
      expect(container.read(analyticsOptInProvider), isTrue);
      expect(backend.enabledCalls.last, isTrue);
    });
  });

  group('web/privacy.html disclosures', () {
    test('contains trilingual sections, opt-in analytics, zero AD_ID, and no stale storage/backup claims', () {
      final html = File('web/privacy.html').readAsStringSync();
      expect(html, contains('data-lang="zh-Hant"'));
      expect(html, contains('data-lang="en"'));
      expect(html, contains('data-lang="ja"'));
      expect(html, contains('drive.file'));
      expect(html, contains('AD_ID'));
      expect(html, contains('ACCESS_ADSERVICES_AD_ID'));
      expect(html, contains('Google Analytics for Firebase'));
      expect(html, contains('app-instance ID'));
      expect(html, contains('screen views'));
      expect(html, contains('app updates'));
      expect(html, contains('screen class name'));
      expect(html, contains('trip.planner.app.tw@gmail.com'));
      expect(html, isNot(contains('Cloud Storage for Firebase')));
      expect(html, isNot(contains('Personal Cloud Backup')));
      expect(html, isNot(contains('feature usage counts')));
      expect(html, isNot(contains('功能使用次數與畫面檢視統計')));
    });
  });

  group('FirebaseAnalyticsBackend.isPlatformConfigured', () {
    test('requires non-empty measurementId on Web and supports Android/iOS/macOS only', () {
      expect(FirebaseAnalyticsBackend.isPlatformConfigured(isWeb: true, webMeasurementId: null), isFalse);
      expect(FirebaseAnalyticsBackend.isPlatformConfigured(isWeb: true, webMeasurementId: '   '), isFalse);
      expect(FirebaseAnalyticsBackend.isPlatformConfigured(isWeb: true, webMeasurementId: 'G-TEST12345'), isTrue);
      expect(FirebaseAnalyticsBackend.isPlatformConfigured(isWeb: false, platform: TargetPlatform.android), isTrue);
      expect(FirebaseAnalyticsBackend.isPlatformConfigured(isWeb: false, platform: TargetPlatform.iOS), isTrue);
      expect(FirebaseAnalyticsBackend.isPlatformConfigured(isWeb: false, platform: TargetPlatform.macOS), isTrue);
      expect(FirebaseAnalyticsBackend.isPlatformConfigured(isWeb: false, platform: TargetPlatform.windows), isFalse);
      expect(FirebaseAnalyticsBackend.isPlatformConfigured(isWeb: false, platform: TargetPlatform.linux), isFalse);
    });
  });
}
