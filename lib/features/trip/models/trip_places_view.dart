import 'package:flutter/material.dart' show Brightness, Color, ThemeData;

import '../../../core/database/database.dart';
import '../../../shared/theme/app_theme.dart';
import '../../planner/models/planner_view.dart';
import 'place_spots.dart';
import 'stop_group.dart';

// The trip page is led by places: its days are optional categories (a
// title, maybe a date), each holding places, and the places on no day wait
// in Unsorted. A place is a stop, or a group of stops not folded into one
// yet, shown as one.

/// A place of the trip as the Places tab lists it.
class TripPlace {
  /// Its first stop's id, which the place page opens by.
  final String id;

  /// The stop's name, or the group's.
  final String name;

  /// The group's name, for a group of stops not folded into one yet.
  final String? group;

  /// Never empty.
  final List<Stop> stops;

  /// Its stops' schedule items on its day, in the day's order; empty in
  /// Unsorted.
  final List<String> itemIds;

  const TripPlace({required this.id, required this.name, required this.stops, this.group, this.itemIds = const []});

  Stop get stop => stops.first;
}

/// A day of the trip with its places, or Unsorted (no [day]).
class PlacesSection {
  final PlannerDay? day;
  final List<TripPlace> places;

  const PlacesSection({required this.day, required this.places});

  bool get isUnsorted => day == null;
  String? get dayId => day?.day.id;

  /// What the tab remembers it open or closed by.
  String get key => dayId ?? 'unsorted';
}

/// Everything the Places tab lists for one trip.
class TripPlacesView {
  /// Every day in the trip's order, empty ones too.
  final List<PlacesSection> days;

  /// The places on no day.
  final PlacesSection unsorted;

  const TripPlacesView({required this.days, required this.unsorted});

  List<PlacesSection> get sections => [...days, unsorted];

  /// Every place once, in list order. A group of stops not folded yet that
  /// sits on several days is one place, listed where it comes first.
  List<TripPlace> get all {
    final seen = <String>{};
    return [
      for (final s in sections)
        for (final p in s.places)
          if (seen.add(p.group == null ? 'stop:${p.id}' : 'group:${p.group}')) p,
    ];
  }

  /// Every place of every section, a group split over days once per day.
  Iterable<TripPlace> get everyCard sync* {
    for (final s in sections) {
      yield* s.places;
    }
  }

  /// The section the place with [stopId] is in (its first one).
  PlacesSection? sectionOf(String stopId) {
    for (final s in sections) {
      if (s.places.any((p) => p.stops.any((st) => st.id == stopId))) return s;
    }
    return null;
  }

  /// The day whose date is [today], when one is.
  PlacesSection? todaySection(DateTime today) {
    for (final s in days) {
      final d = s.day?.date;
      if (d != null && d.year == today.year && d.month == today.month && d.day == today.day) return s;
    }
    return null;
  }

  /// The sections open before the user opens or closes one: today's day
  /// while the trip is on, else the first one with places, so a long trip
  /// starts as a short list of its days.
  Set<String> defaultOpen(DateTime today) {
    final first = todaySection(today) ?? sections.where((s) => s.places.isNotEmpty).firstOrNull;
    return {?first?.key};
  }
}

/// A label on one of a trip's stops: an anime, a tag or a region.
typedef TripLabel = ({String kind, String name});

/// [place]'s labels, each once, from its stops' [labels] (by stop id).
List<TripLabel> labelsOfPlace(TripPlace place, Map<String, List<TripLabel>> labels) => {
      for (final s in place.stops) ...?labels[s.id],
    }.toList();

/// The labels to filter [places] by, each with how many places carry it:
/// anime first, then tags, then regions, each the most used first.
List<({TripLabel label, int count})> labelFilterOptions(List<TripPlace> places, Map<String, List<TripLabel>> labels) {
  final counts = <TripLabel, int>{};
  for (final p in places) {
    for (final l in labelsOfPlace(p, labels)) {
      counts[l] = (counts[l] ?? 0) + 1;
    }
  }
  int rank(String kind) => switch (kind) { 'anime' => 0, 'tag' => 1, 'region' => 2, _ => 3 };
  return [for (final e in counts.entries) (label: e.key, count: e.value)]
    ..sort((a, b) {
      final byKind = rank(a.label.kind).compareTo(rank(b.label.kind));
      if (byKind != 0) return byKind;
      final byCount = b.count.compareTo(a.count);
      return byCount != 0 ? byCount : a.label.name.compareTo(b.label.name);
    });
}

/// Whether [place] carries any of [picked] (no pick lets every place through).
bool placeHasAnyLabel(TripPlace place, Map<String, List<TripLabel>> labels, Set<TripLabel> picked) =>
    picked.isEmpty || labelsOfPlace(place, labels).any(picked.contains);

/// [stops] as places, in their order: a group's stops make one place, where
/// its first stop comes.
List<TripPlace> placesOfStops(
  List<Stop> stops, {
  Map<String, String> itemOfStop = const {},
  List<String?>? itemIds,
}) {
  final out = <TripPlace>[];
  final groups = <String, int>{};
  final seenStopIndex = <String, int>{};
  for (final (i, stop) in stops.indexed) {
    final group = stopGroup(stop);
    final item = (itemIds != null && i < itemIds.length) ? itemIds[i] : itemOfStop[stop.id];
    final at = group != null ? groups[group] : seenStopIndex[stop.id];
    if (at != null) {
      final p = out[at];
      final stopsChanged = !p.stops.any((s) => s.id == stop.id);
      final itemsChanged = item != null && !p.itemIds.contains(item);
      out[at] = TripPlace(
        id: p.id,
        name: p.name,
        group: group ?? p.group,
        stops: stopsChanged ? [...p.stops, stop] : p.stops,
        itemIds: itemsChanged ? [...p.itemIds, item] : p.itemIds,
      );
      continue;
    }
    seenStopIndex[stop.id] = out.length;
    if (group != null) groups[group] = out.length;
    out.add(TripPlace(id: stop.id, name: group ?? stop.name, group: group, stops: [stop], itemIds: [?item]));
  }
  return out;
}

/// The Places tab's view of [view]: each day's places in the day's order,
/// then the ones on no day, by name.
TripPlacesView buildTripPlacesView(PlannerView view) => TripPlacesView(
      days: [
        for (final d in view.days)
          PlacesSection(
            day: d,
            places: placesOfStops(
              [for (final it in d.items) it.stop],
              itemIds: [for (final it in d.items) it.item.id],
            ),
          ),
      ],
      unsorted: PlacesSection(day: null, places: placesOfStops(view.backlog)),
    );

/// The day's own name, or null when it has none.
String? dayTitleOf(PlannerDay day) {
  final t = day.day.title?.trim();
  return t == null || t.isEmpty ? null : t;
}

/// Where a search finds [query] in a place: its name, its spots' notes, its
/// frames' episodes or notes. Case doesn't matter.
class PlaceMatch {
  final bool name;
  final List<String> spots;
  final List<NewReferenceImage> frames;

  const PlaceMatch({required this.name, required this.spots, required this.frames});

  bool get any => name || spots.isNotEmpty || frames.isNotEmpty;
}

PlaceMatch matchPlace(TripPlace place, PlaceContent content, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return const PlaceMatch(name: false, spots: [], frames: []);
  bool has(String? s) => s != null && s.toLowerCase().contains(q);
  return PlaceMatch(
    name: has(place.name) || place.stops.any((s) => has(s.name)),
    spots: [
      for (final s in content.spots)
        if (s.frames.any((f) => has(f.note))) s.label,
    ],
    frames: [
      for (final f in content.frames)
        if (has(f.episode)) f,
    ],
  );
}

/// Where [place] goes when it moves one up or down its day ([by] = -1 or
/// 1) among [places]: before the first item of the place it then comes
/// before, or at the end of the day when `before` is null. Null when it
/// can't move that way.
({String? before})? reorderTarget(List<TripPlace> places, TripPlace place, int by) {
  final i = places.indexWhere((p) => p.id == place.id);
  final j = i + by;
  if (i < 0 || j < 0 || j >= places.length) return null;
  if (by < 0) return (before: places[j].itemIds.firstOrNull);
  return (before: j + 1 < places.length ? places[j + 1].itemIds.firstOrNull : null);
}

/// The colours days take, in day order: tea, wisteria and vermilion from the
/// trip palette, then amber and blue; a trip with more days starts over.
List<Color> dayPalette(ThemeData theme) {
  final p = theme.trip;
  final dark = theme.brightness == Brightness.dark;
  return [
    p.tea,
    p.wisteria,
    p.vermilion,
    dark ? const Color(0xFFE2A64E) : const Color(0xFFA86A12),
    dark ? const Color(0xFF7FB2E5) : const Color(0xFF2F6FA8),
  ];
}

/// The slate of the places on no day.
Color unsortedColor(ThemeData theme) =>
    theme.brightness == Brightness.dark ? const Color(0xFFA3B3BA) : const Color(0xFF56656D);

/// Each day's colour, by day id: [palette]'s colours in the days' order
/// (dated days first, then those without a date), starting over after the
/// last. The Places list's section headers and the trip map use the same.
Map<String, Color> dayColors(TripPlacesView view, List<Color> palette) => {
      for (final (i, s) in view.days.indexed)
        ?s.dayId: palette[i % palette.length],
    };

/// [section]'s colour in [view]: its day's ([dayColors]), or slate for
/// Unsorted.
Color sectionColor(ThemeData theme, TripPlacesView view, PlacesSection section) {
  if (section.isUnsorted) return unsortedColor(theme);
  final palette = dayPalette(theme);
  final i = view.days.indexWhere((d) => d.dayId == section.dayId);
  return i < 0 ? unsortedColor(theme) : palette[i % palette.length];
}
