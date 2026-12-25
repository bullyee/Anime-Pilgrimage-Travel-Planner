import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/database/database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/app_result.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/name_dialog.dart';
import '../../camera/services/anime_camera_launcher.dart';
import '../../trip/controllers/trip_stops_controller.dart';
import '../../trip/models/trip_summary.dart';
import '../../trip/providers/trip_list_providers.dart';
import '../controllers/library_controller.dart';
import '../controllers/place_controller.dart';
import '../models/frames.dart';
import '../models/library_entry.dart';
import '../models/place_diff.dart';
import '../providers/library_providers.dart';
import '../providers/place_comparison_providers.dart';
import '../providers/place_providers.dart';
import '../services/place_compare_kept.dart';
import '../services/place_display_name.dart';
import '../widgets/label_widgets.dart';
import '../widgets/place_compare.dart';
import '../widgets/place_page_parts.dart';
import '../widgets/trip_picker.dart';
import '../../../shared/widgets/up_button.dart';

/// One place in the library: its anime frames first, with the camera one
/// tap away, then its facts, and then what is only the user's own: their
/// note, their visits and their photos. The pencil turns the page itself
/// into a form.
class PlaceScreen extends ConsumerStatefulWidget {
  final String placeKey;

  const PlaceScreen({super.key, required this.placeKey});

  @override
  ConsumerState<PlaceScreen> createState() => _PlaceScreenState();
}

class _PlaceScreenState extends ConsumerState<PlaceScreen> {
  int _frame = 0;

  /// What edit mode is changing, or null outside it.
  EditDraft? _draft;
  String? _editingInitialDisplayName;
  String? _nameError;
  bool _saving = false;

  String get _key => widget.placeKey;
  PlaceController get _place => ref.read(placeControllerProvider.notifier);

  @override
  void dispose() {
    _draft?.dispose();
    super.dispose();
  }

  void _report(AppResult<dynamic> result, [String? ok]) {
    if (!mounted) return;
    // The newest outcome replaces the one on screen instead of queueing.
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    switch (result) {
      case Failure(:final error):
        messenger.showSnackBar(SnackBar(content: Text(error)));
      case Success():
        if (ok != null) messenger.showSnackBar(SnackBar(content: Text(ok)));
    }
  }

  void _edit(Place place, Locale locale) {
    final displayName = placeDisplayName(place, locale);
    setState(() {
      _nameError = null;
      _editingInitialDisplayName = displayName;
      _draft = EditDraft(
        PlaceFacts(
          name: displayName,
          address: place.address,
          accessTips: place.accessTips,
          description: place.description,
          businessHours: place.businessHours,
          contactInfo: place.contactInfo,
          links: place.links,
        ),
        notes: {'mine': place.privateNote},
      );
    });
  }

  void _leaveEdit() => setState(() {
        _draft?.dispose();
        _draft = null;
        _editingInitialDisplayName = null;
      });

  Future<void> _done(Place place) async {
    final draft = _draft;
    if (_saving || draft == null) return;
    if (!draft.changed) return _leaveEdit();
    if (draft.name.text.trim().isEmpty) {
      setState(() => _nameError = context.l10n.placeNameRequired);
      return;
    }
    setState(() => _saving = true);
    try {
      if (draft.factsChanged) {
        final initialName = (_editingInitialDisplayName ?? place.name).trim();
        final nameChanged = draft.name.text.trim() != initialName;
        final facts = nameChanged
            ? draft.facts
            : PlaceFacts(
                name: place.name,
                address: draft.facts.address,
                description: draft.facts.description,
                accessTips: draft.facts.accessTips,
                businessHours: draft.facts.businessHours,
                contactInfo: draft.facts.contactInfo,
                links: draft.facts.links,
              );
        final result = await _place.updateFacts(
          _key,
          facts,
          clearChineseName: nameChanged,
        );
        if (result is Failure) return _report(result);
      }
      if (draft.noteChanged('mine')) {
        final result = await _place.setNote(_key, draft.notes['mine']!.text);
        if (result is Failure) return _report(result);
      }
      if (!mounted) return;
      _leaveEdit();
      _report(const Success(null), context.l10n.placeSaved);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _cancel() async {
    if (_draft?.changed ?? false) {
      if (!await confirmDiscard(context)) return;
    }
    if (mounted) _leaveEdit();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final placeAsync = ref.watch(placeDetailProvider(_key));
    final place = placeAsync.valueOrNull;
    if (place == null) {
      return Scaffold(
        appBar: AppBar(leading: UpButton.ifAlone(context, fallback: '/library')),
        body: Center(
          child: placeAsync.isLoading ? const CircularProgressIndicator() : Text(l10n.libraryPlaceGone),
        ),
      );
    }
    final locale = localeForContext(context);
    final displayName = placeDisplayName(place, locale);
    final frames = ref.watch(placeReferenceImagesProvider(_key)).valueOrNull ?? const <NewReferenceImage>[];
    final visibleFrames = [for (final f in frames) if (frameHasImage(f)) f];
    if (_frame >= visibleFrames.length) _frame = 0;
    final current = visibleFrames.isEmpty ? null : visibleFrames[_frame];
    final draft = _draft;
    final facts = placeFacts(place, l10n: l10n);
    // Anitabi changed the spot since the import (from data already on the phone).
    final anitabiDiff = draft == null ? ref.watch(anitabiPlaceDiffProvider(_key)).valueOrNull : null;
    final entry = ref.watch(libraryEntriesProvider).valueOrNull?.where((e) => e.place.placeKey == _key).firstOrNull;
    final trips = [
      for (final t in ref.watch(tripSummariesProvider).valueOrNull ?? const <TripSummary>[])
        if (entry?.tripIds.contains(t.trip.id) ?? false) t,
    ];
    final note = place.privateNote?.trim() ?? '';

    return PopScope(
      // Back leaves edit mode first, asking before it drops changes.
      canPop: draft == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _cancel();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: UpButton.ifAlone(context, fallback: '/library'),
          centerTitle: false,
          title: Text(draft == null ? displayName : l10n.placeEditingTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            EditModeButton(editing: draft != null, onEdit: () => _edit(place, locale), onDone: () => _done(place)),
            if (draft == null)
              PopupMenuButton<String>(
                tooltip: l10n.libraryMoreTooltip,
                onSelected: (action) => _onMenu(action, place, current),
                itemBuilder: (ctx) => [
                  PopupMenuItem(value: 'frames', child: Text(ctx.l10n.placeAddAnimeFrames)),
                  if (current != null) PopupMenuItem(value: 'cover', child: Text(ctx.l10n.placeUseAsCoverMenu)),
                  PopupMenuItem(
                    value: 'remove',
                    child: Text(place.visibility == 'saved' ? ctx.l10n.libraryRemoveFromLibrary : ctx.l10n.placeSaveToLibrary),
                  ),
                ],
              ),
          ],
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final padH = constraints.maxWidth > 840 ? (constraints.maxWidth - 840) / 2 : 0.0;
            return ListView(
              padding: EdgeInsets.fromLTRB(padH, 0, padH, 32),
              children: [
                FrameHero(
                  frames: visibleFrames,
                  index: _frame,
                  onPage: (i) => setState(() => _frame = i),
                  onAdd: _addFrame,
                  onOpen: (i) => _openFrame(visibleFrames, i, place),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PageActions(
                    frame: current,
                    onShoot: () => shootWithFrames(context, ref, placeKey: _key, frames: visibleFrames, index: _frame),
                    onFloat: current == null ? null : () => _float(current),
                    onDirections: () => _directions(place),
                    last: (icon: Icons.playlist_add, label: l10n.placeAddToTrip, onTap: () => _addToTrip(place)),
                  ),
                  const SizedBox(height: 16),
                  _TitleBlock(place: place, placeKey: _key, draft: draft, nameError: _nameError),
                  const SizedBox(height: 8),
                  VisitsRow(placeKey: _key, onHere: () async {
                    final result = await _place.addVisitToday(_key);
                    if (!mounted) return;
                    final msgL10n = this.context.l10n;
                    _report(result, switch (result) {
                      Success(value: false) => msgL10n.placeVisitAlreadyToday,
                      _ => msgL10n.placeVisitAddedToday,
                    });
                  }),
                  const SizedBox(height: 14),
                  ...spaced([
                    if (anitabiDiff != null)
                      PlaceCompareHint(diff: anitabiDiff, sides: CompareSides.anitabi, onTap: () => _compareWithAnitabi(anitabiDiff)),
                    if (draft != null)
                      FactsFields(title: l10n.placeAboutThisSpot, draft: draft)
                    else if (anyFacts(facts))
                      FactsCard(title: l10n.placeAboutThisSpot, facts: facts),
                    if (trips.isNotEmpty) _TripsCard(trips: trips),
                    if (draft != null)
                      NoteField(
                        title: l10n.placeMyNote,
                        controller: draft.notes['mine']!,
                        hint: l10n.placeMyNoteHint,
                        scope: SectionScope.onlyYou,
                        fieldKey: const Key('placeNoteField'),
                      )
                    else if (note.isNotEmpty)
                      NoteView(title: l10n.placeMyNote, note: note, scope: SectionScope.onlyYou),
                    PhotosCard(
                      placeKey: _key,
                      frames: frames,
                      onAdd: () async => _report(await _place.addPhotosFromGallery(_key)),
                    ),
                    LocationCard(
                      lat: place.lat,
                      lng: place.lng,
                      onMovePin: draft == null ? null : () => context.push('/library/places/${Uri.encodeComponent(_key)}/location'),
                    ),
                    if (place.source != null) SourceNote(sourceLine(place.source!, l10n: l10n)),
                  ]),
                ],
              ),
            ),
          ],
        );
      },
    ),
  ),
);
}

  Future<String?> _resolveFramePath(NewReferenceImage frame) async {
    final path = await framePath(ref, frame);
    if (path == null && mounted) {
      _report(Failure(context.l10n.placeFrameNotOnPhone));
    }
    return path;
  }

  Future<void> _addFrame() async {
    final method = await showAddPlaceFrameSheet(context);
    if (method == null || !mounted) return;
    switch (method) {
      case AddFrameMethod.gallery:
        final result = await _place.addFramesFromGallery(_key);
        if (!mounted) return;
        if (result case Success(:final value) when value > 0) {
          _report(result, context.l10n.placeAddedGalleryFrames(value));
        } else if (result is Failure) {
          _report(result);
        }
      case AddFrameMethod.link:
        final input = await askFrameImageUrl(context);
        if (input == null || !mounted) return;
        final result = await _place.addFrameFromUrl(_key, url: input.url, episode: input.episode);
        if (!mounted) return;
        _report(result, context.l10n.placeAddedImageLink);
    }
  }

  Future<void> _float(NewReferenceImage frame) async {
    final path = await _resolveFramePath(frame);
    if (path == null || !mounted) return;
    await floatReferenceImage(context, path);
  }

  Future<void> _setCover(NewReferenceImage frame) async {
    final path = frame.localPath ?? (frame.remoteUrl != null ? await framePath(ref, frame) : null);
    if (path == null && frame.remoteUrl == null) {
      if (mounted) _report(Failure(context.l10n.placeFrameNotOnPhone));
      return;
    }
    final result = await _place.setCover(_key, path, remoteUrl: frame.remoteUrl);
    if (!mounted) return;
    _report(result, context.l10n.placeCoverUpdated);
  }

  Future<void> _onMenu(String action, Place place, NewReferenceImage? current) async {
    final displayName = placeDisplayName(place, localeForContext(context));
    switch (action) {
      case 'frames':
        await _addFrame();
      case 'cover':
        if (current != null) await _setCover(current);
      case 'remove':
        if (place.visibility != 'saved') {
          final result = await ref.read(libraryControllerProvider.notifier).saveToLibrary(_key);
          if (!mounted) return;
          _report(result, context.l10n.placeSavedToLibrary);
          return;
        }
        final entry = ref.read(libraryEntriesProvider).valueOrNull?.where((e) => e.place.placeKey == _key).firstOrNull;
        if (entry == null) return;
        if (entry.tripIds.isEmpty) {
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (context) {
              final dL10n = context.l10n;
              return AlertDialog(
                title: Text(dL10n.placeDeleteTitle(displayName)),
                content: Text(dL10n.placeDeleteBody),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context, false), child: Text(dL10n.commonCancel)),
                  FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(dL10n.commonDelete)),
                ],
              );
            },
          );
          if (confirmed != true) return;
        }
        final result = await ref.read(libraryControllerProvider.notifier).removeFromLibrary(entry);
        if (!mounted) return;
        if (result case Success(value: RemovedPlace.deleted)) {
          context.pop();
        }
        final msgL10n = context.l10n;
        _report(result, entry.tripIds.isEmpty ? msgL10n.placeDeleted(displayName) : msgL10n.placeRemovedKeptInTrips);
    }
  }

  Future<void> _directions(Place place) async {
    if (!await openDirections(place.lat, place.lng) && mounted) {
      _report(Failure(context.l10n.placeDirectionsFailed));
    }
  }

  /// The side-by-side of the place and Anitabi's spot. Use this writes
  /// Anitabi's value into the place; Keep mine hides the difference until
  /// Anitabi changes it again.
  Future<void> _compareWithAnitabi(PlaceDiff diff) {
    final l10n = context.l10n;
    return showCompareSheet(
      context,
      diff: diff,
      sides: CompareSides.anitabi,
      onKeep: (d) async {
        await ref.read(placeCompareKeptProvider.notifier).keep(PlaceCompareKept.anitabi, _key, d.field, d.remoteValue);
        return null;
      },
      onUse: (d) async {
        final spot = await ref.read(cachedAnitabiSpotProvider(_key).future);
        if (spot == null) return l10n.placeAnitabiMissing;
        try {
          await ref.read(placeComparisonServiceProvider).applyAnitabiToPlace(_key, spot, fieldsToUpdate: [d.field]);
          return null;
        } catch (e) {
          return l10n.placeUpdateFailed(e.toString());
        }
      },
    );
  }

  Future<void> _addToTrip(Place place) async {
    final inTrips = ref.read(libraryEntriesProvider).valueOrNull?.where((e) => e.place.placeKey == _key).firstOrNull?.tripIds ?? const {};
    final trip = await pickTripToAddTo(context, full: inTrips, allowRepeat: true);
    if (trip == null || !mounted) return;
    final l10n = context.l10n;
    final again = inTrips.contains(trip.trip.id);
    String? name;
    if (again) {
      final displayName = placeDisplayName(place, localeForContext(context));
      // A second stop of the same place needs a name of its own to tell the two apart.
      name = await askName(
        context,
        title: l10n.placeAddAgainTitle(displayName),
        action: l10n.placeAddSecondStopAction,
        initial: '$displayName (2)',
        message: l10n.placeAddAgainMessage(trip.trip.title),
      );
      if (name == null || !mounted) return;
    }
    final result = await ref.read(tripStopsControllerProvider.notifier).addFromLibrary(
          tripId: trip.trip.id,
          placeKeys: [_key],
          repeat: again,
          names: {_key: ?name},
        );
    if (!mounted) return;
    _report(result, context.l10n.placeAddedToTrip(trip.trip.title));
  }

  Future<void> _openFrame(List<NewReferenceImage> frames, int index, Place place) async {
    final frame = frames[index];
    final path = await _resolveFramePath(frame);
    if (path == null || !mounted) return;
    final l10n = context.l10n;
    var deleting = false;
    late final MaterialPageRoute<void> route;
    route = MaterialPageRoute<void>(
      builder: (_) => ImageViewer(
        path: path,
        title: frameCaption(frame) ?? l10n.placeAnimeFrameFallback,
        actions: [
          ViewerAction(
            l10n.placeTakePhoto,
            () => shootWithFrames(context, ref, placeKey: _key, frames: frames, index: index),
            primary: true,
          ),
          ViewerAction(l10n.placeUseAsCover, () async => _setCover(frame)),
          ViewerAction(l10n.commonDelete, () async {
            if (deleting) return;
            deleting = true;
            try {
              final result = await _place.deleteFrame(frame);
              if (!mounted) return;
              _report(result, context.l10n.placeDeletedFrame);
              if (result is Success && route.isCurrent && Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            } finally {
              deleting = false;
            }
          }),
        ],
      ),
    );
    await Navigator.of(context).push(route);
  }
}

/// A place's facts in the order its page shows them.
List<(String, String?)> placeFacts(Place place, {AppLocalizations? l10n}) => [
      (l10n?.placeFactGettingThere ?? 'Getting there', place.accessTips),
      (l10n?.placeFactAbout ?? 'About', place.description),
      (l10n?.placeFactHours ?? 'Hours', place.businessHours),
      (l10n?.placeFactContact ?? 'Contact', place.contactInfo),
      (l10n?.placeFactLinks ?? 'Links', place.links),
    ];

/// Opens directions to a point in the maps app, and says whether one opened.
Future<bool> openDirections(double lat, double lng) =>
    launchUrl(Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng'), mode: LaunchMode.externalApplication);

/// The name, address and labels. In edit mode the name and address are
/// fields, and labels can be added and taken off.
class _TitleBlock extends ConsumerWidget {
  final Place place;
  final String placeKey;
  final EditDraft? draft;
  final String? nameError;

  const _TitleBlock({required this.place, required this.placeKey, required this.draft, required this.nameError});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final labels = ref.watch(placeLabelsProvider(placeKey)).valueOrNull ?? const <Label>[];
    final allLabels = ref.watch(labelsListProvider(null)).valueOrNull ?? const <Label>[];
    final controller = ref.read(libraryControllerProvider.notifier);
    final sorted = [...labels]..sort((a, b) => '${labelKinds.indexOf(a.kind)}${a.name}'.compareTo('${labelKinds.indexOf(b.kind)}${b.name}'));
    final editing = draft != null;
    final locale = localeForContext(context);
    final displayName = placeDisplayName(place, locale);
    final secondaryName = placeSecondaryName(place, locale);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (editing)
          NameFields(draft: draft!, nameError: nameError)
        else ...[
          Text(displayName, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          if (secondaryName != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                secondaryName,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          if (place.address?.trim().isNotEmpty ?? false)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Icon(Icons.place_outlined, size: 16, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Expanded(child: Text(place.address!, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
                ],
              ),
            ),
        ],
        if (editing || sorted.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final l in sorted) LabelPill(label: l, onRemove: editing ? () => controller.removeLabel(placeKey, l.id) : null),
              if (editing)
                ActionChip(
                  avatar: const Icon(Icons.add, size: 18),
                  label: Text(context.l10n.placeLabelChip),
                  onPressed: () async {
                    final picked = await showAddLabelSheet(context, labels: allLabels, exclude: labels.map((l) => l.id).toSet());
                    if (picked != null) await controller.addLabel(placeKey, kind: picked.$1, name: picked.$2);
                  },
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Where a spot's data came from, with Anitabi's license.
String sourceLine(String source, {AppLocalizations? l10n}) =>
    source.toLowerCase() == 'anitabi'
        ? (l10n?.placeSourceAnitabi ?? 'Spot data from Anitabi, CC BY-NC-SA 4.0')
        : (l10n?.placeSourceOther(source) ?? 'Spot data from $source');

class _TripsCard extends StatelessWidget {
  final List<TripSummary> trips;

  const _TripsCard({required this.trips});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return PageSection(
      title: l10n.placeInYourTrips,
      child: Column(
        children: [
          for (final t in trips)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(backgroundColor: theme.trip.teaSoft, foregroundColor: theme.trip.tea, child: const Icon(Icons.flight_takeoff, size: 20)),
              title: Text(t.trip.title),
              subtitle: Text(tripLine(t, l10n: l10n)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/trips/${t.trip.id}?tab=stops'),
            ),
        ],
      ),
    );
  }
}

String tripLine(TripSummary t, {AppLocalizations? l10n}) {
  if (t.firstDate == null || t.lastDate == null) return l10n?.placeNoDatesYet ?? 'No dates yet';
  DateFormat f = DateFormat.MMMd();
  final locale = l10n?.localeName;
  if (locale != null) {
    try {
      if (DateFormat.localeExists(locale)) {
        f = DateFormat.MMMd(locale);
      }
    } catch (_) {
      // Fall back to default locale formatting if date symbols aren't initialized.
    }
  }
  return t.firstDate == t.lastDate ? f.format(t.firstDate!) : '${f.format(t.firstDate!)} – ${f.format(t.lastDate!)}';
}
