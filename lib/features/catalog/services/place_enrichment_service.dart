import 'dart:collection';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import '../models/place_enrichment.dart';

/// On-demand, multi-source enricher combining OpenStreetMap Nominatim (ODbL),
/// Wikidata labels (CC0), and first-party [CatalogSpotOverride]s.
///
/// Queries are strictly on-demand (single spot lookup), rate-limited to stay
/// polite to Nominatim's 1 req/sec policy, coalesced across concurrent callers,
/// cached in memory, and resilient on partial/offline failures.
class PlaceEnrichmentService {
  static const String userAgent =
      'trip_planner (+https://github.com/bullyee/trip_planner)';
  static const Duration nominatimMinGap = Duration(seconds: 1);

  final http.Client client;
  final Duration cacheTtl;
  final int maxCacheEntries;
  final Duration requestTimeout;
  final DateTime Function() _now;
  final Future<void> Function(Duration) _delay;

  final LinkedHashMap<String, EnrichedPlaceDetails> _cache = LinkedHashMap();
  final Map<String, Future<EnrichedPlaceDetails>> _inFlight = {};
  DateTime? _lastNominatimAt;

  static final RegExp _qidRegex = RegExp(r'^Q\d+$');

  Future<void> _nominatimChain = Future<void>.value();

  PlaceEnrichmentService({
    required this.client,
    this.cacheTtl = const Duration(days: 7),
    this.maxCacheEntries = 200,
    this.requestTimeout = const Duration(seconds: 10),
    DateTime Function()? now,
    Future<void> Function(Duration)? delay,
  })  : _now = now ?? DateTime.now,
        _delay = delay ?? Future<void>.delayed;

  /// Enriches a single spot with OSM metadata, optional Wikidata multilingual
  /// labels, and any first-party [override] (which always takes precedence).
  Future<EnrichedPlaceDetails> enrichSpot({
    required String spotKey,
    required double lat,
    required double lng,
    String? name,
    CatalogSpotOverride? override,
  }) async {
    final cached = _cache[spotKey];
    if (cached != null && _now().difference(cached.fetchedAt) < cacheTtl) {
      // Refresh LRU position.
      _cache.remove(spotKey);
      _cache[spotKey] = cached;
      return cached.withOverride(override);
    }

    final existing = _inFlight[spotKey];
    if (existing != null) {
      final base = await existing;
      return base.withOverride(override);
    }

    final future = _fetchBaseDetails(
      spotKey: spotKey,
      lat: lat,
      lng: lng,
      fallbackName: name,
    ).whenComplete(() {
      // Block body avoids returning the removed Future (which would self-deadlock
      // whenComplete!).
      _inFlight.remove(spotKey);
    });

    _inFlight[spotKey] = future;
    final base = await future;
    return base.withOverride(override);
  }

  /// Fetches optional first-party `overrides.json` from [mirrorRoot], returning
  /// [CatalogOverrides.empty] when disabled, absent (404), or unreachable.
  static Future<CatalogOverrides> fetchCatalogOverrides({
    required http.Client client,
    Uri? mirrorRoot,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    if (mirrorRoot == null) return CatalogOverrides.empty;
    final cleanRoot = mirrorRoot.toString().replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.parse('$cleanRoot/overrides.json');
    try {
      final resp = await client.get(
        uri,
        headers: {
          if (!kIsWeb) 'User-Agent': userAgent,
          'Accept': 'application/json',
        },
      ).timeout(timeout);
      if (resp.statusCode != 200) return CatalogOverrides.empty;
      final decoded = jsonDecode(utf8.decode(resp.bodyBytes));
      if (decoded is! Map<String, dynamic>) return CatalogOverrides.empty;
      return CatalogOverrides.fromJson(decoded);
    } catch (_) {
      return CatalogOverrides.empty;
    }
  }

  Future<EnrichedPlaceDetails> _fetchBaseDetails({
    required String spotKey,
    required double lat,
    required double lng,
    String? fallbackName,
  }) async {
    final osm = await _queryNominatim(lat, lng);
    final sources = <String>[];
    String? nameZhHant;
    String? nameZhHans;
    String? nameJa;
    String? nameEn;
    String? category;
    String? openingHours;
    String? address;
    String? prefecture;
    String? city;
    String? countryCode;
    String? website;
    String? wikidataId;
    String? wikipediaUrl;
    String? osmId;

    if (osm != null) {
      sources.add('osm');
      final namedetails = osm['namedetails'];
      if (namedetails is Map) {
        nameZhHant = _firstNonEmpty(namedetails, [
          'name:zh-Hant',
          'name:zh-TW',
          'name:zh-HK',
        ]);
        nameZhHans = _firstNonEmpty(namedetails, [
          'name:zh-Hans',
          'name:zh-CN',
          'name:zh',
        ]);
        nameJa = _firstNonEmpty(namedetails, ['name:ja', 'name']);
        nameEn = _firstNonEmpty(namedetails, ['name:en']);
      }
      nameJa ??= _nonEmpty(osm['name']);

      final extratags = osm['extratags'];
      final extMap = extratags is Map ? extratags : const {};
      openingHours = _nonEmpty(extMap['opening_hours']);
      website = _nonEmpty(extMap['website']) ?? _nonEmpty(extMap['url']);
      final rawWikidata = _nonEmpty(extMap['wikidata']);
      if (rawWikidata != null && _qidRegex.hasMatch(rawWikidata)) {
        wikidataId = rawWikidata;
      }
      wikipediaUrl = _wikipediaUrl(_nonEmpty(extMap['wikipedia']));

      category = _mapOsmCategory(
        osmCategory: _nonEmpty(osm['category']),
        osmType: _nonEmpty(osm['type']),
        religion: _nonEmpty(extMap['religion']),
      );

      address = _nonEmpty(osm['display_name']);
      final addr = osm['address'];
      if (addr is Map) {
        prefecture = _firstNonEmpty(addr, ['province', 'state', 'region']);
        city = _firstNonEmpty(
          addr,
          ['city', 'town', 'village', 'city_district', 'suburb', 'county'],
        );
        countryCode = _nonEmpty(addr['country_code'])?.toUpperCase();
      }

      final osmTypePrefix = switch (_nonEmpty(osm['osm_type'])) {
        'node' => 'N',
        'way' => 'W',
        'relation' => 'R',
        _ => null,
      };
      final rawOsmId = osm['osm_id'];
      if (osmTypePrefix != null && rawOsmId != null) {
        osmId = '$osmTypePrefix$rawOsmId';
      }
    }

    if (wikidataId != null && (nameZhHant == null || nameEn == null)) {
      final wd = await _queryWikidataLabels(wikidataId);
      if (wd != null && wd.isNotEmpty) {
        sources.add('wikidata');
        nameZhHant ??= wd['zh-hant'] ?? wd['zh-tw'];
        nameZhHans ??= wd['zh-hans'] ?? wd['zh'];
        nameJa ??= wd['ja'];
        nameEn ??= wd['en'];
      }
    }

    nameJa ??= _nonEmpty(fallbackName);

    final details = EnrichedPlaceDetails(
      spotKey: spotKey,
      nameZhHant: nameZhHant,
      nameZhHans: nameZhHans,
      nameJa: nameJa,
      nameEn: nameEn,
      category: category,
      openingHours: openingHours,
      address: address,
      prefecture: prefecture,
      city: city,
      countryCode: countryCode,
      website: website,
      wikidataId: wikidataId,
      wikipediaUrl: wikipediaUrl,
      osmId: osmId,
      sources: List<String>.unmodifiable(sources),
      fetchedAt: _now(),
    );

    if (sources.isNotEmpty) {
      if (_cache.length >= maxCacheEntries) {
        _cache.remove(_cache.keys.first);
      }
      _cache[spotKey] = details;
    }
    return details;
  }

  Future<Map<String, dynamic>?> _queryNominatim(double lat, double lng) async {
    try {
      await _waitForNominatimSlot();
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'jsonv2',
        'lat': lat.toStringAsFixed(6),
        'lon': lng.toStringAsFixed(6),
        'zoom': '18',
        'addressdetails': '1',
        'extratags': '1',
        'namedetails': '1',
        'accept-language': 'zh-TW,zh-HK,zh,ja,en',
      });
      final resp = await client.get(
        uri,
        headers: {
          if (!kIsWeb) 'User-Agent': userAgent,
          'Accept': 'application/json',
        },
      ).timeout(requestTimeout);
      if (resp.statusCode != 200) return null;
      final decoded = jsonDecode(utf8.decode(resp.bodyBytes));
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  // Serializes Nominatim requests so concurrent first-time calls never violate
  // the 1 req/sec limit even across different spotKeys.
  Future<void> _waitForNominatimSlot() {
    final run = _nominatimChain.then((_) async {
      final last = _lastNominatimAt;
      if (last != null) {
        final remaining = nominatimMinGap - _now().difference(last);
        if (remaining > Duration.zero) {
          await _delay(remaining);
        }
      }
      _lastNominatimAt = _now();
    });
    _nominatimChain = run.catchError((_) {});
    return run;
  }

  Future<Map<String, String>?> _queryWikidataLabels(String qid) async {
    try {
      final uri = Uri.https('www.wikidata.org', '/w/api.php', {
        'action': 'wbgetentities',
        'ids': qid,
        'props': 'labels',
        'languages': 'zh-hant|zh-tw|zh-hans|zh|ja|en',
        'format': 'json',
        'origin': '*',
      });
      final resp = await client.get(
        uri,
        headers: {
          if (!kIsWeb) 'User-Agent': userAgent,
          'Accept': 'application/json',
        },
      ).timeout(requestTimeout);
      if (resp.statusCode != 200) return null;
      final decoded = jsonDecode(utf8.decode(resp.bodyBytes));
      if (decoded is! Map<String, dynamic>) return null;
      final entities = decoded['entities'];
      if (entities is! Map) return null;
      final entity = entities[qid];
      if (entity is! Map) return null;
      final labels = entity['labels'];
      if (labels is! Map) return null;

      final out = <String, String>{};
      for (final lang in ['zh-hant', 'zh-tw', 'zh-hans', 'zh', 'ja', 'en']) {
        final item = labels[lang];
        if (item is Map) {
          final val = _nonEmpty(item['value']);
          if (val != null) out[lang] = val;
        }
      }
      return out;
    } catch (_) {
      return null;
    }
  }

  static String? _nonEmpty(dynamic val) {
    if (val is! String) return null;
    final trimmed = val.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static String? _firstNonEmpty(Map<dynamic, dynamic> map, List<String> keys) {
    for (final k in keys) {
      final v = _nonEmpty(map[k]);
      if (v != null) return v;
    }
    return null;
  }

  static String? _wikipediaUrl(String? raw) {
    if (raw == null) return null;
    final colon = raw.indexOf(':');
    if (colon <= 0 || colon >= raw.length - 1) return null;
    final lang = raw.substring(0, colon);
    final title = raw.substring(colon + 1).replaceAll(' ', '_');
    return 'https://$lang.wikipedia.org/wiki/${Uri.encodeComponent(title)}';
  }

  static String? _mapOsmCategory({
    String? osmCategory,
    String? osmType,
    String? religion,
  }) {
    final t = osmType?.toLowerCase() ?? '';
    final c = osmCategory?.toLowerCase() ?? '';
    final r = religion?.toLowerCase() ?? '';

    if (t == 'place_of_worship' || c == 'place_of_worship') {
      if (r == 'shinto') return 'shrine';
      if (r == 'buddhist') return 'temple';
      return 'landmark';
    }
    if (c == 'railway' ||
        t == 'station' ||
        t == 'halt' ||
        t == 'tram_stop' ||
        t == 'subway_entrance') {
      return 'station';
    }
    if (t == 'cafe' || t == 'coffee_shop') return 'cafe';
    if (t == 'restaurant' ||
        t == 'fast_food' ||
        t == 'food_court' ||
        t == 'izakaya') {
      return 'restaurant';
    }
    if (t == 'park' || t == 'garden' || t == 'nature_reserve') return 'park';
    if (t == 'museum' || t == 'gallery' || t == 'library') return 'museum';
    if (t == 'school' || t == 'university' || t == 'college') return 'school';
    if (c == 'shop' || t == 'supermarket' || t == 'convenience') return 'shop';
    if (t == 'viewpoint' || t == 'peak' || t == 'observation_tower') {
      return 'viewpoint';
    }
    if (c == 'tourism' || c == 'historic') return 'landmark';
    return t.isNotEmpty || c.isNotEmpty ? 'other' : null;
  }
}
