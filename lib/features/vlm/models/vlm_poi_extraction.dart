import '../../../core/database/database.dart';

/// Confidence reported by the VLM for a parsed screenshot.
enum VlmConfidence {
  high,
  medium,
  low;

  static VlmConfidence fromString(String? raw) => switch (raw?.trim().toLowerCase()) {
        'high' => VlmConfidence.high,
        'medium' => VlmConfidence.medium,
        _ => VlmConfidence.low,
      };
}

/// Structured failure categories for VLM screenshot parsing.
enum VlmErrorKind {
  missingApiKey,
  invalidApiKey,
  rateLimited,
  networkTimeout,
  invalidImage,
  malformedResponse,
  serverError,
}

/// Domain error thrown by the VLM pipeline. Messages must never contain API keys.
class VlmException implements Exception {
  final VlmErrorKind kind;
  final String message;
  final int? statusCode;

  const VlmException(this.kind, this.message, {this.statusCode});

  @override
  String toString() =>
      statusCode == null ? 'VlmException($kind): $message' : 'VlmException($kind, HTTP $statusCode): $message';
}

/// Clamps [input] to at most [maxCodeUnits] UTF-16 code units without splitting
/// a surrogate pair (e.g. emoji or CJK Extension B characters).
String _clampUtf16Safe(String input, int maxCodeUnits) {
  if (input.length <= maxCodeUnits) return input;
  var end = maxCodeUnits;
  // If the code unit right before the cut is a high surrogate (0xD800–0xDBFF),
  // step back one unit so we never leave an unpaired surrogate.
  if (end > 0) {
    final prev = input.codeUnitAt(end - 1);
    if (prev >= 0xD800 && prev <= 0xDBFF) {
      end--;
    }
  }
  return input.substring(0, end);
}

String? _cleanText(Object? value, {int maxCodeUnits = 200}) {
  if (value is! String) return null;
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  return _clampUtf16Safe(trimmed, maxCodeUnits);
}

double? _parseFiniteDouble(Object? value) {
  if (value is num) {
    final d = value.toDouble();
    return d.isFinite ? d : null;
  }
  if (value is String) {
    final d = double.tryParse(value.trim());
    return (d != null && d.isFinite) ? d : null;
  }
  return null;
}

/// Structured pilgrimage POI clues extracted from a screenshot by a VLM.
class VlmPoiExtraction {
  final String? spotName;
  final String? animeTitle;
  final String? area;
  final String? address;
  final String? episode;
  final String? spotNote;
  final double? lat;
  final double? lng;
  final List<String> searchQueries;
  final VlmConfidence confidence;

  const VlmPoiExtraction({
    this.spotName,
    this.animeTitle,
    this.area,
    this.address,
    this.episode,
    this.spotNote,
    this.lat,
    this.lng,
    this.searchQueries = const [],
    this.confidence = VlmConfidence.low,
  });

  /// True only when both coordinates are present and valid.
  bool get hasCoordinates => lat != null && lng != null;

  /// True when the model found no usable spot, address, or search clue.
  bool get isEmpty =>
      spotName == null &&
      animeTitle == null &&
      area == null &&
      address == null &&
      !hasCoordinates &&
      searchQueries.isEmpty;

  /// Best query to hand to place/map search (Nominatim or similar).
  String? get bestSearchQuery {
    if (searchQueries.isNotEmpty) return searchQueries.first;
    final parts = <String>[
      ?spotName,
      ?area,
    ];
    if (parts.isNotEmpty) return parts.join(' ');
    return address;
  }

  /// Parses model JSON defensively, clamping text lengths safely and dropping
  /// invalid, out-of-range, half-missing, or `(0, 0)` sentinel coordinates.
  factory VlmPoiExtraction.fromJson(Map<String, dynamic> json) {
    final rawLat = _parseFiniteDouble(json['lat']);
    final rawLng = _parseFiniteDouble(json['lng']);
    double? lat;
    double? lng;
    if (rawLat != null &&
        rawLng != null &&
        rawLat >= -90 &&
        rawLat <= 90 &&
        rawLng >= -180 &&
        rawLng <= 180 &&
        !(rawLat == 0 && rawLng == 0)) {
      lat = rawLat;
      lng = rawLng;
    }

    final queries = <String>[];
    final seen = <String>{};
    final rawQueries = json['searchQueries'];
    if (rawQueries is List) {
      for (final item in rawQueries) {
        final cleaned = _cleanText(item, maxCodeUnits: 200);
        if (cleaned == null) continue;
        final key = cleaned.toLowerCase();
        if (seen.add(key)) {
          queries.add(cleaned);
        }
        if (queries.length >= 6) break;
      }
    }

    return VlmPoiExtraction(
      spotName: _cleanText(json['spotName'], maxCodeUnits: 200),
      animeTitle: _cleanText(json['animeTitle'], maxCodeUnits: 200),
      area: _cleanText(json['area'], maxCodeUnits: 200),
      address: _cleanText(json['address'], maxCodeUnits: 200),
      episode: _cleanText(json['episode'], maxCodeUnits: 64),
      spotNote: _cleanText(json['spotNote'], maxCodeUnits: 1000),
      lat: lat,
      lng: lng,
      searchQueries: List.unmodifiable(queries),
      confidence: VlmConfidence.fromString(
        json['confidence'] is String ? json['confidence'] as String : null,
      ),
    );
  }
}

/// A saved library place matched against a [VlmPoiExtraction].
class VlmLibraryMatch {
  final Place place;
  final double score;

  /// Match reason: `'coordinates'`, `'name_exact'`, or `'name_partial'`.
  final String reason;

  const VlmLibraryMatch({
    required this.place,
    required this.score,
    required this.reason,
  });
}

/// Combined result of a VLM screenshot parse and local library matching.
class VlmParseResult {
  final VlmPoiExtraction extraction;
  final List<VlmLibraryMatch> libraryMatches;

  const VlmParseResult({
    required this.extraction,
    this.libraryMatches = const [],
  });
}
