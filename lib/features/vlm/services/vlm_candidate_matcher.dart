import 'dart:math' as math;

import '../../../core/database/database.dart';
import '../models/vlm_poi_extraction.dart';

String _normalize(String input) => input.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '');

double _haversineMeters(double lat1, double lng1, double lat2, double lng2) {
  const earthRadiusMeters = 6371000.0;
  final dLat = (lat2 - lat1) * math.pi / 180.0;
  final dLng = (lng2 - lng1) * math.pi / 180.0;
  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(lat1 * math.pi / 180.0) *
          math.cos(lat2 * math.pi / 180.0) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  return earthRadiusMeters * c;
}

/// Matches [extraction] against saved personal library places (`visibility == 'saved'`).
/// Returns up to 5 best matches sorted by descending confidence score.
List<VlmLibraryMatch> matchExtractionToLibrary(
  VlmPoiExtraction extraction,
  List<Place> libraryPlaces, {
  double maxDistanceMeters = 150,
}) {
  if (extraction.isEmpty || libraryPlaces.isEmpty) return const [];

  final candidateTerms = <String>{};
  void addTerm(String? raw) {
    if (raw == null) return;
    final norm = _normalize(raw);
    if (norm.length >= 2) candidateTerms.add(norm);
  }

  addTerm(extraction.spotName);
  for (final q in extraction.searchQueries) {
    addTerm(q);
  }

  final bestByKey = <String, VlmLibraryMatch>{};

  void consider(Place place, double score, String reason) {
    final existing = bestByKey[place.placeKey];
    if (existing == null || score > existing.score) {
      bestByKey[place.placeKey] = VlmLibraryMatch(place: place, score: score, reason: reason);
    }
  }

  for (final place in libraryPlaces) {
    if (place.visibility != 'saved') continue;

    if (extraction.hasCoordinates) {
      final dist = _haversineMeters(extraction.lat!, extraction.lng!, place.lat, place.lng);
      if (dist <= maxDistanceMeters) {
        final score = 0.90 + 0.10 * (1.0 - (dist / maxDistanceMeters).clamp(0.0, 1.0));
        consider(place, score, 'coordinates');
      }
    }

    final names = <String>[
      _normalize(place.name),
      if (place.chineseName case final cn? when cn.trim().isNotEmpty) _normalize(cn),
    ].where((n) => n.isNotEmpty).toList();

    for (final term in candidateTerms) {
      for (final name in names) {
        if (name == term) {
          consider(place, 0.95, 'name_exact');
        } else if (name.length >= 2 && (name.contains(term) || term.contains(name))) {
          consider(place, 0.70, 'name_partial');
        }
      }
    }
  }

  final matches = bestByKey.values.toList()..sort((a, b) => b.score.compareTo(a.score));
  return matches.length > 5 ? matches.sublist(0, 5) : matches;
}
