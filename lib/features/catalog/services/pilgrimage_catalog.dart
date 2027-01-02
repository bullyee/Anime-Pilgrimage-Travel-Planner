import 'dart:math' as math;

import '../models/catalog_models.dart';

/// Backend-agnostic interface for discovering pilgrimage works and spots.
abstract interface class PilgrimageCatalogSource {
  CatalogSourceKind get kind;

  /// Searches works matching [query] (title, localized title, area, etc.).
  Future<List<CatalogWorkSummary>> searchWorks(String query, {int limit = 20});

  /// Loads canonical spots for [workId], or empty list if this source does not
  /// carry that work.
  Future<List<CatalogSpot>> getWorkSpots(String workId);

  /// Queries works having at least one spot within [radiusMeters] of
  /// (`lat`, `lng`), ordered by nearest spot distance ascending.
  Future<List<NearbyWorkHit>> queryNearby({
    required double lat,
    required double lng,
    required double radiusMeters,
    int limit = 50,
  });
}

/// Fault-tolerant aggregator combining multiple [PilgrimageCatalogSource]s.
///
/// Partial backend outages are tolerated: as long as at least one source
/// responds, merged results from the healthy sources are returned. If *every*
/// source throws (and there are sources configured), the first error is
/// rethrown so callers can distinguish offline failure from genuine empty
/// matches.
class CompositePilgrimageCatalog implements PilgrimageCatalogSource {
  final List<PilgrimageCatalogSource> sources;

  const CompositePilgrimageCatalog(this.sources);

  @override
  CatalogSourceKind get kind => CatalogSourceKind.anitabi;

  @override
  Future<List<CatalogWorkSummary>> searchWorks(
    String query, {
    int limit = 20,
  }) async {
    if (sources.isEmpty || limit <= 0) return const [];

    final merged = <String, CatalogWorkSummary>{};
    final order = <String>[];
    Object? firstError;
    StackTrace? firstStackTrace;
    var successes = 0;

    final settled = await Future.wait(
      sources.map((s) async {
        try {
          return (
            data: await s.searchWorks(query, limit: limit),
            err: null,
            st: null,
          );
        } catch (err, st) {
          return (data: null, err: err, st: st);
        }
      }),
    );

    for (final item in settled) {
      if (item.err != null) {
        if (firstError == null) {
          firstError = item.err;
          firstStackTrace = item.st;
        }
        continue;
      }
      successes++;
      for (final summary in item.data!) {
        final existing = merged[summary.workId];
        if (existing == null) {
          merged[summary.workId] = summary;
          order.add(summary.workId);
        } else {
          merged[summary.workId] = existing.mergeWith(summary);
        }
      }
    }

    if (successes == 0 && firstError != null) {
      Error.throwWithStackTrace(firstError, firstStackTrace!);
    }

    final list = [for (final id in order) merged[id]!];
    if (list.length <= limit) return list;
    return list.sublist(0, limit);
  }

  @override
  Future<List<CatalogSpot>> getWorkSpots(String workId) async {
    if (sources.isEmpty) return const [];
    Object? firstError;
    StackTrace? firstStackTrace;

    for (final source in sources) {
      try {
        final spots = await source.getWorkSpots(workId);
        if (spots.isNotEmpty) return spots;
      } catch (err, st) {
        if (firstError == null) {
          firstError = err;
          firstStackTrace = st;
        }
      }
    }

    // If no source carried spots for [workId] and at least one source failed,
    // surface the error rather than misreporting an outage as "0 spots".
    if (firstError != null) {
      Error.throwWithStackTrace(firstError, firstStackTrace!);
    }
    return const [];
  }

  @override
  Future<List<NearbyWorkHit>> queryNearby({
    required double lat,
    required double lng,
    required double radiusMeters,
    int limit = 50,
  }) async {
    if (sources.isEmpty || radiusMeters <= 0 || limit <= 0) {
      return const [];
    }

    final byWork = <String, NearbyWorkHit>{};
    Object? firstError;
    StackTrace? firstStackTrace;
    var successes = 0;

    final settled = await Future.wait(
      sources.map((s) async {
        try {
          return (
            data: await s.queryNearby(
              lat: lat,
              lng: lng,
              radiusMeters: radiusMeters,
              limit: limit,
            ),
            err: null,
            st: null,
          );
        } catch (err, st) {
          return (data: null, err: err, st: st);
        }
      }),
    );

    for (final item in settled) {
      if (item.err != null) {
        if (firstError == null) {
          firstError = item.err;
          firstStackTrace = item.st;
        }
        continue;
      }
      successes++;
      for (final hit in item.data!) {
        final prev = byWork[hit.work.workId];
        if (prev == null) {
          byWork[hit.work.workId] = hit;
        } else {
          final closer =
              hit.minDistanceMeters < prev.minDistanceMeters ? hit : prev;
          byWork[hit.work.workId] = NearbyWorkHit(
            work: prev.work.mergeWith(hit.work),
            matchedSpotCount:
                math.max(prev.matchedSpotCount, hit.matchedSpotCount),
            minDistanceMeters: closer.minDistanceMeters,
            nearestLat: closer.nearestLat,
            nearestLng: closer.nearestLng,
            nearestSpotId: closer.nearestSpotId ?? prev.nearestSpotId,
            nearestSpotName: closer.nearestSpotName ?? prev.nearestSpotName,
          );
        }
      }
    }

    if (successes == 0 && firstError != null) {
      Error.throwWithStackTrace(firstError, firstStackTrace!);
    }

    final sorted = byWork.values.toList()
      ..sort((a, b) {
        final byDist = a.minDistanceMeters.compareTo(b.minDistanceMeters);
        if (byDist != 0) return byDist;
        final byCount = b.matchedSpotCount.compareTo(a.matchedSpotCount);
        if (byCount != 0) return byCount;
        return a.work.title.compareTo(b.work.title);
      });

    if (sorted.length <= limit) return sorted;
    return sorted.sublist(0, limit);
  }
}
