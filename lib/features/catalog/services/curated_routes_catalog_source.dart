import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:trip_planner/features/routes/models/example_route.dart';
import 'package:trip_planner/features/routes/providers/example_routes_providers.dart';

import '../models/catalog_models.dart';
import 'pilgrimage_catalog.dart';
import 'text_normalizer.dart';

/// [PilgrimageCatalogSource] wrapping our own first-party curated example
/// routes (`web/routes/`).
///
/// Always operates independently of Anitabi so curated routes keep working
/// even if upstream anime APIs are unavailable or rate-limited.
class CuratedRoutesCatalogSource implements PilgrimageCatalogSource {
  static const String idPrefix = 'route:';

  final ExampleRoutesSource source;
  final Duration cacheTtl;
  final DateTime Function() _now;

  ({DateTime at, List<ExampleRouteSummary> entries})? _indexCache;
  Future<List<ExampleRouteSummary>>? _indexInFlight;
  final Map<String, ({DateTime at, ExampleRoute route})> _routeCache = {};
  final Map<String, Future<ExampleRoute>> _routeInFlight = {};

  CuratedRoutesCatalogSource(
    this.source, {
    this.cacheTtl = const Duration(minutes: 30),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  @override
  CatalogSourceKind get kind => CatalogSourceKind.curatedRoutes;

  @visibleForTesting
  void clearCache() {
    _indexCache = null;
    _indexInFlight = null;
    _routeCache.clear();
    _routeInFlight.clear();
  }

  bool _isFresh(DateTime at) => _now().difference(at) < cacheTtl;

  Future<List<ExampleRouteSummary>> _getIndex() async {
    final cached = _indexCache;
    if (cached != null && _isFresh(cached.at)) return cached.entries;

    final pending = _indexInFlight;
    if (pending != null) return pending;

    final future = () async {
      try {
        final entries = await source.index();
        _indexCache = (at: _now(), entries: entries);
        return entries;
      } catch (err, st) {
        if (cached != null) return cached.entries;
        Error.throwWithStackTrace(err, st);
      } finally {
        _indexInFlight = null;
      }
    }();
    _indexInFlight = future;
    return future;
  }

  Future<ExampleRoute> _getRoute(String routeId) async {
    final cached = _routeCache[routeId];
    if (cached != null && _isFresh(cached.at)) return cached.route;

    final pending = _routeInFlight[routeId];
    if (pending != null) return pending;

    final future = () async {
      try {
        final route = await source.route(routeId);
        _routeCache[routeId] = (at: _now(), route: route);
        return route;
      } on ExampleRouteNotFoundException {
        _routeCache.remove(routeId);
        rethrow;
      } catch (err, st) {
        if (cached != null) return cached.route;
        Error.throwWithStackTrace(err, st);
      } finally {
        _routeInFlight.remove(routeId);
      }
    }();
    _routeInFlight[routeId] = future;
    return future;
  }

  static String catalogWorkId(String routeId) => '$idPrefix$routeId';

  static String? _resolveRouteId(String workId) {
    if (workId.startsWith(idPrefix)) {
      final stripped = workId.substring(idPrefix.length);
      return isExampleRouteId(stripped) ? stripped : null;
    }
    // Numeric IDs belong to Bangumi/Anitabi, so avoid issuing spurious route
    // fetches for them in composite lookups.
    if (int.tryParse(workId) == null && isExampleRouteId(workId)) {
      return workId;
    }
    return null;
  }

  CatalogWorkSummary _summaryToCatalog(ExampleRouteSummary summary) =>
      CatalogWorkSummary(
        workId: catalogWorkId(summary.id),
        title: summary.title,
        area: summary.area,
        coverUrl: summary.cover,
        spotCount: summary.places,
        source: CatalogSourceKind.curatedRoutes,
        hasDetails: true,
      );

  @override
  Future<List<CatalogWorkSummary>> searchWorks(
    String query, {
    int limit = 20,
  }) async {
    final normalizedQuery = normalizeCatalogQuery(query);
    if (normalizedQuery.isEmpty || limit <= 0) return const [];
    final entries = await _getIndex();

    final matches = <CatalogWorkSummary>[];
    for (final entry in entries) {
      final hit = normalizeCatalogQuery(entry.title).contains(normalizedQuery) ||
          (entry.description != null &&
              normalizeCatalogQuery(entry.description!).contains(normalizedQuery)) ||
          (entry.area != null &&
              normalizeCatalogQuery(entry.area!).contains(normalizedQuery)) ||
          entry.anime
              .any((a) => normalizeCatalogQuery(a).contains(normalizedQuery));
      if (!hit) continue;
      matches.add(_summaryToCatalog(entry));
      if (matches.length >= limit) break;
    }
    return matches;
  }

  @override
  Future<List<CatalogSpot>> getWorkSpots(String workId) async {
    final routeId = _resolveRouteId(workId);
    if (routeId == null) return const [];

    final ExampleRoute route;
    try {
      route = await _getRoute(routeId);
    } on ExampleRouteNotFoundException {
      return const [];
    }

    final spots = <CatalogSpot>[];
    var idx = 0;
    for (final place in route.places) {
      final firstFrame = place.frames.firstOrNull;
      spots.add(CatalogSpot(
        id: '${route.id}:$idx',
        workId: catalogWorkId(route.id),
        name: place.name,
        lat: place.lat,
        lng: place.lng,
        episode: firstFrame?.episode,
        seconds: firstFrame?.seconds,
        imageUrl: place.pictured.firstOrNull?.image ?? firstFrame?.image,
        mark: place.about,
        source: firstFrame?.source,
        sourceUrl: firstFrame?.sourceUrl,
      ));
      idx++;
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
    final summaries = await _getIndex();
    if (summaries.isEmpty) return const [];

    final loaded = await Future.wait(
      summaries.map((summary) async {
        try {
          return (summary: summary, route: await _getRoute(summary.id));
        } catch (_) {
          return null;
        }
      }),
    );

    final hits = <NearbyWorkHit>[];
    for (final item in loaded) {
      if (item == null) continue;
      final route = item.route;
      var matchedCount = 0;
      var minDistance = double.infinity;
      double nearestLat = 0;
      double nearestLng = 0;
      String? nearestSpotId;
      String? nearestSpotName;

      var idx = 0;
      for (final place in route.places) {
        final dist = haversineMeters(lat, lng, place.lat, place.lng);
        if (dist <= radiusMeters) {
          matchedCount++;
          if (dist < minDistance) {
            minDistance = dist;
            nearestLat = place.lat;
            nearestLng = place.lng;
            nearestSpotId = '${route.id}:$idx';
            nearestSpotName = place.name;
          }
        }
        idx++;
      }

      if (matchedCount > 0) {
        hits.add(NearbyWorkHit(
          work: _summaryToCatalog(item.summary),
          matchedSpotCount: matchedCount,
          minDistanceMeters: minDistance,
          nearestLat: nearestLat,
          nearestLng: nearestLng,
          nearestSpotId: nearestSpotId,
          nearestSpotName: nearestSpotName,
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
