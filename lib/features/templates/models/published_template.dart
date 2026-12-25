import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:crypto/crypto.dart';

import '../../routes/models/example_route.dart';
import '../../routes/providers/example_routes_providers.dart' show exampleRouteLink;
import '../../routes/services/example_route_service.dart'
    show isRouteImage, maxRouteAboutLength, maxRouteDescriptionLength, maxRouteTitleLength;
import '../../trip/models/stop_group.dart' show clampText, maxFrameNoteLength, maxGroupNameLength;

/// Unambiguous uppercase alphabet for 6-character share codes (no `0/O/1/I/L`).
const templateCodeLetters = 'ABCDEFGHJKMNPQRSTUVWXYZ';
const templateCodeAlphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

/// Maximum UTF-16 lengths aligned with `firestore.rules`.
const maxTemplateAuthorNameLength = 100;
const maxTemplateAreaLength = 120;
const maxTemplateAnimeCount = 30;
const maxTemplatePlaces = 500;
const maxTemplateFrames = 2000;
const maxTemplateRouteJsonLength = 200000;
const maxTemplateCoverUrlLength = 500;
const maxTemplateReportNoteLength = 500;

final _templateCodeRegex = RegExp(r'^[A-HJ-KMNP-Z][A-HJ-KMNP-Z2-9]{5}$');
final _templatePathRegex = RegExp(r'/t/([A-Za-z0-9]+)(?:[/?#]|$)');

/// Whether [id] is a valid 6-character uppercase template code.
///
/// Always starts with a letter (`A-HJ-NP-Z`), so it is disjoint from
/// lowercase static example route slugs (`isExampleRouteId`).
bool isTemplateCode(String id) => _templateCodeRegex.hasMatch(id);

/// Extracts and validates a template code from user input or a `/t/<code>` link.
String? normalizeTemplateCode(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  final pathMatch = _templatePathRegex.firstMatch(trimmed);
  final candidate = (pathMatch?.group(1) ?? trimmed).toUpperCase();
  return isTemplateCode(candidate) ? candidate : null;
}

/// Generates a random 6-character uppercase template code starting with a letter.
String generateTemplateCode([Random? random]) {
  final rng = random ?? Random.secure();
  final buf = StringBuffer()..write(templateCodeLetters[rng.nextInt(templateCodeLetters.length)]);
  for (var i = 0; i < 5; i++) {
    buf.write(templateCodeAlphabet[rng.nextInt(templateCodeAlphabet.length)]);
  }
  return buf.toString();
}

/// Stable, opaque hash linking a published template back to its author's source trip
/// without exposing the raw local/cloud trip ID publicly.
String templateSourceTripHash(String authorId, String tripId) =>
    sha256.convert(utf8.encode('$authorId:$tripId')).toString();

/// Public share URL for a published template (`/t/<code>`).
String templateShareLink(String code) => exampleRouteLink(code);

/// Reasons a user may report a published template.
enum TemplateReportReason {
  spam('spam'),
  inaccurate('inaccurate'),
  copyright('copyright'),
  inappropriate('inappropriate'),
  other('other');

  final String wireValue;
  const TemplateReportReason(this.wireValue);
}

/// Sort orders for browsing community templates.
enum TemplateSortOrder {
  newest,
  mostCopied,
}

/// Returns deduplicated valid Anitabi image URLs suitable for a template cover,
/// in route traversal order.
List<String> templateCoverCandidates(ExampleRoute route) {
  final out = <String>[];
  final seen = <String>{};
  for (final place in route.places) {
    for (final frame in place.frames) {
      final url = frame.image;
      if (url != null &&
          isRouteImage(url) &&
          url.length <= maxTemplateCoverUrlLength &&
          seen.add(url)) {
        out.add(url);
      }
    }
  }
  return out;
}

/// Sanitizes an [ExampleRoute] snapshot for public template storage:
/// - Sets `id` to `code.toLowerCase()` so `ExampleRoute.fromJson` accepts it.
/// - Clamps text fields to Firestore / sync-rule UTF-16 limits.
/// - Strips any frame image URL outside `routeImageHosts`.
/// - Always attaches Anitabi CC BY-NC-SA 4.0 attribution.
ExampleRoute sanitizeTemplateRoute(
  ExampleRoute route, {
  required String code,
  required String title,
  String? description,
  String? area,
}) {
  final cleanTitle = clampText(title.trim(), maxRouteTitleLength);
  final trimmedDesc = description?.trim();
  final cleanDesc = (trimmedDesc == null || trimmedDesc.isEmpty)
      ? null
      : clampText(trimmedDesc, maxRouteDescriptionLength);
  final trimmedArea = area?.trim();
  final cleanArea = (trimmedArea == null || trimmedArea.isEmpty)
      ? null
      : clampText(trimmedArea, maxTemplateAreaLength);

  final cleanAnime = <String>[];
  final seenAnime = <String>{};
  for (final raw in route.anime) {
    final name = clampText(raw.trim(), maxTemplateAreaLength);
    if (name.isNotEmpty && seenAnime.add(name)) {
      cleanAnime.add(name);
      if (cleanAnime.length >= maxTemplateAnimeCount) break;
    }
  }

  final cleanGroups = <RouteGroup>[];
  for (final group in route.groups) {
    final cleanPlaces = <RoutePlace>[];
    for (final place in group.places) {
      if (!place.lat.isFinite || !place.lng.isFinite) continue;
      final cleanFrames = <RouteFrame>[];
      for (final frame in place.frames) {
        final safeImage = isRouteImage(frame.image) && (frame.image?.length ?? 0) <= maxTemplateCoverUrlLength
            ? frame.image
            : null;
        final rawNote = frame.shot?.note?.trim();
        final safeShot = frame.shot == null
            ? null
            : RouteShot(
                lat: frame.shot!.lat,
                lng: frame.shot!.lng,
                heading: frame.shot!.heading,
                note: (rawNote == null || rawNote.isEmpty)
                    ? null
                    : clampText(rawNote, maxFrameNoteLength),
              );
        if (safeImage == null && safeShot == null) continue;
        cleanFrames.add(RouteFrame(
          image: safeImage,
          anime: frame.anime == null ? null : clampText(frame.anime!.trim(), maxTemplateAreaLength),
          episode: frame.episode,
          seconds: frame.seconds,
          shot: safeShot,
          source: frame.source,
          sourceUrl: frame.sourceUrl,
        ));
      }
      final rawAbout = place.about?.trim();
      cleanPlaces.add(RoutePlace(
        name: clampText(place.name.trim(), maxRouteTitleLength),
        lat: place.lat,
        lng: place.lng,
        about: (rawAbout == null || rawAbout.isEmpty) ? null : clampText(rawAbout, maxRouteAboutLength),
        frames: cleanFrames,
      ));
    }
    if (cleanPlaces.isEmpty) continue;
    final rawGroupTitle = group.title?.trim();
    cleanGroups.add(RouteGroup(
      title: (rawGroupTitle == null || rawGroupTitle.isEmpty)
          ? null
          : clampText(rawGroupTitle, maxGroupNameLength),
      places: cleanPlaces,
    ));
  }

  return ExampleRoute(
    id: code.toLowerCase(),
    title: cleanTitle,
    description: cleanDesc,
    anime: cleanAnime,
    area: cleanArea,
    updated: route.updated,
    groups: cleanGroups,
    credits: const [RouteCredit.anitabi],
  );
}

DateTime _parseTimestamp(Object? value) {
  if (value is Timestamp) return value.toDate().toUtc();
  if (value is DateTime) return value.toUtc();
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed.toUtc();
  }
  return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
}

/// A user-published route template stored in Firestore (`templates/{code}`).
class PublishedTemplate {
  final String code;
  final String authorId;
  final String authorName;
  final String? sourceTripHash;
  final String title;
  final String? description;
  final String? area;
  final List<String> anime;
  final String? coverUrl;
  final int placeCount;
  final int frameCount;
  final int copyCount;
  final bool hidden;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ExampleRoute route;

  const PublishedTemplate({
    required this.code,
    required this.authorId,
    required this.authorName,
    this.sourceTripHash,
    required this.title,
    this.description,
    this.area,
    this.anime = const [],
    this.coverUrl,
    required this.placeCount,
    required this.frameCount,
    this.copyCount = 0,
    this.hidden = false,
    required this.createdAt,
    required this.updatedAt,
    required this.route,
  });

  /// Constructs a sanitized [PublishedTemplate] ready for saving to Firestore.
  factory PublishedTemplate.fromRoute({
    required String code,
    required String authorId,
    required String authorName,
    String? sourceTripHash,
    required ExampleRoute route,
    String? area,
    String? coverUrl,
    int copyCount = 0,
    bool hidden = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    final upperCode = code.toUpperCase();
    final safeRoute = sanitizeTemplateRoute(
      route,
      code: upperCode,
      title: route.title,
      description: route.description,
      area: area ?? route.area,
    );
    final chosenCover = (coverUrl != null &&
            isRouteImage(coverUrl) &&
            coverUrl.length <= maxTemplateCoverUrlLength)
        ? coverUrl
        : safeRoute.cover;
    final safeCover =
        isRouteImage(chosenCover) && (chosenCover?.length ?? 0) <= maxTemplateCoverUrlLength
            ? chosenCover
            : null;
    final now = (updatedAt ?? DateTime.now()).toUtc();
    return PublishedTemplate(
      code: upperCode,
      authorId: authorId,
      authorName: clampText(authorName.trim(), maxTemplateAuthorNameLength),
      sourceTripHash: sourceTripHash,
      title: safeRoute.title,
      description: safeRoute.description,
      area: safeRoute.area,
      anime: safeRoute.anime,
      coverUrl: safeCover,
      placeCount: safeRoute.placeCount,
      frameCount: safeRoute.frameCount,
      copyCount: copyCount,
      hidden: hidden,
      createdAt: (createdAt ?? now).toUtc(),
      updatedAt: now,
      route: safeRoute,
    );
  }

  /// Parses a Firestore document with defense-in-depth URL sanitization.
  factory PublishedTemplate.fromFirestore(String docId, Map<String, dynamic> data) {
    final code = (data['code'] is String ? data['code'] as String : docId).toUpperCase();
    if (!isTemplateCode(code) || docId != code) {
      throw FormatException('Invalid template code "$docId"');
    }
    final format = data['format'];
    if (format is! int || format != exampleRouteFormat) {
      throw FormatException('Unsupported template format "$format"');
    }
    final rawRouteJson = data['routeJson'];
    if (rawRouteJson is! String || rawRouteJson.isEmpty) {
      throw const FormatException('Template is missing routeJson');
    }
    final decoded = jsonDecode(rawRouteJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Template routeJson is not an object');
    }
    final parsedRoute = ExampleRoute.fromJson(decoded);
    final safeRoute = sanitizeTemplateRoute(
      parsedRoute,
      code: code,
      title: (data['title'] is String && (data['title'] as String).trim().isNotEmpty)
          ? data['title'] as String
          : parsedRoute.title,
      description: data['description'] is String ? data['description'] as String : parsedRoute.description,
      area: data['area'] is String ? data['area'] as String : parsedRoute.area,
    );

    final rawCover = data['coverUrl'];
    final coverCandidate = rawCover is String && rawCover.isNotEmpty ? rawCover : safeRoute.cover;
    final safeCover = isRouteImage(coverCandidate) && (coverCandidate?.length ?? 0) <= maxTemplateCoverUrlLength
        ? coverCandidate
        : null;

    final rawAnime = data['anime'];
    final animeList = rawAnime is List
        ? [
            for (final item in rawAnime)
              if (item is String && item.trim().isNotEmpty) item.trim(),
          ]
        : safeRoute.anime;

    return PublishedTemplate(
      code: code,
      authorId: data['authorId'] as String? ?? '',
      authorName: data['authorName'] as String? ?? '',
      sourceTripHash: data['sourceTripHash'] is String ? data['sourceTripHash'] as String : null,
      title: safeRoute.title,
      description: safeRoute.description,
      area: safeRoute.area,
      anime: animeList,
      coverUrl: safeCover,
      placeCount: (data['placeCount'] as num?)?.toInt() ?? safeRoute.placeCount,
      frameCount: (data['frameCount'] as num?)?.toInt() ?? safeRoute.frameCount,
      copyCount: (data['copyCount'] as num?)?.toInt() ?? 0,
      hidden: data['hidden'] == true,
      createdAt: _parseTimestamp(data['createdAt']),
      updatedAt: _parseTimestamp(data['updatedAt']),
      route: safeRoute,
    );
  }

  /// Serializes exact allowlisted Firestore fields.
  Map<String, dynamic> toFirestore({
    required Object createdAtValue,
    required Object updatedAtValue,
  }) {
    final safeCover = isRouteImage(coverUrl) && (coverUrl?.length ?? 0) <= maxTemplateCoverUrlLength
        ? coverUrl
        : null;
    final routeJson = jsonEncode(route.toJson());
    return {
      'code': code,
      'format': exampleRouteFormat,
      'authorId': authorId,
      'authorName': clampText(authorName.trim(), maxTemplateAuthorNameLength),
      'sourceTripHash': sourceTripHash,
      'title': clampText(title.trim(), maxRouteTitleLength),
      'description': (description == null || description!.trim().isEmpty)
          ? null
          : clampText(description!.trim(), maxRouteDescriptionLength),
      'area': (area == null || area!.trim().isEmpty) ? null : clampText(area!.trim(), maxTemplateAreaLength),
      'anime': anime.take(maxTemplateAnimeCount).toList(growable: false),
      'coverUrl': safeCover,
      'placeCount': placeCount,
      'frameCount': frameCount,
      'routeJson': routeJson,
      'copyCount': copyCount,
      'hidden': hidden,
      'createdAt': createdAtValue,
      'updatedAt': updatedAtValue,
    };
  }
}

/// Filters and sorts templates in memory for the community browse tab.
List<PublishedTemplate> filterAndSortTemplates(
  List<PublishedTemplate> templates, {
  required String query,
  required TemplateSortOrder sort,
}) {
  final needle = query.trim().toLowerCase();
  final filtered = needle.isEmpty
      ? List<PublishedTemplate>.of(templates)
      : templates.where((t) {
          if (t.code.toLowerCase().contains(needle)) return true;
          if (t.title.toLowerCase().contains(needle)) return true;
          if (t.authorName.toLowerCase().contains(needle)) return true;
          if (t.area?.toLowerCase().contains(needle) ?? false) return true;
          if (t.description?.toLowerCase().contains(needle) ?? false) return true;
          return t.anime.any((a) => a.toLowerCase().contains(needle));
        }).toList();

  filtered.sort((a, b) {
    if (sort == TemplateSortOrder.mostCopied) {
      final copyCmp = b.copyCount.compareTo(a.copyCount);
      if (copyCmp != 0) return copyCmp;
    }
    final dateCmp = b.updatedAt.compareTo(a.updatedAt);
    if (dateCmp != 0) return dateCmp;
    return a.code.compareTo(b.code);
  });
  return filtered;
}
