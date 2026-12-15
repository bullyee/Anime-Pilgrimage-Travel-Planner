import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Default OpenStreetMap tile URL used when `MAP_TILE_URL` is not configured.
const defaultOsmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

/// Application identifier sent to tile servers in `User-Agent`.
///
/// Must stay non-`com.example.*` because OpenStreetMap's tile usage policy
/// blocks generic placeholder packages.
const defaultMapUserAgentPackage = 'app.tripplanner.pilgrimage';

/// Default attribution string required by OpenStreetMap / ODbL.
const defaultOsmAttribution = '© OpenStreetMap contributors';

/// Pluggable tile source configuration for [AppTileLayer].
///
/// Defaults to OpenStreetMap with a compliant app package identifier and
/// supports build-time overrides (`--dart-define=MAP_TILE_URL=...`,
/// `MAP_TILE_ATTRIBUTION`, `MAP_TILE_USER_AGENT_PACKAGE` /
/// `MAP_USER_AGENT_PACKAGE`, and `MAP_TILE_API_KEY`) as well as Riverpod
/// overrides in [mapTileConfigProvider] for custom or commercial tile hosts.
class MapTileConfig {
  final String urlTemplate;
  final String userAgentPackageName;
  final String attribution;
  final Map<String, String> additionalOptions;
  final int maxNativeZoom;

  const MapTileConfig({
    this.urlTemplate = defaultOsmTileUrl,
    this.userAgentPackageName = defaultMapUserAgentPackage,
    this.attribution = defaultOsmAttribution,
    this.additionalOptions = const {},
    this.maxNativeZoom = 19,
  });

  /// Resolves build-time `--dart-define` overrides, falling back to OSM
  /// defaults whenever an override is omitted or blank.
  factory MapTileConfig.fromEnvironment() {
    const rawUrl = String.fromEnvironment('MAP_TILE_URL');
    const rawUa = String.fromEnvironment('MAP_USER_AGENT_PACKAGE');
    const rawAltUa = String.fromEnvironment('MAP_TILE_USER_AGENT_PACKAGE');
    const rawAttr = String.fromEnvironment('MAP_TILE_ATTRIBUTION');
    const rawKey = String.fromEnvironment('MAP_TILE_API_KEY');
    const rawZoom = int.fromEnvironment('MAP_TILE_MAX_ZOOM', defaultValue: 19);
    return MapTileConfig.resolve(
      tileUrl: rawUrl,
      userAgentPackage: rawUa.isNotEmpty ? rawUa : rawAltUa,
      attribution: rawAttr,
      apiKey: rawKey,
      maxNativeZoom: rawZoom,
    );
  }

  /// Pure resolution helper so unit tests can verify blank-string fallback,
  /// custom templates, and optional API key option injection without needing
  /// compile-time environment defines.
  factory MapTileConfig.resolve({
    String tileUrl = '',
    String userAgentPackage = '',
    String attribution = '',
    String apiKey = '',
    int maxNativeZoom = 19,
  }) {
    final trimmedUrl = tileUrl.trim();
    final trimmedUa = userAgentPackage.trim();
    final trimmedAttr = attribution.trim();
    final trimmedKey = apiKey.trim();
    final effectiveZoom = maxNativeZoom.clamp(1, 22);
    return MapTileConfig(
      urlTemplate: trimmedUrl.isNotEmpty ? trimmedUrl : defaultOsmTileUrl,
      userAgentPackageName:
          trimmedUa.isNotEmpty ? trimmedUa : defaultMapUserAgentPackage,
      attribution: trimmedAttr.isNotEmpty ? trimmedAttr : defaultOsmAttribution,
      additionalOptions: trimmedKey.isNotEmpty
          ? Map<String, String>.unmodifiable({'apiKey': trimmedKey})
          : const {},
      maxNativeZoom: effectiveZoom,
    );
  }

  bool get usesDefaultOsm => urlTemplate == defaultOsmTileUrl;

  MapTileConfig copyWith({
    String? urlTemplate,
    String? userAgentPackageName,
    String? attribution,
    Map<String, String>? additionalOptions,
    int? maxNativeZoom,
  }) =>
      MapTileConfig(
        urlTemplate: urlTemplate ?? this.urlTemplate,
        userAgentPackageName: userAgentPackageName ?? this.userAgentPackageName,
        attribution: attribution ?? this.attribution,
        additionalOptions: additionalOptions ?? this.additionalOptions,
        maxNativeZoom: maxNativeZoom ?? this.maxNativeZoom,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MapTileConfig &&
          urlTemplate == other.urlTemplate &&
          userAgentPackageName == other.userAgentPackageName &&
          attribution == other.attribution &&
          maxNativeZoom == other.maxNativeZoom &&
          mapEquals(additionalOptions, other.additionalOptions);

  @override
  int get hashCode => Object.hash(
        urlTemplate,
        userAgentPackageName,
        attribution,
        maxNativeZoom,
        Object.hashAllUnordered(
          additionalOptions.entries.map((e) => Object.hash(e.key, e.value)),
        ),
      );
}

/// Current tile configuration used by [AppTileLayer].
final mapTileConfigProvider = Provider<MapTileConfig>(
  (ref) => MapTileConfig.fromEnvironment(),
);
