import 'package:trip_planner/features/poi/services/anitabi_static_data.dart';

/// Default GitHub Pages root hosting automated, validated snapshots of the
/// Anitabi static map catalog (`g.json`, `g<N>.json`, `spatial/grid_index.json`).
const defaultCatalogMirrorRoot =
    'https://bullyee.github.io/Anime-Pilgrimage-Travel-Planner/catalog';

/// Resolves the self-hosted pilgrimage catalog mirror URL and ordered
/// fallback chain for [AnitabiStaticData].
///
/// Controlled via `--dart-define=CATALOG_MIRROR_URL=...`. Setting it to
/// `none`, `off`, or `disabled` bypasses the mirror and talks directly to the
/// upstream Anitabi static mirrors.
class CatalogMirrorConfig {
  static const String _envMirrorUrl = String.fromEnvironment(
    'CATALOG_MIRROR_URL',
  );

  /// Normalized mirror base URI, or `null` when explicitly disabled.
  static Uri? resolveMirrorRoot([String envOverride = _envMirrorUrl]) {
    final trimmed = envOverride.trim();
    final lower = trimmed.toLowerCase();
    if (lower == 'none' || lower == 'off' || lower == 'disabled' || lower == 'false') {
      return null;
    }

    final candidate = trimmed.isEmpty ? defaultCatalogMirrorRoot : trimmed;
    final normalized = candidate.replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.tryParse(normalized);
    if (uri == null ||
        !(uri.scheme == 'http' || uri.scheme == 'https') ||
        uri.host.isEmpty) {
      return Uri.parse(defaultCatalogMirrorRoot);
    }
    return uri;
  }

  /// Ordered list of `/d` base URLs for [AnitabiStaticData], placing the
  /// validated self-hosted mirror ahead of upstream fallback hosts.
  static List<String> resolveAnitabiBaseUrls([
    String envOverride = _envMirrorUrl,
  ]) {
    final urls = <String>[];
    final seen = <String>{};

    final mirrorRoot = resolveMirrorRoot(envOverride);
    if (mirrorRoot != null) {
      final mirrorD = '${mirrorRoot.toString()}/d';
      if (seen.add(mirrorD)) {
        urls.add(mirrorD);
      }
    }

    for (final upstream in AnitabiStaticData.defaultBaseUrls) {
      if (seen.add(upstream)) {
        urls.add(upstream);
      }
    }
    return List<String>.unmodifiable(urls);
  }
}
