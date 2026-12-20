import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show debugPrint;

import '../../../core/database/database.dart';
import '../../library/repositories/place_repository.dart';
import '../../library/services/anitabi_import.dart';
import '../models/catalog_models.dart';
import 'text_normalizer.dart';

typedef FrameDownload = Future<String?> Function(String url);

/// A curated pilgrimage hub users can jump to with one tap in Explore Nearby.
class ExploreAreaPreset {
  final String id;
  final String nameEn;
  final String nameZhHant;
  final String nameJa;
  final double lat;
  final double lng;

  const ExploreAreaPreset({
    required this.id,
    required this.nameEn,
    required this.nameZhHant,
    required this.nameJa,
    required this.lat,
    required this.lng,
  });

  /// Returns the localized display name for [languageCode].
  String labelForLanguage(String languageCode) => switch (languageCode) {
        'zh' => nameZhHant,
        'ja' => nameJa,
        _ => nameEn,
      };
}

/// Six well-known anime pilgrimage hubs offered as quick starting points.
const List<ExploreAreaPreset> popularExploreAreas = [
  ExploreAreaPreset(
    id: 'uji',
    nameEn: 'Uji, Kyoto',
    nameZhHant: '京都・宇治',
    nameJa: '京都・宇治',
    lat: 34.8904,
    lng: 135.8077,
  ),
  ExploreAreaPreset(
    id: 'akihabara',
    nameEn: 'Akihabara, Tokyo',
    nameZhHant: '東京・秋葉原',
    nameJa: '東京・秋葉原',
    lat: 35.6984,
    lng: 139.7731,
  ),
  ExploreAreaPreset(
    id: 'kamakura',
    nameEn: 'Kamakura / Enoshima',
    nameZhHant: '鎌倉・江之島',
    nameJa: '鎌倉・江ノ島',
    lat: 35.3088,
    lng: 139.5005,
  ),
  ExploreAreaPreset(
    id: 'kyoto',
    nameEn: 'Kyoto Station',
    nameZhHant: '京都車站',
    nameJa: '京都駅',
    lat: 34.9858,
    lng: 135.7588,
  ),
  ExploreAreaPreset(
    id: 'takayama',
    nameEn: 'Hida Takayama',
    nameZhHant: '飛驒高山',
    nameJa: '飛騨高山',
    lat: 36.1461,
    lng: 137.2522,
  ),
  ExploreAreaPreset(
    id: 'numazu',
    nameEn: 'Numazu',
    nameZhHant: '沼津',
    nameJa: '沼津',
    lat: 35.0956,
    lng: 138.8635,
  ),
];

/// Canonical local library `placeKey` for a [CatalogSpot].
String catalogSpotPlaceKey(CatalogSpot spot, CatalogSourceKind source) =>
    switch (source) {
      CatalogSourceKind.curatedRoutes => 'route:${spot.id}',
      CatalogSourceKind.anitabi || CatalogSourceKind.bangumi =>
        'anitabi:${spot.id}',
    };

/// Filters [hits] by [query] using Trad/Simp/Shinjitai-normalized matching
/// across original title, localized title, area, and nearest spot name.
List<NearbyWorkHit> filterNearbyWorkHits(
  List<NearbyWorkHit> hits,
  String query,
) {
  final normalized = normalizeCatalogQuery(query);
  if (normalized.isEmpty) return hits;
  return [
    for (final hit in hits)
      if (_matchesWorkHit(hit, normalized)) hit,
  ];
}

bool _matchesWorkHit(NearbyWorkHit hit, String normalizedQuery) {
  bool matches(String? raw) =>
      raw != null && normalizeCatalogQuery(raw).contains(normalizedQuery);
  return matches(hit.work.title) ||
      matches(hit.work.localizedTitle) ||
      matches(hit.work.area) ||
      matches(hit.nearestSpotName);
}

/// A [CatalogSpot] annotated with its distance from an exploration anchor.
class DistanceTaggedSpot {
  final CatalogSpot spot;
  final double distanceMeters;
  final bool withinRadius;

  const DistanceTaggedSpot({
    required this.spot,
    required this.distanceMeters,
    required this.withinRadius,
  });
}

/// Tags every spot with its great-circle distance to (`lat`, `lng`) and sorts
/// closest-first (ties broken by spot name).
List<DistanceTaggedSpot> sortSpotsByDistance({
  required List<CatalogSpot> spots,
  required double lat,
  required double lng,
  required double radiusMeters,
}) {
  final tagged = [
    for (final s in spots)
      () {
        final d = haversineMeters(lat, lng, s.lat, s.lng);
        return DistanceTaggedSpot(
          spot: s,
          distanceMeters: d,
          withinRadius: d <= radiusMeters,
        );
      }(),
  ];
  tagged.sort((a, b) {
    final byDist = a.distanceMeters.compareTo(b.distanceMeters);
    if (byDist != 0) return byDist;
    return a.spot.name.compareTo(b.spot.name);
  });
  return tagged;
}

/// Human-friendly distance label (`420 m`, `2.4 km`).
String formatExploreDistance(double meters) => meters < 1000
    ? '${meters.round()} m'
    : '${(meters / 1000).toStringAsFixed(1)} km';

/// Imports catalog spots into [places] under the anime label for [work].
///
/// Anitabi/Bangumi works delegate to [AnitabiImport.importSpots] so static
/// frame download rules, mirror fallback, and `PendingFrames` recovery stay
/// consistent. Curated routes write `route:<id>` keys without setting a bogus
/// `bangumiId`.
Future<AnitabiImportSummary> importCatalogSpots({
  required PlaceRepository places,
  required CatalogWorkSummary work,
  required List<CatalogSpot> spots,
  FrameDownload? download,
  PendingFrames? pending,
}) async {
  if (work.source != CatalogSourceKind.curatedRoutes) {
    return AnitabiImport.importSpots(
      places: places,
      bangumiId: work.workId,
      animeName: work.title,
      spots: [
        for (final s in spots)
          AnitabiSpot(
            id: s.id,
            name: s.name,
            chineseName: s.localizedName,
            lat: s.lat,
            lng: s.lng,
            episode: s.episode,
            seconds: s.seconds,
            note: s.mark,
            imageUrl: s.imageUrl,
            origin: s.source,
            originUrl: s.sourceUrl,
          ),
      ],
      download: download,
      pending: pending,
    );
  }

  final label = await places.getOrCreateLabel(kind: 'anime', name: work.title);
  var added = 0;
  var alreadySaved = 0;
  final newSpotsWithImages = <(String placeKey, CatalogSpot spot, String url)>[];

  for (final spot in spots) {
    final key = catalogSpotPlaceKey(spot, work.source);
    final existing = await places.getPlace(key);
    if (existing == null) {
      await places.upsertPlace(PlacesCompanion.insert(
        placeKey: key,
        name: spot.name,
        chineseName: Value(spot.localizedName),
        lat: spot.lat,
        lng: spot.lng,
        description: Value(spot.mark),
        source: Value(spot.source ?? 'Trip Planner'),
        sourceUrl: Value(spot.sourceUrl),
        visibility: const Value('saved'),
      ));
      added++;
      final url = spot.imageUrl?.trim();
      if (url != null && url.isNotEmpty) {
        newSpotsWithImages.add((key, spot, url));
      }
    } else {
      alreadySaved++;
      if (existing.visibility != 'saved') {
        await places.setPlaceVisibility(key, 'saved');
      }
      if (existing.chineseName == null && spot.localizedName != null) {
        await places.updatePlace(PlacesCompanion(
          placeKey: Value(key),
          chineseName: Value(spot.localizedName),
        ));
      }
    }
    await places.attachLabelToPlace(key, label.id);
  }

  final framesFuture = _attachCuratedFrames(
    places: places,
    items: newSpotsWithImages,
    animeLabelId: label.id,
    download: download,
  );
  return AnitabiImportSummary(
    added: added,
    alreadySaved: alreadySaved,
    withoutLocation: 0,
    framesPending: newSpotsWithImages.length,
    frames: framesFuture,
  );
}

Future<void> _attachCuratedFrames({
  required PlaceRepository places,
  required List<(String placeKey, CatalogSpot spot, String url)> items,
  required String animeLabelId,
  FrameDownload? download,
}) async {
  for (final (key, spot, url) in items) {
    try {
      String? localPath;
      if (download != null) {
        localPath = await download(url);
        if (localPath == null) continue;
      }
      await places.addReferenceImage(
        placeKey: key,
        localPath: localPath,
        remoteUrl: url,
        animeLabelId: animeLabelId,
        episode: spot.episode,
        timestampS: spot.seconds,
        source: spot.source ?? 'Trip Planner',
        sourceUrl: spot.sourceUrl,
      );
    } catch (e) {
      debugPrint('[CatalogImporter] Frame for $key failed: $e');
    }
  }
}
