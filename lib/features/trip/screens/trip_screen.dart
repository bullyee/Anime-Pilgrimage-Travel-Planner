import 'dart:convert';

import 'package:flutter/foundation.dart' show kDebugMode;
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
import '../../templates/widgets/publish_template_sheet.dart';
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
import 'trip_places_tab.dart';
import '../../../shared/widgets/up_button.dart';
import '../../sharing/widgets/signed_out_trip_notice.dart';

enum TripTab {
  places,
  members;

  /// The tab a `?tab=` link names. Anything else, such as the old `plan`,
  /// `stops` or `overview`, opens the places.
  static TripTab fromQuery(String? name) => name == 'members' ? members : places;
}

/// One trip, in two tabs: its places, by day, and who it's shared with. The
/// schedule, with times, opens from the app bar.
class TripScreen extends ConsumerStatefulWidget {
  final String tripId;
  final TripTab initialTab;

  const TripScreen({super.key, required this.tripId, this.initialTab = TripTab.places});

  @override
  ConsumerState<TripScreen> createState() => _TripScreenState();
}

class _TripScreenState extends ConsumerState<TripScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs =
      TabController(length: TripTab.values.length, vsync: this, initialIndex: widget.initialTab.index);

  /// The Places tab shows the trip map.
  bool _placesMap = false;

  @override
  void initState() {
    super.initState();
    _tabs.addListener(_onTabChanged);
  }

  @override
  void dispose() {
    _tabs.removeListener(_onTabChanged);
    _tabs.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    // Leaving Places disposes it, so it comes back as the list.
    if (_tabs.index != TripTab.places.index) _placesMap = false;
    if (!_tabs.indexIsChanging) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tripAsync = ref.watch(tripDetailProvider(widget.tripId));
    return tripAsync.when(
      loading: () => Scaffold(appBar: AppBar(leading: UpButton.ifAlone(context, fallback: '/trips')), body: const Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(appBar: AppBar(leading: UpButton.ifAlone(context, fallback: '/trips')), body: Center(child: Text("Couldn't load this trip: $e"))),
      data: (trip) {
        if (trip == null || trip.deletedAt != null) {
          return Scaffold(appBar: AppBar(leading: UpButton.ifAlone(context, fallback: '/trips')), body: const Center(child: Text('This trip was deleted.')));
        }
        return _scaffold(context, trip);
      },
    );
  }

  Widget _scaffold(BuildContext context, Trip trip) {
    final theme = Theme.of(context);
    final blocks = ref.watch(tripResolvedBlockDatesProvider(trip.id));
    final dated = blocks.where((b) => !b.isBackup && b.date != null).toList();
    final dayCount = blocks.where((b) => !b.isBackup).length;
    final subtitle = dated.isNotEmpty
        ? tripDateLine(firstDate: dated.first.date, lastDate: dated.last.date)
        : switch (dayCount) {
            0 => '',
            1 => '1 day',
            final n => '$n days',
          };
    final tab = TripTab.values[_tabs.index];
    final role = ref.watch(myTripRoleProvider(trip.id));
    final subline = [
      if (subtitle.isNotEmpty) subtitle,
      if (role == TripMemberRole.viewer) 'View only',
    ].join(' · ');
    final canEdit = ref.watch(canEditTripProvider(trip.id));
    final shared = trip.sharing == 'group';
    final hasAccess = !shared || role != null;
    final menu = [
      if (canEdit) const PopupMenuItem(value: 'edit', child: Text('Edit trip')),
      if (hasAccess) ...[
        PopupMenuItem(value: 'publish_template', child: Text(context.l10n.templatePublishMenu)),
        const PopupMenuItem(value: 'export_gpx', child: Text('Export route (GPX)')),
        const PopupMenuItem(value: 'export_geojson', child: Text('Export route (GeoJSON)')),
        // A developer tool for making the example routes (web/routes/).
        if (kDebugMode) const PopupMenuItem(value: 'export_example', child: Text('Export as example route (dev)')),
      ],
      if (hasAccess) const PopupMenuItem(value: 'trash', child: Text('Recently deleted')),
      if (role == TripMemberRole.owner) const PopupMenuItem(value: 'delete', child: Text('Delete trip')),
      if (shared && role != null && role != TripMemberRole.owner)
        const PopupMenuItem(value: 'leave', child: Text('Leave trip')),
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
            tooltip: 'Pilgrimage map',
            icon: const Icon(Icons.map_outlined),
            onPressed: () => context.push('/trips/${trip.id}/map'),
          ),
          if (role == TripMemberRole.owner || role == TripMemberRole.editor)
            IconButton(
              tooltip: 'Invite people',
              icon: const Icon(Icons.person_add_alt_1_outlined),
              onPressed: () => showInviteSheet(context, trip),
            ),
          if (menu.isNotEmpty)
            PopupMenuButton<String>(
              key: const Key('tripMenu'),
              onSelected: (value) {
                if (value == 'edit') _editTrip(context, trip);
                if (value == 'publish_template') showPublishTemplateSheet(context, trip);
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
          controller: _tabs,
          tabs: [Tab(text: context.l10n.tripTabPlaces), Tab(text: context.l10n.tripTabMembers)],
        ),
      ),
      body: Column(
        children: [
          if (shared && ref.watch(signedOutProvider)) const SignedOutTripStrip(),
          if (shared) TripArrivalBanner(trip: trip),
          PlaceFoldBanner(trip: trip),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              // The trip map pans sideways, so it doesn't swipe to Members.
              physics: _placesMap ? const NeverScrollableScrollPhysics() : null,
              children: [
                TripPlacesTab(tripId: trip.id, onMapChanged: (map) => setState(() => _placesMap = map)),
                TripMembersTab(trip: trip),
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
        title: Text('Delete “${trip.title}”?'),
        content: Text(
          trip.sharing == 'group'
              ? 'Its days, stops and schedule go too, for everyone in it. For 30 days you can restore it from My Trips → Recently deleted.'
              : 'Its days, stops and schedule go too. For 30 days you can restore it from My Trips → Recently deleted.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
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
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Couldn't delete the trip: $error")));
    }
  }

  /// Saves the trip as an example route file, to put in `web/routes/`.
  Future<void> _exportExample(BuildContext context, Trip trip) async {
    final messenger = ScaffoldMessenger.of(context);
    final share = ref.read(shareRouteFileProvider);
    final view = ref.read(plannerViewProvider(trip.id)).valueOrNull;
    if (view == null) {
      messenger.showSnackBar(const SnackBar(content: Text('Trip details are still loading.')));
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
        const SnackBar(content: Text('Trip details are still loading.')),
      );
      return;
    }

    final exporter = ref.read(tripRouteExportServiceProvider);
    final result = isGeoJson
        ? exporter.exportGeoJson(trip: trip, plannerView: view)
        : exporter.exportGpx(trip: trip, plannerView: view);

    if (result.stopCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('None of the stops in this trip have coordinates to export.')),
      );
      return;
    }

    try {
      await ref.read(shareRouteFileProvider)(result);
      if (!context.mounted) return;
      final skippedMsg = result.skippedCount > 0
          ? ' (${result.skippedCount} without coordinates skipped)'
          : '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Exported ${result.stopCount} ${result.stopCount == 1 ? 'stop' : 'stops'}$skippedMsg.',
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Couldn't export route: $e")),
      );
    }
  }
}
