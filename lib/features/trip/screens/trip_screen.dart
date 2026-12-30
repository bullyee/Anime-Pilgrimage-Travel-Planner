import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kDebugMode, listEquals;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/database.dart';
import '../../../core/providers/database_provider.dart';
import '../../routes/services/example_route_service.dart';
import '../../../core/utils/app_result.dart';
import '../../planner/providers/planner_providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../sharing/models/trip_member.dart';
import '../../sharing/providers/group_sharing_providers.dart';
import '../../sharing/widgets/invite_sheet.dart';
import '../controllers/trips_controller.dart';
import '../providers/trip_providers.dart';
import '../services/trip_route_export_service.dart';
import '../widgets/place_fold_banner.dart';
import '../widgets/trip_arrival_banner.dart';
import '../widgets/trip_card.dart';
import '../widgets/trip_form_sheet.dart';
import '../widgets/trip_sync_icon.dart';
import 'trip_activity_screen.dart';
import 'trip_members_tab.dart';
import 'trip_photos_tab.dart';
import 'trip_places_tab.dart';
import '../../../shared/widgets/up_button.dart';
import '../../sharing/widgets/signed_out_trip_notice.dart';

enum TripTab {
  places,

  /// Shared trips only.
  photos,
  members;

  /// The tab a `?tab=` link names. Anything else, such as the old `plan`,
  /// `stops` or `overview`, opens the places.
  static TripTab fromQuery(String? name) => switch (name) {
        'members' => members,
        'photos' => photos,
        _ => places,
      };
}

/// One trip, in tabs: its places, by day, the photos its members shared (when
/// it's a shared trip), and who it's shared with. The schedule, with times,
/// opens from the app bar.
class TripScreen extends ConsumerStatefulWidget {
  final String tripId;
  final TripTab initialTab;

  const TripScreen({super.key, required this.tripId, this.initialTab = TripTab.places});

  @override
  ConsumerState<TripScreen> createState() => _TripScreenState();
}

class _TripScreenState extends ConsumerState<TripScreen> with TickerProviderStateMixin {
  TabController? _tabs;

  /// The tabs there are now, in order.
  List<TripTab> _shown = const [];

  /// The Places tab shows the trip map.
  bool _placesMap = false;

  /// The controller for the tabs a shared or private trip has. When sharing
  /// or unsharing changes them, the open tab stays open if it's still there.
  TabController _tabsFor({required bool shared}) {
    final shown = [
      for (final t in TripTab.values)
        if (shared || t != TripTab.photos) t,
    ];
    final old = _tabs;
    if (old != null && listEquals(shown, _shown)) return old;
    final open = old == null ? widget.initialTab : _shown[old.index];
    final tabs = TabController(length: shown.length, vsync: this, initialIndex: math.max(0, shown.indexOf(open)))
      ..addListener(_onTabChanged);
    if (old != null) {
      old.removeListener(_onTabChanged);
      // The tab bar and pages still hold it until this build is done.
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
    _shown = shown;
    return _tabs = tabs;
  }

  @override
  void dispose() {
    _tabs?.removeListener(_onTabChanged);
    _tabs?.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    final tabs = _tabs!;
    // Leaving Places disposes it, so it comes back as the list.
    if (_shown[tabs.index] != TripTab.places) _placesMap = false;
    if (!tabs.indexIsChanging) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tripAsync = ref.watch(tripDetailProvider(widget.tripId));
    return tripAsync.when(
      loading: () => Scaffold(appBar: AppBar(leading: UpButton.ifAlone(context, fallback: '/trips')), body: const Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(appBar: AppBar(leading: UpButton.ifAlone(context, fallback: '/trips')), body: Center(child: Text(context.l10n.tripPlanLoadFailed('$e')))),
      data: (trip) {
        if (trip == null || trip.deletedAt != null) {
          return Scaffold(appBar: AppBar(leading: UpButton.ifAlone(context, fallback: '/trips')), body: Center(child: Text(context.l10n.tripPlanDeleted)));
        }
        return _scaffold(context, trip);
      },
    );
  }

  Widget _scaffold(BuildContext context, Trip trip) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final blocks = ref.watch(tripResolvedBlockDatesProvider(trip.id));
    final dated = blocks.where((b) => !b.isBackup && b.date != null).toList();
    final dayCount = blocks.where((b) => !b.isBackup).length;
    final subtitle = dated.isNotEmpty
        ? tripDateLine(firstDate: dated.first.date, lastDate: dated.last.date, l10n: l10n, locale: context.dateLocale)
        : dayCount == 0
            ? ''
            : l10n.tripPlanDayCount(dayCount);
    final role = ref.watch(myTripRoleProvider(trip.id));
    final subline = [
      if (subtitle.isNotEmpty) subtitle,
      if (role == TripMemberRole.viewer) l10n.tripPlanViewOnly,
    ].join(' · ');
    final canEdit = ref.watch(canEditTripProvider(trip.id));
    final shared = trip.sharing == 'group';
    final tabs = _tabsFor(shared: shared);
    final tab = _shown[tabs.index];
    final hasAccess = !shared || role != null;
    final menu = [
      if (canEdit) PopupMenuItem(value: 'edit', child: Text(l10n.tripPlanEditTrip)),
      if (hasAccess) ...[
        PopupMenuItem(value: 'export_gpx', child: Text(l10n.tripPlanExportGpx)),
        PopupMenuItem(value: 'export_geojson', child: Text(l10n.tripPlanExportGeoJson)),
        // A developer tool for making the example routes (web/routes/).
        if (kDebugMode) const PopupMenuItem(value: 'export_example', child: Text('Export as example route (dev)')),
      ],
      if (hasAccess) PopupMenuItem(value: 'trash', child: Text(l10n.tripPlanRecentlyDeleted)),
      if (role == TripMemberRole.owner) PopupMenuItem(value: 'delete', child: Text(l10n.tripPlanDeleteTrip)),
      if (shared && role != null && role != TripMemberRole.owner)
        PopupMenuItem(value: 'leave', child: Text(l10n.tripPlanLeaveTrip)),
    ];

    return Scaffold(
      appBar: AppBar(
        leading: UpButton.ifAlone(context, fallback: '/trips'),
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Flexible(child: Text(trip.title, maxLines: 1, overflow: TextOverflow.ellipsis)),
                if (shared)
                  TripSyncIcon(tripId: trip.id, padding: const EdgeInsets.only(left: 6)),
              ],
            ),
            if (subline.isNotEmpty)
              Text(
                subline,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
          ],
        ),
        actions: [
          IconButton(
            key: const Key('tripSchedule'),
            tooltip: context.l10n.tripSchedule,
            icon: const Icon(Icons.schedule),
            onPressed: () => context.push('/trips/${trip.id}/schedule'),
          ),
          if (shared && hasAccess) TripActivityButton(tripId: trip.id),
          IconButton(
            tooltip: l10n.tripPlanPilgrimageMap,
            icon: const Icon(Icons.map_outlined),
            onPressed: () => context.push('/trips/${trip.id}/map'),
          ),
          if (role == TripMemberRole.owner || role == TripMemberRole.editor)
            IconButton(
              tooltip: l10n.tripPlanInvitePeople,
              icon: const Icon(Icons.person_add_alt_1_outlined),
              onPressed: () => showInviteSheet(context, trip),
            ),
          if (menu.isNotEmpty)
            PopupMenuButton<String>(
              key: const Key('tripMenu'),
              onSelected: (value) {
                if (value == 'edit') _editTrip(context, trip);
                if (value == 'export_gpx') _exportRoute(context, trip, isGeoJson: false);
                if (value == 'export_geojson') _exportRoute(context, trip, isGeoJson: true);
                if (value == 'export_example') _exportExample(context, trip);
                if (value == 'trash') context.push('/trips/${trip.id}/trash');
                if (value == 'delete') _deleteTrip(context, trip);
                if (value == 'leave') leaveTrip(context, ref, trip);
              },
              itemBuilder: (_) => menu,
            ),
        ],
        bottom: TabBar(
          controller: tabs,
          tabs: [
            for (final t in _shown)
              Tab(
                text: switch (t) {
                  TripTab.places => l10n.tripTabPlaces,
                  TripTab.photos => l10n.tripTabPhotos,
                  TripTab.members => l10n.tripTabMembers,
                },
              ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (shared && ref.watch(signedOutProvider)) const SignedOutTripStrip(),
          if (shared) TripArrivalBanner(trip: trip),
          PlaceFoldBanner(trip: trip),
          Expanded(
            child: TabBarView(
              controller: tabs,
              // The trip map pans sideways, so it doesn't swipe to Members.
              physics: _placesMap ? const NeverScrollableScrollPhysics() : null,
              children: [
                for (final t in _shown)
                  switch (t) {
                    TripTab.places => TripPlacesTab(tripId: trip.id, onMapChanged: (map) => setState(() => _placesMap = map)),
                    TripTab.photos => TripPhotosTab(tripId: trip.id),
                    TripTab.members => TripMembersTab(trip: trip),
                  },
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: tab == TripTab.places && canEdit && !_placesMap
          ? FloatingActionButton.extended(
              key: const Key('addPlaces'),
              onPressed: () => openAddStopsSheet(context, trip.id),
              icon: const Icon(Icons.add),
              label: Text(context.l10n.placesAddPlaces),
            )
          : null,
    );
  }

  Future<void> _editTrip(BuildContext context, Trip trip) async {
    final form = await showTripForm(context, editing: trip);
    if (form == null || !context.mounted) return;
    final result = await ref.read(tripsControllerProvider.notifier).updateTrip(
          tripId: trip.id,
          title: form.title,
          description: form.description,
          startDate: form.startDate,
        );
    if (!context.mounted) return;
    if (result case Failure(:final error)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _deleteTrip(BuildContext context, Trip trip) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.tripPlanDeleteTitle(trip.title)),
        content: Text(
          trip.sharing == 'group' ? context.l10n.tripPlanDeleteBodyShared : context.l10n.tripPlanDeleteBody,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(context.l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(context.l10n.commonDelete)),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final result = await ref.read(tripsControllerProvider.notifier).deleteTrip(trip.id);
    if (!context.mounted) return;
    switch (result) {
      case Success():
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/trips');
        }
      case Failure(:final error):
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.tripPlanDeleteFailed(error))));
    }
  }

  /// Saves the trip as an example route file, to put in `web/routes/`.
  Future<void> _exportExample(BuildContext context, Trip trip) async {
    final messenger = ScaffoldMessenger.of(context);
    final loading = context.l10n.tripPlanStillLoading;
    final share = ref.read(shareRouteFileProvider);
    final view = ref.read(plannerViewProvider(trip.id)).valueOrNull;
    if (view == null) {
      messenger.showSnackBar(SnackBar(content: Text(loading)));
      return;
    }
    final db = ref.read(databaseProvider);
    final stopIds = [for (final s in await ref.read(tripRepositoryProvider).getStopsForTrip(trip.id)) s.id];
    final frames = await (db.select(db.newReferenceImages)..where((f) => f.stopId.isIn(stopIds))).get();
    final labels = await (db.select(db.labels)..where((l) => l.kind.equals('anime'))).get();
    final anime = {for (final l in labels) l.id: l.name};
    if (!mounted) return;
    final used = <String>{for (final f in frames) ?anime[f.animeLabelId]};
    final export = exportExampleRoute(trip: trip, view: view, frames: frames, animeOfLabel: anime, anime: used.toList());
    final route = export.route;
    try {
      await share(TripRouteExportResult(
        content: '${const JsonEncoder.withIndent('  ').convert(route.toJson())}\n',
        fileName: '${route.id}.json',
        mimeType: 'application/json',
        subject: route.title,
        stopCount: route.placeCount,
        skippedCount: export.skippedFrames,
      ));
      messenger.showSnackBar(SnackBar(
        content: Text('Exported ${route.placeCount} places, ${route.frameCount} frames '
            '(${export.framesWithoutPicture} without a picture, ${export.skippedFrames} left out).'),
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text("Couldn't export: $e")));
    }
  }

  Future<void> _exportRoute(BuildContext context, Trip trip, {required bool isGeoJson}) async {
    final view = ref.read(plannerViewProvider(trip.id)).valueOrNull;
    if (view == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.tripPlanStillLoading)),
      );
      return;
    }

    final exporter = ref.read(tripRouteExportServiceProvider);
    final result = isGeoJson
        ? exporter.exportGeoJson(trip: trip, plannerView: view)
        : exporter.exportGpx(trip: trip, plannerView: view);

    if (result.stopCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.tripPlanExportNoCoordinates)),
      );
      return;
    }

    try {
      await ref.read(shareRouteFileProvider)(result);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.skippedCount > 0
                ? context.l10n.tripPlanExportedSkipped(result.stopCount, result.skippedCount)
                : context.l10n.tripPlanExported(result.stopCount),
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.tripPlanExportFailed('$e'))),
      );
    }
  }
}
