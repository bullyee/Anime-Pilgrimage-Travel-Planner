import 'dart:math' as math;

/// Identifies which catalog backend supplied a work or spot record.
enum CatalogSourceKind {
  anitabi,
  curatedRoutes,
  bangumi,
}

/// Computes great-circle surface distance in meters between two WGS84
/// coordinates using the Haversine formula.
double haversineMeters(
  double lat1,
  double lng1,
  double lat2,
  double lng2,
) {
  if (lat1 == lat2 && lng1 == lng2) return 0.0;
  const earthRadiusMeters = 6371000.0;
  const degToRad = math.pi / 180.0;
  final dLat = (lat2 - lat1) * degToRad;
  final dLng = (lng2 - lng1) * degToRad;
  final phi1 = lat1 * degToRad;
  final phi2 = lat2 * degToRad;
  final sinLat = math.sin(dLat / 2.0);
  final sinLng = math.sin(dLng / 2.0);
  final a =
      sinLat * sinLat + math.cos(phi1) * math.cos(phi2) * sinLng * sinLng;
  final c = 2.0 * math.atan2(math.sqrt(a), math.sqrt(math.max(0.0, 1.0 - a)));
  return earthRadiusMeters * c;
}

/// Canonical summary of an anime work or curated pilgrimage route returned by a
/// [PilgrimageCatalogSource].
class CatalogWorkSummary {
  final String workId;
  final String title;
  final String? localizedTitle;
  final String? area;
  final String? coverUrl;
  final String? summary;
  final int? spotCount;
  final CatalogSourceKind source;

  /// Whether full spot coordinates and metadata are directly resolvable
  /// through [PilgrimageCatalogSource.getWorkSpots] (vs. metadata-only
  /// search hits such as uncached Bangumi-only subjects).
  final bool hasDetails;

  const CatalogWorkSummary({
    required this.workId,
    required this.title,
    this.localizedTitle,
    this.area,
    this.coverUrl,
    this.summary,
    this.spotCount,
    required this.source,
    this.hasDetails = true,
  });

  /// Human-readable title preferring localized title alongside original when
  /// both exist and differ.
  String get displayTitle {
    final local = localizedTitle?.trim();
    if (local != null && local.isNotEmpty && local != title) {
      return '$local ($title)';
    }
    return title;
  }

  /// Combines this summary with another entry for the same `workId`, preferring
  /// entries where [hasDetails] is true while preserving available metadata.
  CatalogWorkSummary mergeWith(CatalogWorkSummary other) {
    final primary = (!hasDetails && other.hasDetails) ? other : this;
    final secondary = identical(primary, this) ? other : this;
    return CatalogWorkSummary(
      workId: primary.workId,
      title: primary.title.isNotEmpty ? primary.title : secondary.title,
      localizedTitle: primary.localizedTitle ?? secondary.localizedTitle,
      area: primary.area ?? secondary.area,
      coverUrl: primary.coverUrl ?? secondary.coverUrl,
      summary: primary.summary ?? secondary.summary,
      spotCount: primary.spotCount ?? secondary.spotCount,
      source: primary.source,
      hasDetails: primary.hasDetails || secondary.hasDetails,
    );
  }
}

/// Canonical pilgrimage spot belonging to a catalog work or route.
class CatalogSpot {
  final String id;
  final String workId;
  final String name;
  final String? localizedName;
  final double lat;
  final double lng;
  final String? episode;
  final int? seconds;
  final String? imageUrl;
  final String? mark;
  final String? source;
  final String? sourceUrl;
  final int priority;

  const CatalogSpot({
    required this.id,
    required this.workId,
    required this.name,
    this.localizedName,
    required this.lat,
    required this.lng,
    this.episode,
    this.seconds,
    this.imageUrl,
    this.mark,
    this.source,
    this.sourceUrl,
    this.priority = 0,
  });
}

/// Spatial search hit grouping nearby spots under their parent work.
class NearbyWorkHit {
  final CatalogWorkSummary work;
  final int matchedSpotCount;
  final double minDistanceMeters;
  final double nearestLat;
  final double nearestLng;
  final String? nearestSpotId;
  final String? nearestSpotName;

  const NearbyWorkHit({
    required this.work,
    required this.matchedSpotCount,
    required this.minDistanceMeters,
    required this.nearestLat,
    required this.nearestLng,
    this.nearestSpotId,
    this.nearestSpotName,
  });
}
