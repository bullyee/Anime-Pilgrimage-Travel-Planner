import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:trip_planner/features/poi/services/anitabi_web_cache.dart';

import '../models/catalog_models.dart';

/// Reads lightweight 1°×1° spatial shards produced by `tool/build_catalog.py`
/// so nearby queries fetch only the covering map cell(s) instead of the entire
/// multi-megabyte `g.json`.
///
/// Every method gracefully returns `null` when the mirror is unreachable,
/// uncached, tampered (SHA-256 mismatch), or when a query covers too many cells,
/// letting [AnitabiCatalogSource] fall back transparently to `g.json`.
class SpatialGridClient {
  final http.Client client;
  final Uri mirrorRoot;
  final Future<Directory> Function()? cacheDir;
  final Duration indexMaxAge;
  final int maxCellsPerQuery;
  final Duration requestTimeout;
  final DateTime Function() _now;

  ({DateTime at, _GridIndex index})? _memIndex;
  final Map<String, _ParsedCell> _memCells = {};

  SpatialGridClient({
    required this.client,
    required Uri mirrorRoot,
    this.cacheDir,
    DateTime Function()? now,
    this.indexMaxAge = const Duration(hours: 24),
    this.maxCellsPerQuery = 25,
    this.requestTimeout = const Duration(seconds: 20),
  })  : mirrorRoot = _normalizeRoot(mirrorRoot),
        _now = now ?? DateTime.now;

  static Uri _normalizeRoot(Uri root) {
    final cleaned = root.toString().replaceAll(RegExp(r'/+$'), '');
    return Uri.parse(cleaned);
  }

  Uri _mirrorUri(String relativePath) =>
      Uri.parse('${mirrorRoot.toString()}/$relativePath');

  @visibleForTesting
  void clearCache() {
    _memIndex = null;
    _memCells.clear();
  }

  /// Computes the 1°×1° cell IDs (`"{floor(lat)}_{floor(lng)}"`) guaranteed to
  /// cover a circle of [radiusMeters] around (`lat`, `lng`).
  ///
  /// Returns `null` when the bounding box spans more than [maxCells] grid
  /// cells so callers fall back to scanning the full in-memory index.
  static List<String>? coveringCellIds({
    required double lat,
    required double lng,
    required double radiusMeters,
    int maxCells = 25,
  }) {
    if (radiusMeters <= 0 || maxCells <= 0) return const [];
    if (!lat.isFinite ||
        !lng.isFinite ||
        lat < -90 ||
        lat > 90 ||
        lng < -180 ||
        lng > 180) {
      return const [];
    }

    const metersPerDegLat = 111320.0;
    final latDelta = (radiusMeters / metersPerDegLat) * 1.05;
    final minLat = (lat - latDelta).clamp(-90.0, 90.0);
    final maxLat = (lat + latDelta).clamp(-90.0, 90.0);
    final minCellLat = minLat.floor();
    final maxCellLat = maxLat.floor();
    final latRows = maxCellLat - minCellLat + 1;

    final maxAbsLat = math.max(minLat.abs(), maxLat.abs()).clamp(0.0, 90.0);
    final cosLat = math.cos(maxAbsLat * math.pi / 180.0).abs();
    if (cosLat < 0.01) {
      return null;
    }

    final lngDelta = (radiusMeters / (metersPerDegLat * cosLat)) * 1.05;
    if (lngDelta * 2.0 >= 360.0) {
      return null;
    }

    final startCellLng = (lng - lngDelta).floor();
    final endCellLng = (lng + lngDelta).floor();
    final lngCols = endCellLng - startCellLng + 1;
    if (latRows * lngCols > maxCells) {
      return null;
    }

    final result = <String>[];
    final seen = <String>{};
    for (var cellLat = minCellLat; cellLat <= maxCellLat; cellLat++) {
      for (var rawLng = startCellLng; rawLng <= endCellLng; rawLng++) {
        var wrappedLng = (rawLng + 180) % 360;
        if (wrappedLng < 0) wrappedLng += 360;
        wrappedLng -= 180;
        final cid = '${cellLat}_$wrappedLng';
        if (seen.add(cid)) {
          result.add(cid);
        }
      }
    }
    return result;
  }

  /// Queries works having at least one spot within [radiusMeters] of
  /// (`lat`, `lng`), fetching only indexed non-empty covering cells.
  ///
  /// Returns `null` when the spatial mirror cannot serve this query safely
  /// (network failure, checksum mismatch, or radius covering > [maxCellsPerQuery]).
  Future<List<NearbyWorkHit>?> queryNearby({
    required double lat,
    required double lng,
    required double radiusMeters,
    int limit = 50,
  }) async {
    if (radiusMeters <= 0 || limit <= 0) return const [];
    final covering = coveringCellIds(
      lat: lat,
      lng: lng,
      radiusMeters: radiusMeters,
      maxCells: maxCellsPerQuery,
    );
    if (covering == null) return null;
    if (covering.isEmpty) return const [];

    final index = await _loadGridIndex();
    if (index == null) return null;

    final neededCells = [
      for (final cid in covering)
        if (index.cells.containsKey(cid)) cid,
    ];
    if (neededCells.isEmpty) return const [];

    final loaded = await Future.wait([
      for (final cid in neededCells)
        _loadCell(cid, index.version, index.cells[cid]!),
    ]);
    if (loaded.any((c) => c == null)) {
      return null;
    }

    final seenSpots = <String>{};
    final byWork = <String, _WorkHitAccumulator>{};

    for (final cell in loaded.cast<_ParsedCell>()) {
      for (final spot in cell.spots) {
        final dedupKey = '${spot.workId}\u0000${spot.spotId}';
        if (!seenSpots.add(dedupKey)) continue;

        final dist = haversineMeters(lat, lng, spot.lat, spot.lng);
        if (dist > radiusMeters) continue;

        final workMeta = cell.works[spot.workId];
        final acc = byWork.putIfAbsent(
          spot.workId,
          () => _WorkHitAccumulator(
            workId: spot.workId,
            title: workMeta?.title ?? spot.workId,
            localizedTitle: workMeta?.cnTitle,
            totalSpotCount: workMeta?.totalSpotCount,
          ),
        );
        acc.addHit(
          distanceMeters: dist,
          lat: spot.lat,
          lng: spot.lng,
          spotId: spot.spotId,
        );
      }
    }

    final hits = [for (final acc in byWork.values) acc.toHit()];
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

  Future<_GridIndex?> _loadGridIndex() async {
    final mem = _memIndex;
    if (mem != null && _now().difference(mem.at) < indexMaxAge) {
      return mem.index;
    }

    final dir = !kIsWeb && cacheDir != null ? await cacheDir!() : null;
    if (dir == null) {
      const webKey = 'spatial_grid_index.json';
      final cachedBody = await AnitabiWebCache.get(webKey);
      final cachedAt = await AnitabiWebCache.timestamp(webKey);
      if (cachedBody != null &&
          cachedAt != null &&
          _now().difference(cachedAt) < indexMaxAge) {
        final parsed = _parseGridIndex(cachedBody);
        if (parsed != null) {
          _memIndex = (at: cachedAt, index: parsed);
          return parsed;
        }
      }

      final fetched = await _fetchText('spatial/grid_index.json');
      if (fetched != null) {
        final parsed = _parseGridIndex(fetched);
        if (parsed != null) {
          final now = _now();
          _memIndex = (at: now, index: parsed);
          await AnitabiWebCache.put(webKey, fetched, now);
          return parsed;
        }
      }

      if (mem != null) return mem.index;
      if (cachedBody != null) return _parseGridIndex(cachedBody);
      return null;
    }

    final file = File(p.join(dir.path, 'spatial_grid_index.json'));
    if (await file.exists() &&
        _now().difference(await file.lastModified()) < indexMaxAge) {
      final parsed = _parseGridIndex(await file.readAsString());
      if (parsed != null) {
        _memIndex = (at: _now(), index: parsed);
        return parsed;
      }
    }

    final fetchedBytes = await _fetchBytes('spatial/grid_index.json');
    if (fetchedBytes != null) {
      final parsed = _parseGridIndex(utf8.decode(fetchedBytes));
      if (parsed != null) {
        await file.writeAsBytes(fetchedBytes, flush: true);
        _memIndex = (at: _now(), index: parsed);
        return parsed;
      }
    }

    if (await file.exists()) {
      return _parseGridIndex(await file.readAsString());
    }
    return mem?.index;
  }

  Future<_ParsedCell?> _loadCell(
    String cellId,
    String version,
    _GridCellMeta meta,
  ) async {
    final memKey = '$cellId.$version';
    final inMem = _memCells[memKey];
    if (inMem != null) return inMem;

    final dir = !kIsWeb && cacheDir != null ? await cacheDir!() : null;
    if (dir == null) {
      final webKey = 'spatial_cell_$memKey.json';
      final cached = await AnitabiWebCache.get(webKey);
      if (cached != null) {
        final bytes = utf8.encode(cached);
        if (_checksumMatches(bytes, meta.sha256)) {
          final parsed = _parseCell(cached);
          if (parsed != null) {
            _memCells[memKey] = parsed;
            return parsed;
          }
        }
      }

      final fetchedBytes = await _fetchBytes('spatial/cells/$cellId.json');
      if (fetchedBytes == null || !_checksumMatches(fetchedBytes, meta.sha256)) {
        return null;
      }
      final body = utf8.decode(fetchedBytes);
      final parsed = _parseCell(body);
      if (parsed == null) return null;
      _memCells
        ..removeWhere((k, _) => k.startsWith('$cellId.'))
        ..[memKey] = parsed;
      await AnitabiWebCache.put(webKey, body, _now());
      return parsed;
    }

    final file = File(p.join(dir.path, 'spatial_cell_$memKey.json'));
    if (await file.exists()) {
      final cachedBytes = await file.readAsBytes();
      if (_checksumMatches(cachedBytes, meta.sha256)) {
        final parsed = _parseCell(utf8.decode(cachedBytes));
        if (parsed != null) {
          _memCells[memKey] = parsed;
          return parsed;
        }
      }
    }

    final fetchedBytes = await _fetchBytes('spatial/cells/$cellId.json');
    if (fetchedBytes == null || !_checksumMatches(fetchedBytes, meta.sha256)) {
      return null;
    }
    final parsed = _parseCell(utf8.decode(fetchedBytes));
    if (parsed == null) return null;

    final fileName = p.basename(file.path);
    try {
      await for (final old in dir.list()) {
        final name = p.basename(old.path);
        if (old is File &&
            name != fileName &&
            name.startsWith('spatial_cell_$cellId.') &&
            name.endsWith('.json')) {
          await old.delete();
        }
      }
    } catch (_) {
      // Best-effort pruning of superseded cell shards.
    }

    await file.writeAsBytes(fetchedBytes, flush: true);
    _memCells
      ..removeWhere((k, _) => k.startsWith('$cellId.'))
      ..[memKey] = parsed;
    return parsed;
  }

  static bool _checksumMatches(List<int> bytes, String? expectedSha256) {
    if (expectedSha256 == null || expectedSha256.isEmpty) return true;
    return sha256.convert(bytes).toString().toLowerCase() ==
        expectedSha256.toLowerCase();
  }

  Future<List<int>?> _fetchBytes(String relativePath) async {
    try {
      final resp =
          await client.get(_mirrorUri(relativePath)).timeout(requestTimeout);
      if (resp.statusCode != 200) return null;
      return resp.bodyBytes;
    } catch (_) {
      return null;
    }
  }

  Future<String?> _fetchText(String relativePath) async {
    final bytes = await _fetchBytes(relativePath);
    if (bytes == null) return null;
    try {
      return utf8.decode(bytes);
    } catch (_) {
      return null;
    }
  }
}

class _GridCellMeta {
  final String? sha256;

  const _GridCellMeta({this.sha256});
}

class _GridIndex {
  final String version;
  final Map<String, _GridCellMeta> cells;

  const _GridIndex({required this.version, required this.cells});
}

_GridIndex? _parseGridIndex(String body) {
  try {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) return null;
    final schema = decoded['schema'];
    if (schema != 1) return null;
    final version = (decoded['version'] ?? '0').toString();
    final rawCells = decoded['cells'];
    if (rawCells is! Map<String, dynamic>) return null;

    final cells = <String, _GridCellMeta>{};
    for (final entry in rawCells.entries) {
      final val = entry.value;
      if (val is! Map<String, dynamic>) continue;
      final hash = val['sha256'];
      cells[entry.key] = _GridCellMeta(
        sha256: hash is String && hash.isNotEmpty ? hash : null,
      );
    }
    return _GridIndex(version: version, cells: cells);
  } catch (_) {
    return null;
  }
}

class _CellWorkMeta {
  final String title;
  final String? cnTitle;
  final int? totalSpotCount;

  const _CellWorkMeta({
    required this.title,
    this.cnTitle,
    this.totalSpotCount,
  });
}

class _CellSpot {
  final String workId;
  final String spotId;
  final double lat;
  final double lng;

  const _CellSpot({
    required this.workId,
    required this.spotId,
    required this.lat,
    required this.lng,
  });
}

class _ParsedCell {
  final Map<String, _CellWorkMeta> works;
  final List<_CellSpot> spots;

  const _ParsedCell({required this.works, required this.spots});
}

_ParsedCell? _parseCell(String body) {
  try {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) return null;
    if (decoded['schema'] != 1) return null;

    final works = <String, _CellWorkMeta>{};
    final rawWorks = decoded['works'];
    if (rawWorks is Map<String, dynamic>) {
      for (final entry in rawWorks.entries) {
        final v = entry.value;
        if (v is! Map<String, dynamic>) continue;
        final t = v['t'] is String && (v['t'] as String).trim().isNotEmpty
            ? (v['t'] as String).trim()
            : entry.key;
        final cn = v['cn'] is String && (v['cn'] as String).trim().isNotEmpty
            ? (v['cn'] as String).trim()
            : null;
        final n = v['n'] is num ? (v['n'] as num).toInt() : null;
        works[entry.key] = _CellWorkMeta(
          title: t,
          cnTitle: cn,
          totalSpotCount: n,
        );
      }
    }

    final spots = <_CellSpot>[];
    final rawSpots = decoded['spots'];
    if (rawSpots is List<dynamic>) {
      for (final item in rawSpots) {
        if (item is! List || item.length < 4) continue;
        final rawLat = item[2];
        final rawLng = item[3];
        if (rawLat is! num || rawLng is! num) continue;
        final lat = rawLat.toDouble();
        final lng = rawLng.toDouble();
        if (lat < -90 || lat > 90 || lng < -180 || lng > 180) continue;
        spots.add(_CellSpot(
          workId: item[0].toString(),
          spotId: item[1].toString(),
          lat: lat,
          lng: lng,
        ));
      }
    }
    return _ParsedCell(works: works, spots: spots);
  } catch (_) {
    return null;
  }
}

class _WorkHitAccumulator {
  final String workId;
  final String title;
  final String? localizedTitle;
  final int? totalSpotCount;

  int matchedSpotCount = 0;
  double minDistance = double.infinity;
  double nearestLat = 0;
  double nearestLng = 0;
  String? nearestSpotId;

  _WorkHitAccumulator({
    required this.workId,
    required this.title,
    this.localizedTitle,
    this.totalSpotCount,
  });

  void addHit({
    required double distanceMeters,
    required double lat,
    required double lng,
    required String spotId,
  }) {
    matchedSpotCount++;
    if (distanceMeters < minDistance) {
      minDistance = distanceMeters;
      nearestLat = lat;
      nearestLng = lng;
      nearestSpotId = spotId;
    }
  }

  NearbyWorkHit toHit() => NearbyWorkHit(
        work: CatalogWorkSummary(
          workId: workId,
          title: title,
          localizedTitle: localizedTitle,
          spotCount: totalSpotCount,
          source: CatalogSourceKind.anitabi,
          hasDetails: true,
        ),
        matchedSpotCount: matchedSpotCount,
        minDistanceMeters: minDistance,
        nearestLat: nearestLat,
        nearestLng: nearestLng,
        nearestSpotId: nearestSpotId,
      );
}
