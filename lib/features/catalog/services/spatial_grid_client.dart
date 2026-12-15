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
  final Duration failureCooldown;
  final int maxCellsPerQuery;
  final Duration requestTimeout;
  final DateTime Function() _now;

  ({DateTime at, _GridIndex index})? _memIndex;
  DateTime? _indexUnavailableUntil;
  final Map<String, _ParsedCell> _memCells = {};

  SpatialGridClient({
    required this.client,
    required Uri mirrorRoot,
    this.cacheDir,
    DateTime Function()? now,
    this.indexMaxAge = const Duration(hours: 24),
    this.failureCooldown = const Duration(minutes: 5),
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
    _indexUnavailableUntil = null;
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

    var index = await _loadGridIndex();
    if (index == null) return null;

    var neededCells = [
      for (final cid in covering)
        if (index.cells.containsKey(cid)) cid,
    ];
    if (neededCells.isEmpty) return const [];

    var loaded = await Future.wait([
      for (final cid in neededCells)
        _loadCell(cid, index.version, index.cells[cid]!),
    ]);
    if (loaded.any((r) => r.mismatch)) {
      final previous = index;
      final refreshed = await _loadGridIndex(forceRefresh: true);
      final changed = refreshed != null &&
          (refreshed.version != previous.version ||
              covering.any(
                (cid) =>
                    refreshed.cells[cid]?.sha256 !=
                    previous.cells[cid]?.sha256,
              ));
      if (!changed) return null;
      index = refreshed;
      neededCells = [
        for (final cid in covering)
          if (index.cells.containsKey(cid)) cid,
      ];
      if (neededCells.isEmpty) return const [];
      loaded = await Future.wait([
        for (final cid in neededCells)
          _loadCell(cid, index.version, index.cells[cid]!),
      ]);
    }
    if (loaded.any((r) => r.cell == null)) {
      return null;
    }

    final seenSpots = <String>{};
    final byWork = <String, _WorkHitAccumulator>{};

    for (final result in loaded) {
      final cell = result.cell!;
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

  Future<_GridIndex?> _loadGridIndex({bool forceRefresh = false}) async {
    final mem = _memIndex;
    if (!forceRefresh &&
        mem != null &&
        _now().difference(mem.at) < indexMaxAge) {
      return mem.index;
    }
    if (!forceRefresh &&
        _indexUnavailableUntil != null &&
        _now().isBefore(_indexUnavailableUntil!)) {
      return null;
    }

    Directory? dir;
    if (!kIsWeb && cacheDir != null) {
      try {
        dir = await cacheDir!();
      } catch (_) {
        dir = null;
      }
    }

    if (dir == null) {
      const webKey = 'spatial_grid_index.json';
      String? cachedBody;
      if (!forceRefresh) {
        cachedBody = await AnitabiWebCache.get(webKey);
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
      }

      final fetched = await _fetchText('spatial/grid_index.json');
      if (fetched != null) {
        final parsed = _parseGridIndex(fetched);
        if (parsed != null) {
          final now = _now();
          _indexUnavailableUntil = null;
          _memIndex = (at: now, index: parsed);
          try {
            await AnitabiWebCache.put(webKey, fetched, now);
          } catch (_) {}
          return parsed;
        }
      }

      if (forceRefresh) return null;
      if (mem != null) return mem.index;
      if (cachedBody != null) {
        final stale = _parseGridIndex(cachedBody);
        if (stale != null) return stale;
      }
      _indexUnavailableUntil = _now().add(failureCooldown);
      return null;
    }

    final file = File(p.join(dir.path, 'spatial_grid_index.json'));
    if (!forceRefresh) {
      final modified = await _safeLastModified(file);
      if (modified != null && _now().difference(modified) < indexMaxAge) {
        final raw = await _safeReadString(file);
        final parsed = raw == null ? null : _parseGridIndex(raw);
        if (parsed != null) {
          _memIndex = (at: modified, index: parsed);
          return parsed;
        }
      }
    }

    final fetchedBytes = await _fetchBytes('spatial/grid_index.json');
    if (fetchedBytes != null) {
      final decoded = _tryDecodeUtf8(fetchedBytes);
      final parsed = decoded == null ? null : _parseGridIndex(decoded);
      if (parsed != null) {
        _indexUnavailableUntil = null;
        await _writeBytesAtomic(file, fetchedBytes);
        _memIndex = (at: _now(), index: parsed);
        return parsed;
      }
    }

    if (forceRefresh) return null;
    final staleRaw = await _safeReadString(file);
    final staleParsed = staleRaw == null ? null : _parseGridIndex(staleRaw);
    if (staleParsed != null) return staleParsed;
    if (mem != null) return mem.index;
    _indexUnavailableUntil = _now().add(failureCooldown);
    return null;
  }

  static bool _cellVersionMatches(_ParsedCell parsed, String expectedVersion) =>
      parsed.version == null || parsed.version == expectedVersion;

  Future<({_ParsedCell? cell, bool mismatch})> _loadCell(
    String cellId,
    String version,
    _GridCellMeta meta,
  ) async {
    final memKey = '$cellId.$version';
    final inMem = _memCells[memKey];
    if (inMem != null && _cellVersionMatches(inMem, version)) {
      return (cell: inMem, mismatch: false);
    }

    Directory? dir;
    if (!kIsWeb && cacheDir != null) {
      try {
        dir = await cacheDir!();
      } catch (_) {
        dir = null;
      }
    }

    if (dir == null) {
      final webKey = 'spatial_cell_$memKey.json';
      final cached = await AnitabiWebCache.get(webKey);
      if (cached != null) {
        final bytes = utf8.encode(cached);
        if (_checksumMatches(bytes, meta.sha256)) {
          final parsed = _parseCell(cached);
          if (parsed != null && _cellVersionMatches(parsed, version)) {
            _memCells[memKey] = parsed;
            return (cell: parsed, mismatch: false);
          }
        }
      }

      final fetchedBytes = await _fetchBytes('spatial/cells/$cellId.json');
      if (fetchedBytes == null) return (cell: null, mismatch: false);
      if (!_checksumMatches(fetchedBytes, meta.sha256)) {
        return (cell: null, mismatch: true);
      }
      final body = _tryDecodeUtf8(fetchedBytes);
      final parsed = body == null ? null : _parseCell(body);
      if (parsed == null) return (cell: null, mismatch: false);
      if (!_cellVersionMatches(parsed, version)) {
        return (cell: null, mismatch: true);
      }
      _memCells
        ..removeWhere((k, _) => k.startsWith('$cellId.'))
        ..[memKey] = parsed;
      try {
        await AnitabiWebCache.put(webKey, body!, _now());
      } catch (_) {}
      return (cell: parsed, mismatch: false);
    }

    final file = File(p.join(dir.path, 'spatial_cell_$memKey.json'));
    final cachedBytes = await _safeReadBytes(file);
    if (cachedBytes != null && _checksumMatches(cachedBytes, meta.sha256)) {
      final decoded = _tryDecodeUtf8(cachedBytes);
      final parsed = decoded == null ? null : _parseCell(decoded);
      if (parsed != null && _cellVersionMatches(parsed, version)) {
        _memCells[memKey] = parsed;
        return (cell: parsed, mismatch: false);
      }
    }

    final fetchedBytes = await _fetchBytes('spatial/cells/$cellId.json');
    if (fetchedBytes == null) return (cell: null, mismatch: false);
    if (!_checksumMatches(fetchedBytes, meta.sha256)) {
      return (cell: null, mismatch: true);
    }
    final decoded = _tryDecodeUtf8(fetchedBytes);
    final parsed = decoded == null ? null : _parseCell(decoded);
    if (parsed == null) return (cell: null, mismatch: false);
    if (!_cellVersionMatches(parsed, version)) {
      return (cell: null, mismatch: true);
    }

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

    await _writeBytesAtomic(file, fetchedBytes);
    _memCells
      ..removeWhere((k, _) => k.startsWith('$cellId.'))
      ..[memKey] = parsed;
    return (cell: parsed, mismatch: false);
  }

  static String? _tryDecodeUtf8(List<int> bytes) {
    try {
      return utf8.decode(bytes);
    } catch (_) {
      return null;
    }
  }

  static Future<DateTime?> _safeLastModified(File file) async {
    try {
      if (!await file.exists()) return null;
      return await file.lastModified();
    } catch (_) {
      return null;
    }
  }

  static Future<String?> _safeReadString(File file) async {
    try {
      if (!await file.exists()) return null;
      return await file.readAsString();
    } catch (_) {
      return null;
    }
  }

  static Future<List<int>?> _safeReadBytes(File file) async {
    try {
      if (!await file.exists()) return null;
      return await file.readAsBytes();
    } catch (_) {
      return null;
    }
  }

  static Future<void> _writeBytesAtomic(File target, List<int> bytes) async {
    final tmp = File('${target.path}.${DateTime.now().microsecondsSinceEpoch}.tmp');
    try {
      if (!await target.parent.exists()) {
        await target.parent.create(recursive: true);
      }
      await tmp.writeAsBytes(bytes, flush: true);
      await tmp.rename(target.path);
    } catch (_) {
      try {
        if (await tmp.exists()) await tmp.delete();
      } catch (_) {}
    }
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
  final String? version;
  final Map<String, _CellWorkMeta> works;
  final List<_CellSpot> spots;

  const _ParsedCell({
    this.version,
    required this.works,
    required this.spots,
  });
}

_ParsedCell? _parseCell(String body) {
  try {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) return null;
    if (decoded['schema'] != 1) return null;
    final rawVer = decoded['version'];
    final trimmedVer = rawVer?.toString().trim();
    final version =
        (trimmedVer != null && trimmedVer.isNotEmpty) ? trimmedVer : null;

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
    return _ParsedCell(version: version, works: works, spots: spots);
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
