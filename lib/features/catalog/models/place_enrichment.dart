/// Real-world operational state for a pilgrimage spot, curated via first-party
/// overrides rather than upstream Anitabi records.
enum SpotOperationalStatus {
  open,
  closed,
  demolished,
  privateNoPhoto,
  unknown;

  static SpotOperationalStatus parse(String? raw) => switch (raw?.trim()) {
        'open' => SpotOperationalStatus.open,
        'closed' => SpotOperationalStatus.closed,
        'demolished' => SpotOperationalStatus.demolished,
        'private_no_photo' || 'privateNoPhoto' => SpotOperationalStatus.privateNoPhoto,
        _ => SpotOperationalStatus.unknown,
      };
}

/// First-party verification override for an individual pilgrimage spot.
class CatalogSpotOverride {
  final String spotKey;
  final SpotOperationalStatus status;
  final String? warning;
  final String? localizedNameZhHant;
  final String? openingHours;
  final String? category;
  final double? lat;
  final double? lng;

  const CatalogSpotOverride({
    required this.spotKey,
    this.status = SpotOperationalStatus.unknown,
    this.warning,
    this.localizedNameZhHant,
    this.openingHours,
    this.category,
    this.lat,
    this.lng,
  });

  factory CatalogSpotOverride.fromJson(
    String spotKey,
    Map<String, dynamic> json,
  ) {
    String? str(String key) {
      final v = json[key];
      return v is String && v.trim().isNotEmpty ? v.trim() : null;
    }

    double? coord(String key) {
      final v = json[key];
      return v is num && v.isFinite ? v.toDouble() : null;
    }

    return CatalogSpotOverride(
      spotKey: spotKey,
      status: SpotOperationalStatus.parse(str('status')),
      warning: str('warning'),
      localizedNameZhHant: str('localizedNameZhHant'),
      openingHours: str('openingHours'),
      category: str('category'),
      lat: coord('lat'),
      lng: coord('lng'),
    );
  }
}

/// Parsed `catalog/overrides.json` overlay containing first-party work aliases
/// and per-spot operational warnings/corrections.
class CatalogOverrides {
  static const empty = CatalogOverrides(workAliases: {}, spotOverrides: {});

  final Map<String, List<String>> workAliases;
  final Map<String, CatalogSpotOverride> spotOverrides;

  const CatalogOverrides({
    required this.workAliases,
    required this.spotOverrides,
  });

  factory CatalogOverrides.fromJson(Map<String, dynamic> json) {
    final aliases = <String, List<String>>{};
    final rawAliases = json['workAliases'];
    if (rawAliases is Map) {
      for (final entry in rawAliases.entries) {
        final rawList = entry.value;
        if (rawList is! List) continue;
        final cleaned = [
          for (final item in rawList)
            if (item is String && item.trim().isNotEmpty) item.trim(),
        ];
        if (cleaned.isNotEmpty) {
          aliases[entry.key.toString()] = List<String>.unmodifiable(cleaned);
        }
      }
    }

    final spots = <String, CatalogSpotOverride>{};
    final rawSpots = json['spotOverrides'];
    if (rawSpots is Map) {
      for (final entry in rawSpots.entries) {
        final val = entry.value;
        if (val is! Map) continue;
        final key = entry.key.toString();
        spots[key] = CatalogSpotOverride.fromJson(
          key,
          val.map((k, v) => MapEntry(k.toString(), v)),
        );
      }
    }

    return CatalogOverrides(
      workAliases: Map<String, List<String>>.unmodifiable(aliases),
      spotOverrides: Map<String, CatalogSpotOverride>.unmodifiable(spots),
    );
  }
}

/// Rich real-world details merged from OSM Nominatim, Wikidata, and optional
/// first-party [CatalogSpotOverride]s for a single spot on demand.
class EnrichedPlaceDetails {
  final String spotKey;
  final String? nameZhHant;
  final String? nameZhHans;
  final String? nameJa;
  final String? nameEn;
  final String? category;
  final String? openingHours;
  final String? address;
  final String? prefecture;
  final String? city;
  final String? countryCode;
  final String? website;
  final String? wikidataId;
  final String? wikipediaUrl;
  final String? osmId;
  final SpotOperationalStatus status;
  final String? warning;
  final List<String> sources;
  final DateTime fetchedAt;

  const EnrichedPlaceDetails({
    required this.spotKey,
    this.nameZhHant,
    this.nameZhHans,
    this.nameJa,
    this.nameEn,
    this.category,
    this.openingHours,
    this.address,
    this.prefecture,
    this.city,
    this.countryCode,
    this.website,
    this.wikidataId,
    this.wikipediaUrl,
    this.osmId,
    this.status = SpotOperationalStatus.unknown,
    this.warning,
    this.sources = const [],
    required this.fetchedAt,
  });

  /// Returns the best localized place name for the caller's language preference.
  String? preferredName({String languageCode = 'zh'}) {
    final code = languageCode.toLowerCase();
    if (code.startsWith('ja')) {
      return nameJa ?? nameZhHant ?? nameZhHans ?? nameEn;
    }
    if (code.startsWith('en')) {
      return nameEn ?? nameJa ?? nameZhHant ?? nameZhHans;
    }
    return nameZhHant ?? nameZhHans ?? nameJa ?? nameEn;
  }

  EnrichedPlaceDetails withOverride(CatalogSpotOverride? override) {
    if (override == null) return this;
    final nextSources = [
      ...sources,
      if (!sources.contains('override')) 'override',
    ];
    return EnrichedPlaceDetails(
      spotKey: spotKey,
      nameZhHant: override.localizedNameZhHant ?? nameZhHant,
      nameZhHans: nameZhHans,
      nameJa: nameJa,
      nameEn: nameEn,
      category: override.category ?? category,
      openingHours: override.openingHours ?? openingHours,
      address: address,
      prefecture: prefecture,
      city: city,
      countryCode: countryCode,
      website: website,
      wikidataId: wikidataId,
      wikipediaUrl: wikipediaUrl,
      osmId: osmId,
      status: override.status != SpotOperationalStatus.unknown
          ? override.status
          : status,
      warning: override.warning ?? warning,
      sources: List<String>.unmodifiable(nextSources),
      fetchedAt: fetchedAt,
    );
  }
}
