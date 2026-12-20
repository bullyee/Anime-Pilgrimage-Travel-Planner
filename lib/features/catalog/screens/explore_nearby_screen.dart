import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/services/locate.dart';
import '../../../core/utils/app_result.dart';
import '../../../shared/map/app_map.dart';
import '../../../shared/theme/app_theme.dart';
import '../../library/providers/library_providers.dart';
import '../../library/providers/place_providers.dart';
import '../../library/services/place_search.dart';
import '../../library/widgets/trip_picker.dart';
import '../../trip/controllers/trip_stops_controller.dart';
import '../models/catalog_models.dart';
import '../providers/catalog_providers.dart';
import '../services/catalog_spot_importer.dart';

const List<int> _radiusChoicesMeters = [1000, 3000, 5000, 15000, 30000];

/// Discover anime pilgrimage spots around the current GPS location, a searched
/// city/station/coordinates, or a popular pilgrimage hub.
class ExploreNearbyScreen extends ConsumerStatefulWidget {
  final double? initialLat;
  final double? initialLng;
  final String? initialLabel;
  final double initialRadiusMeters;

  const ExploreNearbyScreen({
    super.key,
    this.initialLat,
    this.initialLng,
    this.initialLabel,
    this.initialRadiusMeters = 5000,
  });

  @override
  ConsumerState<ExploreNearbyScreen> createState() =>
      _ExploreNearbyScreenState();
}

class _ExploreNearbyScreenState extends ConsumerState<ExploreNearbyScreen> {
  final _searchController = TextEditingController();
  final _animeFilterController = TextEditingController();

  double? _targetLat;
  double? _targetLng;
  String? _targetLabel;
  late double _radiusMeters;
  bool _mapMode = false;

  bool _locating = false;
  bool _searchingPlaces = false;
  List<FoundPlace> _placeResults = const [];

  bool _loading = false;
  String? _error;
  List<NearbyWorkHit> _hits = const [];
  String _animeFilter = '';
  int _queryGeneration = 0;

  @override
  void initState() {
    super.initState();
    _radiusMeters = widget.initialRadiusMeters;
    if (widget.initialLat != null && widget.initialLng != null) {
      _targetLat = widget.initialLat;
      _targetLng = widget.initialLng;
      _targetLabel = widget.initialLabel;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _queryNearby();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _animeFilterController.dispose();
    super.dispose();
  }

  Future<void> _selectArea({
    required double lat,
    required double lng,
    required String label,
  }) async {
    setState(() {
      _targetLat = lat;
      _targetLng = lng;
      _targetLabel = label;
      _placeResults = const [];
    });
    await _queryNearby();
  }

  Future<void> _submitAreaSearch() async {
    final text = _searchController.text.trim();
    if (text.isEmpty) return;

    final l10n = context.l10n;
    final direct = typedCoordinates(text) ?? coordinatesInMapsLink(text);
    if (direct != null) {
      await _selectArea(
        lat: direct.latitude,
        lng: direct.longitude,
        label:
            '${direct.latitude.toStringAsFixed(4)}, ${direct.longitude.toStringAsFixed(4)}',
      );
      return;
    }

    setState(() {
      _searchingPlaces = true;
      _placeResults = const [];
    });
    try {
      final results = await ref.read(placeSearchProvider).search(text);
      if (!mounted) return;
      if (results.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.exploreSearchPlacesEmpty)),
        );
      } else if (results.length == 1) {
        final only = results.single;
        await _selectArea(
          lat: only.at.latitude,
          lng: only.at.longitude,
          label: only.name,
        );
      } else {
        setState(() => _placeResults = results);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.exploreSearchPlacesFailed('$e'))),
      );
    } finally {
      if (mounted) setState(() => _searchingPlaces = false);
    }
  }

  Future<void> _useMyLocation() async {
    if (_locating) return;
    final l10n = context.l10n;
    setState(() => _locating = true);
    try {
      final result = await ref.read(locateProvider)();
      if (!mounted) return;
      final pos = result.position;
      if (pos != null) {
        await _selectArea(
          lat: pos.latitude,
          lng: pos.longitude,
          label: l10n.exploreCurrentLocation,
        );
      } else {
        final message = switch (result.problem) {
          LocateProblem.serviceOff => l10n.exploreLocationServiceOff,
          LocateProblem.denied => l10n.exploreLocationDenied,
          LocateProblem.deniedForever => l10n.exploreLocationDeniedForever,
          LocateProblem.noFix || null => l10n.exploreLocationNoFix,
        };
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _queryNearby() async {
    final lat = _targetLat;
    final lng = _targetLng;
    if (lat == null || lng == null) return;

    final generation = ++_queryGeneration;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final hits = await ref.read(pilgrimageCatalogProvider).queryNearby(
            lat: lat,
            lng: lng,
            radiusMeters: _radiusMeters,
            limit: 50,
          );
      if (!mounted || generation != _queryGeneration) return;
      setState(() {
        _hits = hits;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || generation != _queryGeneration) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  void _setRadius(double meters) {
    if (_radiusMeters == meters) return;
    setState(() => _radiusMeters = meters);
    if (_targetLat != null && _targetLng != null) {
      _queryNearby();
    }
  }

  void _openWorkSpots(NearbyWorkHit hit) {
    final lat = _targetLat;
    final lng = _targetLng;
    if (lat == null || lng == null) return;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _WorkNearbySpotsSheet(
        hit: hit,
        anchorLat: lat,
        anchorLng: lng,
        radiusMeters: _radiusMeters,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final p = theme.trip;
    final langCode = Localizations.localeOf(context).languageCode;
    final filtered = filterNearbyWorkHits(_hits, _animeFilter);
    final hasTarget = _targetLat != null && _targetLng != null;
    final areaLabel = _targetLabel ?? l10n.exploreCurrentLocation;
    final radiusKm = (_radiusMeters / 1000).round();
    final totalSpots =
        filtered.fold<int>(0, (sum, h) => sum + h.matchedSpotCount);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.exploreTitle),
        actions: [
          if (hasTarget)
            IconButton(
              key: const Key('exploreViewToggle'),
              tooltip: _mapMode ? l10n.exploreShowList : l10n.exploreShowMap,
              icon: Icon(_mapMode ? Icons.list : Icons.map_outlined),
              onPressed: () => setState(() => _mapMode = !_mapMode),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('exploreAreaSearchField'),
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: l10n.exploreSearchHint,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchingPlaces
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                            )
                          : IconButton(
                              tooltip: l10n.exploreSearchHint,
                              icon: const Icon(Icons.arrow_forward),
                              onPressed: _submitAreaSearch,
                            ),
                      isDense: true,
                      border: const OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _submitAreaSearch(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  key: const Key('exploreLocateButton'),
                  tooltip: l10n.exploreUseMyLocation,
                  onPressed: _locating ? null : _useMyLocation,
                  icon: _locating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(Icons.my_location, color: p.tea),
                ),
              ],
            ),
          ),
          if (_placeResults.isNotEmpty)
            Card(
              margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: Text(
                      l10n.exploreChoosePlaceResult,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  for (final r in _placeResults.take(5))
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.place_outlined, size: 20),
                      title: Text(
                        r.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        r.detail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () => _selectArea(
                        lat: r.at.latitude,
                        lng: r.at.longitude,
                        label: r.name,
                      ),
                    ),
                ],
              ),
            ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                for (final meters in _radiusChoicesMeters) ...[
                  ChoiceChip(
                    key: ValueKey('exploreRadius:$meters'),
                    label: Text(l10n.exploreRadiusKm((meters / 1000).round())),
                    selected: _radiusMeters.round() == meters,
                    onSelected: (_) => _setRadius(meters.toDouble()),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          if (hasTarget && !_loading && _error == null && _hits.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: TextField(
                key: const Key('exploreAnimeFilterField'),
                controller: _animeFilterController,
                decoration: InputDecoration(
                  hintText: l10n.exploreFilterAnimeHint,
                  prefixIcon: const Icon(Icons.filter_list, size: 20),
                  isDense: true,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (v) => setState(() => _animeFilter = v),
              ),
            ),
          Expanded(
            child: !hasTarget
                ? _buildLanding(theme, l10n, langCode)
                : _loading
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: 12),
                            Text(l10n.exploreLoadingNearby),
                          ],
                        ),
                      )
                    : _error != null
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    l10n.exploreLoadFailed(_error!),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 12),
                                  FilledButton.icon(
                                    onPressed: _queryNearby,
                                    icon: const Icon(Icons.refresh),
                                    label: Text(l10n.exploreRetry),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : _hits.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Text(
                                    l10n.exploreEmptyRadius(
                                      radiusKm,
                                      areaLabel,
                                    ),
                                    textAlign: TextAlign.center,
                                    style:
                                        theme.textTheme.bodyMedium?.copyWith(
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              )
                            : filtered.isEmpty
                                ? Center(
                                    child: Text(l10n.exploreNoFilterMatches),
                                  )
                                : _mapMode
                                    ? _buildMap(
                                        theme,
                                        p,
                                        filtered,
                                        _targetLat!,
                                        _targetLng!,
                                      )
                                    : _buildList(
                                        theme,
                                        p,
                                        l10n,
                                        filtered,
                                        totalSpots,
                                        radiusKm,
                                        areaLabel,
                                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanding(
    ThemeData theme,
    AppLocalizations l10n,
    String langCode,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Text(
          l10n.exploreIntro,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _locating ? null : _useMyLocation,
          icon: const Icon(Icons.my_location),
          label: Text(l10n.exploreUseMyLocation),
        ),
        const SizedBox(height: 24),
        Text(
          l10n.explorePopularAreas,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final area in popularExploreAreas)
              ActionChip(
                key: ValueKey('explorePreset:${area.id}'),
                avatar: const Icon(Icons.place_outlined, size: 18),
                label: Text(area.labelForLanguage(langCode)),
                onPressed: () => _selectArea(
                  lat: area.lat,
                  lng: area.lng,
                  label: area.labelForLanguage(langCode),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildMap(
    ThemeData theme,
    TripPalette p,
    List<NearbyWorkHit> hits,
    double anchorLat,
    double anchorLng,
  ) {
    final anchor = LatLng(anchorLat, anchorLng);
    final hitById = {for (final h in hits) h.work.workId: h};
    final pins = [
      for (final h in hits)
        MapPin(
          id: h.work.workId,
          point: LatLng(h.nearestLat, h.nearestLng),
          name: h.work.displayTitle,
          color: h.work.source == CatalogSourceKind.curatedRoutes
              ? p.vermilion
              : p.wisteria,
          count: h.matchedSpotCount,
        ),
    ];
    return AppMap(
      pins: pins,
      center: anchor,
      fitKey: '$anchorLat,$anchorLng,$_radiusMeters,${hits.length}',
      overPins: [
        Marker(
          point: anchor,
          width: 20,
          height: 20,
          child: Container(
            decoration: BoxDecoration(
              color: p.tea,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
          ),
        ),
      ],
      onPinTap: (pin) {
        final hit = hitById[pin.id];
        if (hit != null) _openWorkSpots(hit);
      },
    );
  }

  Widget _buildList(
    ThemeData theme,
    TripPalette p,
    AppLocalizations l10n,
    List<NearbyWorkHit> hits,
    int totalSpots,
    int radiusKm,
    String areaLabel,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: hits.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              l10n.exploreSummary(hits.length, totalSpots, radiusKm, areaLabel),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          );
        }
        final hit = hits[index - 1];
        final isCurated = hit.work.source == CatalogSourceKind.curatedRoutes;
        return Card(
          key: ValueKey('exploreHit:${hit.work.workId}'),
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isCurated ? p.vermilion : p.wisteriaSoft,
              child: Icon(
                isCurated ? Icons.alt_route : Icons.movie_outlined,
                color: isCurated ? Colors.white : p.wisteria,
              ),
            ),
            title: Text(
              hit.work.displayTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              [
                formatExploreDistance(hit.minDistanceMeters),
                l10n.exploreMatchedSpots(hit.matchedSpotCount),
                isCurated ? l10n.exploreSourceCurated : l10n.exploreSourceAnitabi,
                if (hit.nearestSpotName != null &&
                    hit.nearestSpotName!.isNotEmpty)
                  hit.nearestSpotName!,
              ].join(' · '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openWorkSpots(hit),
          ),
        );
      },
    );
  }
}

class _WorkNearbySpotsSheet extends ConsumerStatefulWidget {
  final NearbyWorkHit hit;
  final double anchorLat;
  final double anchorLng;
  final double radiusMeters;

  const _WorkNearbySpotsSheet({
    required this.hit,
    required this.anchorLat,
    required this.anchorLng,
    required this.radiusMeters,
  });

  @override
  ConsumerState<_WorkNearbySpotsSheet> createState() =>
      _WorkNearbySpotsSheetState();
}

class _WorkNearbySpotsSheetState extends ConsumerState<_WorkNearbySpotsSheet> {
  bool _loading = true;
  String? _error;
  List<DistanceTaggedSpot> _tagged = const [];
  final Set<String> _selectedIds = {};
  bool _showAll = false;
  bool _saving = false;
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    _loadSpots();
  }

  Future<void> _loadSpots() async {
    final generation = ++_loadGeneration;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final spots = await ref
          .read(pilgrimageCatalogProvider)
          .getWorkSpots(widget.hit.work.workId);
      if (!mounted || generation != _loadGeneration) return;
      final tagged = sortSpotsByDistance(
        spots: spots,
        lat: widget.anchorLat,
        lng: widget.anchorLng,
        radiusMeters: widget.radiusMeters,
      );
      final savedPlaces = await ref
          .read(placeRepositoryProvider)
          .getPlaces(visibility: 'saved');
      if (!mounted || generation != _loadGeneration) return;
      final savedKeys = {for (final p in savedPlaces) p.placeKey};
      setState(() {
        _tagged = tagged;
        _selectedIds
          ..clear()
          ..addAll([
            for (final t in tagged)
              if (t.withinRadius &&
                  !savedKeys.contains(
                    catalogSpotPlaceKey(t.spot, widget.hit.work.source),
                  ))
                t.spot.id,
          ]);
        _loading = false;
      });
    } catch (e) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  Future<void> _saveSelected({required bool addToTrip}) async {
    if (_saving || _selectedIds.isEmpty) return;
    final l10n = context.l10n;
    final pickedSpots = [
      for (final t in _tagged)
        if (_selectedIds.contains(t.spot.id)) t.spot,
    ];
    if (pickedSpots.isEmpty) return;

    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final summary = await importCatalogSpots(
        places: ref.read(placeRepositoryProvider),
        work: widget.hit.work,
        spots: pickedSpots,
      );
      if (!mounted) return;

      if (!addToTrip) {
        Navigator.of(context).pop();
        final msg = summary.added == 0
            ? l10n.exploreSavedAllExisting
            : l10n.exploreSavedSummary(summary.added, summary.alreadySaved);
        messenger?.showSnackBar(SnackBar(content: Text(msg)));
        return;
      }

      final placeKeys = [
        for (final s in pickedSpots)
          catalogSpotPlaceKey(s, widget.hit.work.source),
      ];
      final entries = ref.read(libraryEntriesProvider).valueOrNull ?? const [];
      final byKey = {for (final e in entries) e.place.placeKey: e};
      final full = placeKeys.every(byKey.containsKey) && placeKeys.isNotEmpty
          ? placeKeys
              .map((k) => byKey[k]!.tripIds)
              .reduce((a, b) => a.intersection(b))
          : <String>{};

      final trip = await pickTripToAddTo(context, full: full);
      if (trip == null || !mounted) return;

      final result = await ref
          .read(tripStopsControllerProvider.notifier)
          .addFromLibrary(tripId: trip.trip.id, placeKeys: placeKeys);
      if (!mounted) return;
      switch (result) {
        case Failure(:final error):
          messenger?.showSnackBar(
            SnackBar(content: Text(l10n.exploreSaveFailed(error))),
          );
        case Success(:final value):
          Navigator.of(context).pop();
          messenger?.showSnackBar(
            SnackBar(
              content: Text(l10n.exploreAddedToTrip(value, trip.trip.title)),
            ),
          );
      }
    } catch (e) {
      if (!mounted) return;
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.exploreSaveFailed('$e'))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final savedKeys = {
      for (final e in ref.watch(libraryEntriesProvider).valueOrNull ?? const [])
        if (e.isSaved) e.place.placeKey,
    };
    final visible = _showAll
        ? _tagged
        : [
            for (final t in _tagged)
              if (t.withinRadius) t,
          ];
    final hasOutside = _tagged.any((t) => !t.withinRadius);
    final radiusKm = (widget.radiusMeters / 1000).round();

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text(
                widget.hit.work.displayTitle,
                style: theme.textTheme.titleLarge,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (!_loading && _error == null && _tagged.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  children: [
                    ActionChip(
                      label: Text(l10n.exploreSelectAllNearby),
                      onPressed: _saving
                          ? null
                          : () => setState(() {
                                _selectedIds
                                  ..clear()
                                  ..addAll([
                                    for (final t in _tagged)
                                      if (t.withinRadius) t.spot.id,
                                  ]);
                              }),
                    ),
                    ActionChip(
                      label: Text(l10n.exploreSelectNone),
                      onPressed: _saving
                          ? null
                          : () => setState(_selectedIds.clear),
                    ),
                    if (hasOutside)
                      FilterChip(
                        key: const Key('exploreShowAllSpotsToggle'),
                        label: Text(
                          _showAll
                              ? l10n.exploreWithinRadiusOnly(radiusKm)
                              : l10n.exploreShowAllWorkSpots(_tagged.length),
                        ),
                        selected: _showAll,
                        onSelected: (v) => setState(() => _showAll = v),
                      ),
                  ],
                ),
              ),
            const Divider(height: 1),
            Flexible(
              child: _loading
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: 8),
                            Text(l10n.exploreLoadingSpots),
                          ],
                        ),
                      ),
                    )
                  : _error != null
                      ? Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.exploreSpotsLoadFailed(_error!),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              FilledButton(
                                onPressed: _loadSpots,
                                child: Text(l10n.exploreRetry),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          itemCount: visible.length,
                          itemBuilder: (context, i) {
                            final item = visible[i];
                            final spot = item.spot;
                            final key = catalogSpotPlaceKey(
                              spot,
                              widget.hit.work.source,
                            );
                            final alreadySaved = savedKeys.contains(key);
                            final checked = _selectedIds.contains(spot.id);
                            final thumbUrl = spot.imageUrl
                                ?.replaceAll('?plan=h360', '?plan=h160');
                            return CheckboxListTile(
                              key: ValueKey('exploreSpot:${spot.id}'),
                              value: checked,
                              onChanged: _saving
                                  ? null
                                  : (v) => setState(() {
                                        if (v == true) {
                                          _selectedIds.add(spot.id);
                                        } else {
                                          _selectedIds.remove(spot.id);
                                        }
                                      }),
                              secondary: thumbUrl == null || thumbUrl.isEmpty
                                  ? const SizedBox(
                                      width: 56,
                                      height: 42,
                                      child: Icon(Icons.place_outlined),
                                    )
                                  : ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: Image.network(
                                        thumbUrl,
                                        width: 56,
                                        height: 42,
                                        fit: BoxFit.cover,
                                        cacheHeight: 160,
                                        errorBuilder: (_, _, _) =>
                                            const SizedBox(
                                          width: 56,
                                          height: 42,
                                          child: Icon(
                                            Icons.broken_image_outlined,
                                          ),
                                        ),
                                      ),
                                    ),
                              title: Text(
                                spot.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                [
                                  formatExploreDistance(item.distanceMeters),
                                  if (spot.localizedName != null &&
                                      spot.localizedName != spot.name)
                                    spot.localizedName!,
                                  if (alreadySaved)
                                    l10n.exploreAlreadyInLibrary,
                                ].join(' · '),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          },
                        ),
            ),
            if (!_loading && _error == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('exploreAddToTripButton'),
                        onPressed: (_saving || _selectedIds.isEmpty)
                            ? null
                            : () => _saveSelected(addToTrip: true),
                        child: Text(l10n.exploreAddToTrip),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        key: const Key('exploreSaveSpotsButton'),
                        onPressed: (_saving || _selectedIds.isEmpty)
                            ? null
                            : () => _saveSelected(addToTrip: false),
                        child: Text(
                          l10n.exploreSaveToLibrary(_selectedIds.length),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
