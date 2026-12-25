import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show compute, visibleForTesting;
import 'package:http/http.dart' as http;
import 'package:trip_planner/features/anime/models/bangumi_subject.dart';
import 'package:trip_planner/features/anime/services/bangumi_search_service.dart';
import 'package:trip_planner/features/poi/services/anitabi_static_data.dart';

import '../models/catalog_models.dart';
import 'pilgrimage_catalog.dart';
import 'spatial_grid_client.dart';
import 'text_normalizer.dart';

typedef BangumiSearchFn = Future<List<BangumiSubject>> Function(
  String query, {
  int limit,
});

/// [PilgrimageCatalogSource] backed by Anitabi's static map dataset (`g.json`
/// + `g<page>.<version>.json`), optional spatial shard fast-path
/// ([SpatialGridClient]), and Bangumi title search with offline fallback.
class AnitabiCatalogSource implements PilgrimageCatalogSource {
  final AnitabiStaticData staticData;
  final SpatialGridClient? spatialGridClient;
  final BangumiSearchFn _bangumiSearch;

  _ParsedSpatialIndex? _spatialCache;
  int? _cachedBodyLength;
  int? _cachedBodyHash;

  AnitabiCatalogSource({
    required this.staticData,
    this.spatialGridClient,
    http.Client? client,
    BangumiSearchFn? bangumiSearch,
  }) : _bangumiSearch = bangumiSearch ??
            ((q, {int limit = 20}) async {
              final owned = client == null ? http.Client() : null;
              try {
                return await BangumiSearchService.searchByName(
                  q,
                  limit: limit,
                  client: client ?? owned,
                  throwOnError: true,
                );
              } finally {
                owned?.close();
              }
            });

  @override
  CatalogSourceKind get kind => CatalogSourceKind.anitabi;

  @visibleForTesting
  void clearSpatialCache() {
    _spatialCache = null;
    _cachedBodyLength = null;
    _cachedBodyHash = null;
  }

  Future<_ParsedSpatialIndex?> _loadSpatialIndex({
    required bool allowNetwork,
  }) async {
    final body =
        await staticData.readIndexBody(allowNetwork: allowNetwork);
    if (body == null) return null;
    final len = body.length;
    final hash = body.hashCode;
    final cached = _spatialCache;
    if (cached != null &&
        _cachedBodyLength == len &&
        _cachedBodyHash == hash) {
      return cached;
    }
    final parsed = await compute(_parseSpatialIndex, body);
    _spatialCache = parsed;
    _cachedBodyLength = len;
    _cachedBodyHash = hash;
    return parsed;
  }

  @override
  Future<List<CatalogWorkSummary>> searchWorks(
    String query, {
    int limit = 20,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty || limit <= 0) return const [];

    // Check any already-cached offline spatial index (zero network cost) so we
    // can enrich spot counts or fall back when Bangumi search is offline.
    _ParsedSpatialIndex? localIndex;
    try {
      localIndex = await _loadSpatialIndex(allowNetwork: false);
    } catch (_) {
      localIndex = null;
    }

    try {
      final subjects = await _bangumiSearch(trimmed, limit: limit);
      if (subjects.isNotEmpty) {
        return [
          for (final s in subjects)
            _summaryFromBangumi(s, localIndex?.byId[s.id]),
        ];
      }
      // Genuine empty result from Bangumi: check any already-cached offline
      // index without spending a network download on g.json.
      if (localIndex != null) {
        return _searchOfflineIndex(localIndex, trimmed, limit);
      }
      return const [];
    } catch (_) {
      final offline =
          localIndex ?? await _loadSpatialIndex(allowNetwork: true);
      if (offline == null) rethrow;
      return _searchOfflineIndex(offline, trimmed, limit);
    }
  }

  CatalogWorkSummary _summaryFromBangumi(
    BangumiSubject subject,
    _IndexedWork? indexed,
  ) =>
      CatalogWorkSummary(
        workId: subject.id,
        title: subject.name,
        localizedTitle: subject.nameCn,
        coverUrl: subject.imageUrl,
        summary: subject.summary,
        spotCount: indexed?.spots.length,
        source:
            indexed != null ? CatalogSourceKind.anitabi : CatalogSourceKind.bangumi,
        hasDetails: indexed != null,
      );

  List<CatalogWorkSummary> _searchOfflineIndex(
    _ParsedSpatialIndex index,
    String query,
    int limit,
  ) {
    final normalizedQuery = normalizeCatalogQuery(query);
    if (normalizedQuery.isEmpty) return const [];
    final hits = <CatalogWorkSummary>[];
    for (final work in index.works) {
      final matchesTitle = work.searchTokens.any((t) => t.contains(normalizedQuery));
      if (!matchesTitle) continue;
      hits.add(CatalogWorkSummary(
        workId: work.workId,
        title: work.title,
        localizedTitle: work.localizedTitle,
        area: work.city,
        spotCount: work.spots.length,
        source: CatalogSourceKind.anitabi,
        hasDetails: work.spots.isNotEmpty,
      ));
      if (hits.length >= limit) break;
    }
    return hits;
  }

  @override
  Future<List<CatalogSpot>> getWorkSpots(String workId) async {
    final work = await staticData.work(workId);
    if (work == null) return const [];

    final spots = <CatalogSpot>[];
    for (final row in work.spots) {
      final geo = row['geo'];
      if (geo is! List || geo.length < 2) continue;
      final rawLat = geo[0];
      final rawLng = geo[1];
      if (rawLat is! num || rawLng is! num) continue;
      final lat = rawLat.toDouble();
      final lng = rawLng.toDouble();
      if (lat == 0 && lng == 0) continue;

      final rawSeconds = row['s'];
      final seconds = switch (rawSeconds) {
        final int n => n,
        final num n => n.toInt(),
        final String s => int.tryParse(s),
        _ => null,
      };
      final jp = _nonEmptyString(row['name']);
      final cn = _nonEmptyString(row['cn']);
      spots.add(CatalogSpot(
        id: (row['id'] ?? '').toString(),
        workId: workId,
        name: jp ?? cn ?? workId,
        localizedName: cn != null && cn != jp ? cn : null,
        lat: lat,
        lng: lng,
        episode: _nonEmptyString(row['ep']),
        seconds: seconds,
        imageUrl: _nonEmptyString(row['image']),
        mark: _nonEmptyString(row['mark']),
        source: _nonEmptyString(row['origin']),
        sourceUrl: _nonEmptyString(row['originURL']),
      ));
    }
    return spots;
  }

  @override
  Future<List<NearbyWorkHit>> queryNearby({
    required double lat,
    required double lng,
    required double radiusMeters,
    int limit = 50,
  }) async {
    if (radiusMeters <= 0 || limit <= 0) return const [];

    if (spatialGridClient != null) {
      final sharded = await spatialGridClient!.queryNearby(
        lat: lat,
        lng: lng,
        radiusMeters: radiusMeters,
        limit: limit,
      );
      if (sharded != null) return sharded;
    }

    final index = await _loadSpatialIndex(allowNetwork: true);
    if (index == null) return const [];

    // Fast degree bounding-box prefilter before exact Haversine distance.
    // 1.05x safety margin covers earth curvature & cos(lat) variation across
    // the query circle without extra trig per point.
    const metersPerDegLat = 111320.0;
    final maxLatDelta = (radiusMeters / metersPerDegLat) * 1.05;
    final cosLat = math.cos(lat * math.pi / 180.0).abs();
    final maxLngDelta =
        cosLat < 0.01 ? 180.0 : (radiusMeters / (metersPerDegLat * cosLat)) * 1.05;

    final hits = <NearbyWorkHit>[];
    for (final work in index.works) {
      var matchedCount = 0;
      var minDistance = double.infinity;
      double nearestLat = 0;
      double nearestLng = 0;
      String? nearestSpotId;

      for (final spot in work.spots) {
        if ((spot.lat - lat).abs() > maxLatDelta) continue;
        // Handle antimeridian wrap conservatively when comparing deltas.
        var dLng = (spot.lng - lng).abs();
        if (dLng > 180.0) dLng = 360.0 - dLng;
        if (dLng > maxLngDelta) continue;

        final dist = haversineMeters(lat, lng, spot.lat, spot.lng);
        if (dist <= radiusMeters) {
          matchedCount++;
          if (dist < minDistance) {
            minDistance = dist;
            nearestLat = spot.lat;
            nearestLng = spot.lng;
            nearestSpotId = spot.spotId;
          }
        }
      }

      if (matchedCount > 0) {
        hits.add(NearbyWorkHit(
          work: CatalogWorkSummary(
            workId: work.workId,
            title: work.title,
            localizedTitle: work.localizedTitle,
            spotCount: work.spots.length,
            source: CatalogSourceKind.anitabi,
            hasDetails: true,
          ),
          matchedSpotCount: matchedCount,
          minDistanceMeters: minDistance,
          nearestLat: nearestLat,
          nearestLng: nearestLng,
          nearestSpotId: nearestSpotId,
        ));
      }
    }

    hits.sort((a, b) {
      final byDist = a.minDistanceMeters.compareTo(b.minDistanceMeters);
      if (byDist != 0) return byDist;
      final byCount = b.matchedSpotCount.compareTo(a.matchedSpotCount);
      if (byCount != 0) return byCount;
      return a.work.title.compareTo(b.work.title);
    });

    if (hits.length <= limit) return hits;
    return hits.sublist(0, limit);
  }
}

String? _nonEmptyString(dynamic value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

class _IndexedSpotCoord {
  final String spotId;
  final double lat;
  final double lng;
  final int priority;

  const _IndexedSpotCoord({
    required this.spotId,
    required this.lat,
    required this.lng,
    required this.priority,
  });
}

class _IndexedWork {
  final String workId;
  final String title;
  final String? localizedTitle;
  final String? enTitle;
  final String? city;
  final List<String> searchTokens;
  final List<_IndexedSpotCoord> spots;

  const _IndexedWork({
    required this.workId,
    required this.title,
    this.localizedTitle,
    this.enTitle,
    this.city,
    required this.searchTokens,
    required this.spots,
  });
}

class _ParsedSpatialIndex {
  final String version;
  final List<_IndexedWork> works;
  final Map<String, _IndexedWork> byId;

  const _ParsedSpatialIndex({
    required this.version,
    required this.works,
    required this.byId,
  });
}

_ParsedSpatialIndex _parseSpatialIndex(String body) {
  final decoded = jsonDecode(body);
  if (decoded is! List || decoded.isEmpty || decoded[0] is! List) {
    return const _ParsedSpatialIndex(version: '0', works: [], byId: {});
  }
  final rawWorks = decoded[0] as List<dynamic>;
  final version = decoded.length > 2 ? decoded[2].toString() : '0';
  final works = <_IndexedWork>[];
  final byId = <String, _IndexedWork>{};

  for (final raw in rawWorks) {
    if (raw is! List || raw.isEmpty) continue;
    final rawId = raw[0];
    if (rawId == null) continue;
    final workId = rawId.toString().trim();
    if (workId.isEmpty) continue;

    String? textAt(int index) {
      if (index >= raw.length) return null;
      final value = raw[index];
      return value is String && value.trim().isNotEmpty ? value.trim() : null;
    }

    final cnTitle = textAt(1);
    final enTitle = textAt(2);
    final jpTitle = textAt(3);
    final city = textAt(4);
    final shortAlias = textAt(17);
    final title = jpTitle ?? cnTitle ?? enTitle ?? workId;
    final localizedTitle =
        (cnTitle != null && cnTitle != title) ? cnTitle : null;

    final tokens = <String>[
      for (final candidate in [title, localizedTitle, enTitle, shortAlias, city])
        if (candidate != null) normalizeCatalogQuery(candidate),
    ];

    final spots = <_IndexedSpotCoord>[];
    final flat = raw.length > 12 && raw[12] is List
        ? raw[12] as List<dynamic>
        : const [];
    for (var j = 0; j + 2 < flat.length; j += 4) {
      final rawLat = flat[j + 1];
      final rawLng = flat[j + 2];
      if (rawLat is! num || rawLng is! num) continue;
      final lat = rawLat.toDouble();
      final lng = rawLng.toDouble();
      if (lat == 0 && lng == 0) continue;
      if (lat < -90 || lat > 90 || lng < -180 || lng > 180) continue;
      final rawPriority = j + 3 < flat.length ? flat[j + 3] : null;
      final priority = rawPriority is num ? rawPriority.toInt() : 0;
      spots.add(_IndexedSpotCoord(
        spotId: flat[j].toString(),
        lat: lat,
        lng: lng,
        priority: priority,
      ));
    }

    final indexed = _IndexedWork(
      workId: workId,
      title: title,
      localizedTitle: localizedTitle,
      enTitle: enTitle,
      city: city,
      searchTokens: tokens,
      spots: spots,
    );
    works.add(indexed);
    byId[workId] = indexed;
  }

  return _ParsedSpatialIndex(version: version, works: works, byId: byId);
}
