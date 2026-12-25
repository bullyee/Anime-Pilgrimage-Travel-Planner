import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/app_result.dart';
import '../../../core/utils/schedule_logic.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/name_dialog.dart';
import '../../camera/services/anime_camera_launcher.dart';
import '../../library/controllers/library_controller.dart';
import '../../library/controllers/place_controller.dart';
import '../../library/models/frames.dart';

export '../../library/models/frames.dart' show stopFrames;
import '../../library/models/library_entry.dart' show labelKinds;
import '../../library/models/place_diff.dart';
import '../../library/providers/place_comparison_providers.dart';
import '../../library/providers/place_providers.dart';
import '../../library/services/place_compare_kept.dart';
import '../../library/screens/place_screen.dart' show openDirections, sourceLine;
import '../../library/widgets/label_widgets.dart';
import '../../library/widgets/place_compare.dart';
import '../../library/widgets/place_page_parts.dart';
import '../../planner/controllers/day_planner_controller.dart';
import '../../planner/models/planner_view.dart';
import '../../planner/providers/planner_providers.dart';
import '../../planner/widgets/day_card.dart' show dayName, dayWithDate;
import '../../planner/widgets/planner_sheets.dart' show pickStartTime;
import '../../sharing/providers/group_sharing_providers.dart';
import '../controllers/trip_stops_controller.dart';
import '../models/stop_group.dart';
import '../providers/trip_providers.dart';
import '../widgets/trip_frames_pack_flow.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../shared/widgets/up_button.dart';

/// Where a stop sits in the plan: its day and its item there.
typedef StopSlot = ({PlannerDay day, PlannerItem item});

StopSlot? findStopSlot(PlannerView view, String stopId) {
  for (final d in view.days) {
    for (final it in d.items) {
      if (it.stop.id == stopId) return (day: d, item: it);
    }
  }
  return null;
}

/// Whether [stop] is shown inside its group's block, on its day or in the
/// backlog, and so moves only with the group (as in the planner's sheet).
bool movesWithGroup(PlannerView view, Stop stop, StopSlot? slot) {
  if (stopGroup(stop) == null) return false;
  return slot != null
      ? slot.day.blocks.any((b) => b.isGroup && b.items.any((it) => it.stop.id == stop.id))
      : view.backlogEntries.any((e) => e.isGroup && e.stops.any((s) => s.id == stop.id));
}

/// A stop's facts in the order its page shows them.
List<(String, String?)> stopFacts(AppLocalizations l10n, Stop stop) => [
      (l10n.stopFactGettingThere, stop.accessTips),
      (l10n.stopFactAbout, stop.description),
      (l10n.stopFactHours, stop.businessHours),
      (l10n.stopFactContact, stop.contactInfo),
      (l10n.stopFactLinks, stop.links),
    ];

/// A stop in a trip, on the same page as a library place. The trip's plan
/// for it, its trip note and its copy of the facts are shared with everyone
/// in the trip. The user's note, visits and photos come from their library
/// place, so they follow the place to every trip. The pencil turns the page
/// itself into a form.
class StopScreen extends ConsumerStatefulWidget {
  final String tripId;
  final String stopId;

  const StopScreen({super.key, required this.tripId, required this.stopId});

  @override
  ConsumerState<StopScreen> createState() => _StopScreenState();
}

class _StopScreenState extends ConsumerState<StopScreen> {
  /// While Save to my library / Save all runs, so a second tap does nothing.
  bool _savingToLibrary = false;
  int _frame = 0;

  /// What edit mode is changing, or null outside it.
  EditDraft? _draft;
  String? _nameError;

  String get _tripId => widget.tripId;
  TripStopsController get _stops => ref.read(tripStopsControllerProvider.notifier);
  DayPlannerController get _planner => ref.read(dayPlannerControllerProvider.notifier);
  PlaceController get _place => ref.read(placeControllerProvider.notifier);

  @override
  void dispose() {
    _draft?.dispose();
    super.dispose();
  }

  void _report(AppResult<dynamic> result, [String? ok, SnackBarAction? action]) {
    if (!mounted) return;
    // The newest outcome replaces the one on screen instead of queueing.
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    switch (result) {
      case Failure(:final error):
        messenger.showSnackBar(SnackBar(content: Text(error)));
      case Success():
        if (ok != null) messenger.showSnackBar(SnackBar(content: Text(ok), action: action, persist: false));
    }
  }

  void _edit(Stop stop, Place? place) {
    final currentUid = ref.read(currentUserIdProvider);
    final trip = ref.read(tripDetailProvider(_tripId)).valueOrNull;
    if (trip != null && trip.sharing == 'group' && currentUid == 'guest_local_user') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.stopSignInToEdit)),
      );
      return;
    }
    setState(() {
        _nameError = null;
        _draft = EditDraft(
          PlaceFacts(
            name: stop.name,
            address: stop.address,
            accessTips: stop.accessTips,
            description: stop.description,
            businessHours: stop.businessHours,
            contactInfo: stop.contactInfo,
            links: stop.links,
          ),
          notes: {'trip': stop.note, if (place != null) 'mine': place.privateNote},
        );
      });
  }

  /// The side-by-side of this stop and the user's library place. Use this
  /// writes the library's value into the stop, for everyone in the trip, so
  /// only people who can edit the trip get it; Keep mine hides the
  /// difference until the library changes it again.
  Future<void> _compareWithLibrary(Stop stop, PlaceDiff diff, bool canEdit) => showCompareSheet(
        context,
        diff: diff,
        sides: CompareSides.library,
        onKeep: (d) async {
          await ref.read(placeCompareKeptProvider.notifier).keep(PlaceCompareKept.library, stop.id, d.field, d.localValue);
          return null;
        },
        onUse: !canEdit
            ? null
            : (d) async {
                final l10n = context.l10n;
                final place = await ref.read(placeDetailProvider(stop.placeKey).future);
                if (place == null) return l10n.stopPlaceNotInLibrary;
                try {
                  await ref.read(placeComparisonServiceProvider).applyPlaceToStop(_tripId, stop.id, place, fieldsToUpdate: [d.field]);
                  return null;
                } catch (e) {
                  return l10n.stopChangeFailed('$e');
                }
              },
      );

  /// Puts this stop's place in the library, with the stop's facts, frames
  /// and labels, so it gets a My note, visits and photos.
  Future<void> _saveToLibrary(Stop stop) async {
    if (_savingToLibrary) return;
    setState(() => _savingToLibrary = true);
    try {
      await ref.read(placeComparisonServiceProvider).saveStopToLibrary(stop);
      if (!mounted) return;
      ref.invalidate(tripLibraryDiffProvider(_tripId));
      _report(const Success(null), context.l10n.stopSavedToLibrary);
    } catch (e) {
      if (mounted) _report(Failure(context.l10n.stopSaveToLibraryFailed('$e')));
    } finally {
      if (mounted) setState(() => _savingToLibrary = false);
    }
  }

  /// [_saveToLibrary] for every stop of the trip not in the library yet.
  Future<void> _saveAllToLibrary(Trip trip) async {
    if (_savingToLibrary) return;
    setState(() => _savingToLibrary = true);
    try {
      final result = await ref.read(placeComparisonServiceProvider).saveAllTripStopsToLibrary(trip.id);
      if (!mounted) return;
      ref.invalidate(tripLibraryDiffProvider(_tripId));
      final n = result.savedPlaceKeys.length;
      _report(const Success(null), context.l10n.stopSavedAllToLibrary(n));
    } catch (e) {
      if (mounted) _report(Failure(context.l10n.stopSaveAllToLibraryFailed('$e')));
    } finally {
      if (mounted) setState(() => _savingToLibrary = false);
    }
  }

  void _leaveEdit() => setState(() {
        _draft?.dispose();
        _draft = null;
      });

  /// Saves what edit mode changed: the stop's facts and trip note for the
  /// trip, and the user's own note on their place.
  Future<void> _done(Stop stop) async {
    final draft = _draft!;
    if (!draft.changed) return _leaveEdit();
    if (draft.name.text.trim().isEmpty) {
      setState(() => _nameError = context.l10n.stopNameRequired);
      return;
    }
    if (draft.factsChanged) {
      final result = await _stops.updateFacts(stop.id, draft.facts);
      if (result is Failure) return _report(result);
    }
    if (draft.noteChanged('trip')) {
      final result = await _stops.setNote(stop.id, draft.notes['trip']!.text);
      if (result is Failure) return _report(result);
    }
    if (draft.notes.containsKey('mine') && draft.noteChanged('mine')) {
      final result = await _place.setNote(stop.placeKey, draft.notes['mine']!.text);
      if (result is Failure) return _report(result);
    }
    if (!mounted) return;
    _leaveEdit();
    _report(const Success(null), context.l10n.stopSaved);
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
    final stopAsync = ref.watch(stopDetailProvider(widget.stopId));
    final stop = stopAsync.valueOrNull;
    if (stop == null || stop.deletedAt != null) {
      return Scaffold(
        appBar: AppBar(leading: UpButton.ifAlone(context, fallback: '/trips/$_tripId')),
        body: Center(
          child: stopAsync.isLoading ? const CircularProgressIndicator() : Text(l10n.stopGone),
        ),
      );
    }
    final theme = Theme.of(context);
    final tripAsync = ref.watch(tripDetailProvider(_tripId));
    final trip = tripAsync.valueOrNull;
    if (trip == null) {
      return Scaffold(
        appBar: AppBar(leading: UpButton.ifAlone(context, fallback: '/trips/$_tripId')),
        body: Center(
          child: tripAsync.isLoading
              ? const CircularProgressIndicator()
              : Text(l10n.stopTripUnavailable),
        ),
      );
    }
    final view = ref.watch(plannerViewProvider(_tripId)).valueOrNull;
    final slot = view == null ? null : findStopSlot(view, stop.id);
    // Stops someone else added may be of a place that isn't in this library.
    final place = ref.watch(placeDetailProvider(stop.placeKey)).valueOrNull;
    final placeRefImages =
        place == null ? const <NewReferenceImage>[] : ref.watch(placeReferenceImagesProvider(stop.placeKey)).valueOrNull ?? const [];
    final stopRefImages = ref.watch(stopReferenceImagesProvider(stop.id)).valueOrNull ?? const <NewReferenceImage>[];
    final frames = stopFrames(place: placeRefImages, stop: stopRefImages);
    if (_frame >= frames.length) _frame = 0;
    final current = frames.isEmpty ? null : frames[_frame];
    final group = stopGroup(stop);
    final where = [slot == null ? l10n.stopNotOnDay : dayName(slot.day, l10n), ?group].join(' · ');
    final draft = _draft;
    // A viewer's edit mode only reaches their own note.
    final canEdit = ref.watch(canEditTripProvider(_tripId));
    final isShared = trip.sharing == 'group';
    final tripDraft = canEdit ? draft : null;
    final facts = stopFacts(l10n, stop);
    // The user's library place of this spot says something else.
    final libraryDiff = draft == null ? ref.watch(stopLibraryDiffProvider(stop.id)).valueOrNull : null;
    final tripNote = stop.note?.trim() ?? '';
    final myNote = place?.privateNote?.trim() ?? '';
    final syncedStopPaths = {
      for (final f in stopRefImages)
        if ((f.localPath?.isNotEmpty ?? false) && (f.remoteUrl?.isNotEmpty ?? false)) f.localPath!,
    };
    final localOnlyCount = isShared
        ? frames.where((f) => isLocalOnlyFrame(f) && !syncedStopPaths.contains(f.localPath)).length
        : 0;

    return PopScope(
      // Back leaves edit mode first, asking before it drops changes.
      canPop: draft == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _cancel();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: UpButton.ifAlone(context, fallback: '/trips/$_tripId'),
          centerTitle: false,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(draft == null ? stop.name : l10n.stopEditing, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(
                '${trip.title} · $where',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
          actions: [
            if (canEdit || place != null || draft != null)
              EditModeButton(editing: draft != null, onEdit: () => _edit(stop, place), onDone: () => _done(stop)),
            if (draft == null && canEdit)
              PopupMenuButton<String>(
                tooltip: l10n.commonMore,
                onSelected: (action) => _onMenu(action, stop, trip, view, slot),
                itemBuilder: (_) => [
                  if (isShared) PopupMenuItem(value: 'frame_drive', child: Text(l10n.stopMenuUploadViaDrive)),
                  if (isShared) PopupMenuItem(value: 'frame_url', child: Text(l10n.stopMenuAddFrameLink)),
                  PopupMenuItem(value: 'frame_local', child: Text(l10n.stopMenuAddLocalFrame)),
                  PopupMenuItem(value: 'rename', child: Text(l10n.commonRename)),
                  // A stop in its group's block moves with the group, from
                  // the plan; taken out of the group, it moves on its own.
                  if (view != null && !movesWithGroup(view, stop, slot))
                    PopupMenuItem(value: 'day', child: Text(slot == null ? l10n.stopAddToDay : l10n.stopMoveToAnotherDay)),
                  if (slot != null && view != null && !movesWithGroup(view, stop, slot))
                    PopupMenuItem(value: 'backlog', child: Text(l10n.stopBackToBacklog)),
                  if (stopGroup(stop) != null) PopupMenuItem(value: 'ungroup', child: Text(l10n.stopTakeOutOfGroup)),
                  PopupMenuItem(value: 'remove', child: Text(l10n.stopRemoveFromTrip)),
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
                  frames: frames,
                  index: _frame,
                  onPage: (i) => setState(() => _frame = i),
                  onAdd: !canEdit
                      ? null
                      : isShared
                          ? () => _addFrameToStop(stop, trip)
                          : () => _addLocalFrameToStop(stop),
                  onOpen: (i) => _openFrame(stop, trip, canEdit, frames, i),
                ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PageActions(
                    frame: current,
                    onShoot: () => _shoot(stop, frames, _frame),
                    onFloat: current == null ? null : () => _float(current),
                    onDirections: () async {
                      if (!await openDirections(stop.lat, stop.lng)) _report(Failure(l10n.stopNoMapsApp));
                    },
                    last: (icon: Icons.view_timeline_outlined, label: l10n.stopInThePlan, onTap: () => context.push('/trips/$_tripId/schedule')),
                  ),
                  const SizedBox(height: 16),
                  _StopTitle(stop: stop, draft: tripDraft, nameError: _nameError),
                  const SizedBox(height: 14),
                  ...spaced([
                    if (libraryDiff != null)
                      PlaceCompareHint(
                        diff: libraryDiff,
                        sides: CompareSides.library,
                        onTap: () => _compareWithLibrary(stop, libraryDiff, canEdit),
                      ),
                    if (localOnlyCount > 0)
                      LocalFramesSyncNote(
                        count: localOnlyCount,
                        onSyncViaDrive: canEdit ? () => syncTripLocalFramesViaDrive(context, ref, trip) : null,
                      ),
                    _PlanCard(
                      slot: slot,
                      loading: view == null,
                      editing: tripDraft != null,
                      onVisited: canEdit ? (visited) => _setVisited(stop, slot!, visited) : null,
                      onStartTime: () => _pickStart(slot!),
                      onClearStart: () => _planner.setFixedTime(slot!.item.item.id, null),
                      onStay: (m) => _planner.setStay(slot!.item.item.id, m),
                      onTransit: (m) => _planner.setTransit(slot!.item.item.id, m),
                      onAddToDay: canEdit && !movesWithGroup(view!, stop, slot) ? () => _pickDay(stop, view, null) : null,
                    ),
                    if (tripDraft != null)
                      NoteField(
                        title: l10n.stopTripNote,
                        controller: tripDraft.notes['trip']!,
                        hint: l10n.stopTripNoteHint,
                        scope: SectionScope.trip,
                        fieldKey: const Key('tripNoteField'),
                        maxLength: maxTripNoteLength,
                      )
                    else if (tripNote.isNotEmpty)
                      NoteView(title: l10n.stopTripNote, note: tripNote, scope: SectionScope.trip),
                    if (tripDraft != null)
                      FactsFields(
                        title: l10n.stopAboutThisSpot,
                        draft: tripDraft,
                        scope: SectionScope.trip,
                        footer: l10n.stopFactsFooter,
                      )
                    else if (anyFacts(facts))
                      FactsCard(title: l10n.stopAboutThisSpot, facts: facts, scope: SectionScope.trip),
                    if (place == null)
                      _SaveToLibraryCard(
                          stop: stop,
                          busy: _savingToLibrary,
                          onSave: () => _saveToLibrary(stop),
                          onSaveAll: () => _saveAllToLibrary(trip))
                    else ...[
                      // With a plan, Mark visited records the visit; without one, the user says so here.
                      VisitsRow(
                        placeKey: stop.placeKey,
                        onHere: slot != null
                            ? null
                            : () async {
                                final result = await _place.addVisitToday(stop.placeKey, tripId: _tripId);
                                _report(result, switch (result) {
                                  Success(value: false) => l10n.stopVisitAlreadyToday,
                                  _ => l10n.stopVisitAddedToday,
                                });
                              },
                      ),
                      if (draft != null)
                        NoteField(
                          title: l10n.stopMyNote,
                          controller: draft.notes['mine']!,
                          hint: l10n.stopMyNoteHint,
                          scope: SectionScope.onlyYou,
                          fieldKey: const Key('placeNoteField'),
                        )
                      else if (myNote.isNotEmpty)
                        NoteView(title: l10n.stopMyNote, note: myNote, scope: SectionScope.onlyYou),
                      PhotosCard(
                        placeKey: stop.placeKey,
                        frames: frames,
                        onAdd: () async => _report(await _place.addPhotosFromGallery(stop.placeKey)),
                      ),
                      if (place.visibility == 'saved')
                        _LibraryCard(placeKey: stop.placeKey)
                      else
                        _SaveToLibraryCard(
                          stop: stop,
                          busy: _savingToLibrary,
                          onSave: () => _saveToLibrary(stop),
                          onSaveAll: () => _saveAllToLibrary(trip)),
                    ],
                    LocationCard(lat: stop.lat, lng: stop.lng),
                    if (stop.source != null) SourceNote(l10n.stopSourceCopied(sourceLine(stop.source!))),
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

  Future<String?> _framePath(NewReferenceImage frame) async {
    final path = await framePath(ref, frame);
    if (path == null && mounted) _report(Failure(context.l10n.stopFrameNotOnPhone));
    return path;
  }

  /// The camera on [frames]' [index], with the stop's other frames to switch to.
  Future<void> _shoot(Stop stop, List<NewReferenceImage> frames, int index) =>
      shootWithFrames(
        context,
        ref,
        placeKey: stop.placeKey,
        tripId: _tripId,
        stopId: stop.id,
        frames: frames,
        index: index,
      );

  Future<void> _float(NewReferenceImage frame) async {
    final path = await _framePath(frame);
    if (path == null || !mounted) return;
    await floatReferenceImage(context, path);
  }

  bool _ensureSignedInForShared(Trip? trip) {
    final currentUid = ref.read(currentUserIdProvider);
    if (trip != null && trip.sharing == 'group' && currentUid == guestUserId) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.stopSignInToChange)),
      );
      return false;
    }
    return true;
  }

  Future<void> _addFrameToStop(Stop stop, Trip trip) async {
    if (trip.sharing != 'group') {
      await _addLocalFrameToStop(stop);
      return;
    }
    if (!_ensureSignedInForShared(trip)) return;
    final method = await showAddStopFrameSheet(context);
    if (method == null || !mounted) return;
    switch (method) {
      case AddStopFrameMethod.driveUpload:
        await _addFrameViaDrive(stop, trip);
      case AddStopFrameMethod.link:
        await _addFrameLink(stop, trip);
      case AddStopFrameMethod.localGallery:
        await _addLocalFrameToStop(stop);
    }
  }

  Future<void> _addLocalFrameToStop(Stop stop) async {
    final count = await addLocalStopFrames(context, ref, stopId: stop.id);
    if (count > 0 && mounted) {
      _report(
        const Success(null),
        context.l10n.stopAddedLocalFrames(count),
      );
    }
  }

  Future<void> _addFrameViaDrive(Stop stop, Trip trip) async {
    if (trip.sharing != 'group' || !_ensureSignedInForShared(trip)) return;
    final count = await uploadStopGalleryFramesViaDrive(context, ref, trip: trip, stopId: stop.id);
    if (count > 0 && mounted) {
      _report(
        const Success(null),
        context.l10n.stopUploadingFrames(count),
      );
    }
  }

  Future<void> _addFrameLink(Stop stop, Trip trip) async {
    if (trip.sharing != 'group' || !_ensureSignedInForShared(trip)) return;
    final input = await askFrameImageUrl(context);
    if (input == null || !mounted) return;
    final result = await _stops.addFrameFromUrl(stop.id, url: input.url, episode: input.episode);
    if (!mounted) return;
    _report(result, context.l10n.stopAddedFrameLink);
  }

  Future<void> _openFrame(Stop stop, Trip trip, bool canEdit, List<NewReferenceImage> frames, int index) async {
    final frame = frames[index];
    final path = await _framePath(frame);
    if (path == null || !mounted) return;
    final l10n = context.l10n;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ImageViewer(
        path: path,
        title: frameCaption(frame) ?? l10n.stopAnimeFrame,
        actions: [
          if (animeCameraSupported) ViewerAction(l10n.placeTakePhoto, () => _shoot(stop, frames, index), primary: true),
          if (floatingReferenceSupported) ViewerAction(l10n.stopFloatFrame, () => floatReferenceImage(context, path)),
          if (canEdit && frame.stopId == stop.id)
            ViewerAction(l10n.stopRemoveFromStop, () async {
              if (!_ensureSignedInForShared(trip)) return;
              Navigator.of(context).pop();
              _report(await _stops.removeFrame(stop.id, frame), l10n.stopRemovedFrame);
            }),
        ],
      ),
    ));
  }

  /// Marks the stop visited for everyone in the trip, and adds a visit to the
  /// user's own history. Taking it back also takes back today's visit.
  Future<void> _setVisited(Stop stop, StopSlot slot, bool visited) async {
    final currentUid = ref.read(currentUserIdProvider);
    final trip = ref.read(tripDetailProvider(_tripId)).valueOrNull;
    if (trip != null && trip.sharing == 'group' && currentUid == 'guest_local_user') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.stopSignInToChange)),
      );
      return;
    }
    final result = await _planner.setVisited(slot.item.item.id, visited);
    if (result is Failure || ref.read(placeDetailProvider(stop.placeKey)).valueOrNull == null) {
      if (mounted) _report(result, visited ? context.l10n.stopMarkedVisited : context.l10n.stopUnmarkedVisited);
      return;
    }
    if (visited) {
      await _place.addVisitToday(stop.placeKey, tripId: _tripId);
    } else {
      await _place.removeVisitToday(stop.placeKey, tripId: _tripId);
    }
    if (!mounted) return;
    _report(result, visited ? context.l10n.stopMarkedVisitedAndAdded : context.l10n.stopUnmarkedVisited);
  }

  Future<void> _pickStart(StopSlot slot) async {
    final items = slot.day.items;
    final index = items.indexOf(slot.item);
    final previous = index > 0 ? items[index - 1] : null;
    final minutes = await pickStartTime(
      context,
      initial: slot.item.startMinutes,
      followsAt: previous == null ? null : previous.endMinutes + previous.item.transitMinutes,
    );
    if (minutes != null) _report(await _planner.setFixedTime(slot.item.item.id, minutes));
  }

  Future<void> _onMenu(String action, Stop stop, Trip trip, PlannerView? view, StopSlot? slot) async {
    final l10n = context.l10n;
    switch (action) {
      case 'frame_drive':
        await _addFrameViaDrive(stop, trip);
      case 'frame_url':
        await _addFrameLink(stop, trip);
      case 'frame_local':
        await _addLocalFrameToStop(stop);
      case 'rename':
        final name = await askName(context, title: l10n.stopRenameTitle, action: l10n.commonRename, initial: stop.name);
        if (name == null || name == stop.name) return;
        _report(await _stops.renameStop(stop.id, name), l10n.stopRenamed(name));
      case 'day':
        await _pickDay(stop, view!, slot);
      case 'ungroup':
        final group = stopGroup(stop);
        _report(await _stops.ungroupStops(tripId: _tripId, stopIds: [stop.id]), l10n.stopTookOutOfGroup(stop.name, group ?? ''));
      case 'backlog':
        final itemId = slot!.item.item.id;
        _report(
          await _planner.unschedule(itemId),
          l10n.stopMovedToBacklog(stop.name),
          SnackBarAction(label: l10n.commonUndo, onPressed: () => _planner.restoreItem(itemId)),
        );
      case 'remove':
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.stopRemoveTitle(stop.name)),
            content: Text(slot == null
                ? l10n.stopRemoveBody
                : l10n.stopRemoveBodyOnDay(dayName(slot.day, l10n))),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l10n.commonCancel)),
              FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l10n.commonRemove)),
            ],
          ),
        );
        if (confirmed != true || !mounted) return;
        final result = await _stops.removeStop(stop.id);
        if (!mounted) return;
        if (result is Success) {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/trips/$_tripId?tab=stops');
          }
        }
        _report(result, l10n.stopRemoved(stop.name));
    }
  }

  /// Puts the stop on a day the user picks, or moves it there.
  Future<void> _pickDay(Stop stop, PlannerView view, StopSlot? slot) async {
    final day = await showModalBottomSheet<PlannerDay>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(slot == null ? sheetContext.l10n.stopAddToDay : sheetContext.l10n.stopMoveToAnotherDay, style: Theme.of(sheetContext).textTheme.titleLarge),
            ),
            for (final d in view.days)
              if (d != slot?.day)
                ListTile(
                  leading: Icon(d.isBackup ? Icons.beach_access_outlined : Icons.today_outlined),
                  title: Text(dayWithDate(d, context.l10n, context.dateLocale)),
                  onTap: () => Navigator.pop(sheetContext, d),
                ),
          ],
        ),
      ),
    );
    if (day == null || !mounted) return;
    final l10n = context.l10n;
    final result = slot == null
        ? await _planner.scheduleStop(tripId: _tripId, stopId: stop.id, dayId: day.day.id)
        : await _planner.moveItem(itemId: slot.item.item.id, toDayId: day.day.id);
    _report(result, slot == null ? l10n.stopAddedToDay(stop.name, dayName(day, l10n)) : l10n.stopMovedToDay(stop.name, dayName(day, l10n)));
  }
}

/// The stop's name, address and labels. In edit mode the name and address
/// are fields, and labels can be added and taken off, for everyone in the trip.
class _StopTitle extends ConsumerWidget {
  final Stop stop;
  final EditDraft? draft;
  final String? nameError;

  const _StopTitle({required this.stop, required this.draft, required this.nameError});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final labels = ref.watch(stopLabelsProvider(stop.id)).valueOrNull ?? const <Label>[];
    final allLabels = ref.watch(labelsListProvider(null)).valueOrNull ?? const <Label>[];
    final controller = ref.read(libraryControllerProvider.notifier);
    final sorted = [...labels]..sort((a, b) => '${labelKinds.indexOf(a.kind)}${a.name}'.compareTo('${labelKinds.indexOf(b.kind)}${b.name}'));
    final editing = draft != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (editing)
          NameFields(draft: draft!, nameError: nameError)
        else ...[
          Text(stop.name, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          if (stop.address?.trim().isNotEmpty ?? false)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Icon(Icons.place_outlined, size: 16, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Expanded(child: Text(stop.address!, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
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
              for (final l in sorted) LabelPill(label: l, onRemove: editing ? () => controller.removeStopLabel(stop.id, l.id) : null),
              if (editing)
                ActionChip(
                  avatar: const Icon(Icons.add, size: 18),
                  label: Text(context.l10n.stopLabel),
                  onPressed: () async {
                    final picked = await showAddLabelSheet(context, labels: allLabels, exclude: labels.map((l) => l.id).toSet());
                    if (picked != null) await controller.addStopLabel(stop.id, kind: picked.$1, name: picked.$2);
                  },
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// The stop's plan, shared with the trip: its day, when it starts, how long
/// it lasts and the travel on, and whether it was visited. Times are changed
/// in edit mode; marking it visited works any time, except for a viewer,
/// who gets null [onVisited] and [onAddToDay].
class _PlanCard extends StatefulWidget {
  final StopSlot? slot;
  final bool loading;
  final bool editing;
  final ValueChanged<bool>? onVisited;
  final VoidCallback onStartTime;
  final VoidCallback onClearStart;
  final ValueChanged<int> onStay;
  final ValueChanged<int> onTransit;
  final VoidCallback? onAddToDay;

  const _PlanCard({
    required this.slot,
    required this.loading,
    required this.editing,
    required this.onVisited,
    required this.onStartTime,
    required this.onClearStart,
    required this.onStay,
    required this.onTransit,
    required this.onAddToDay,
  });

  @override
  State<_PlanCard> createState() => _PlanCardState();
}

class _PlanCardState extends State<_PlanCard> {
  bool _showTiming = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = theme.trip;
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final l10n = context.l10n;
    final slot = widget.slot;
    final editing = widget.editing;
    final onVisited = widget.onVisited;
    if (slot == null) {
      return PageSection(
        title: l10n.stopPlan,
        scope: SectionScope.trip,
        child: widget.loading
            ? const SizedBox(height: 48, child: Center(child: CircularProgressIndicator()))
            : Row(
                children: [
                  Expanded(child: Text(l10n.stopBacklogHint, style: theme.textTheme.bodyMedium)),
                  if (widget.onAddToDay != null)
                    FilledButton.tonal(onPressed: widget.onAddToDay, child: Text(l10n.stopAddToDay)),
                ],
              ),
      );
    }

    final item = slot.item;
    final items = slot.day.items;
    final index = items.indexOf(item);
    final previous = index > 0 ? items[index - 1] : null;
    final isLast = index == items.length - 1;
    final followsAt = previous == null ? null : previous.endMinutes + previous.item.transitMinutes;
    final transit = item.item.transitMinutes;
    final hasTimes = slot.day.hasTimes;
    final showTiming = _showTiming || hasTimes;

    Widget row(String label, Widget value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              SizedBox(width: 84, child: Text(label, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
              Expanded(child: value),
            ],
          ),
        );
    Widget stepper({required int value, required int min, required String less, required String more, required ValueChanged<int> onChanged}) => Row(
          children: [
            IconButton.outlined(tooltip: less, onPressed: value - 5 < min ? null : () => onChanged(value - 5), icon: const Icon(Icons.remove)),
            SizedBox(width: 72, child: Text(l10n.stopMinutes(value), textAlign: TextAlign.center, style: theme.textTheme.titleSmall)),
            IconButton.outlined(tooltip: more, onPressed: () => onChanged(value + 5), icon: const Icon(Icons.add)),
          ],
        );
    final start = Text(
      [formatTimelineMinutes(item.startMinutes), if (item.fixed) l10n.stopFixed].join(' · '),
      style: theme.textTheme.titleSmall?.copyWith(color: item.conflict ? p.vermilion : item.fixed ? p.tea : null),
    );
    final footerParts = [
      if (showTiming) '${formatTimelineMinutes(item.startMinutes)}–${formatTimelineMinutes(item.endMinutes)}.',
      if (onVisited != null) l10n.stopVisitedFooter,
    ];

    return PageSection(
      title: l10n.stopPlan,
      scope: SectionScope.trip,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dayWithDate(slot.day, context.l10n, context.dateLocale), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    Text(
                      previous == null
                          ? l10n.stopFirstOfDay
                          : previous.item.transitMinutes > 0
                              ? l10n.stopAfterWithTravel(previous.stop.name, previous.item.transitMinutes)
                              : l10n.stopAfter(previous.stop.name),
                      style: muted,
                    ),
                  ],
                ),
              ),
              FilterChip(
                selected: item.done,
                showCheckmark: true,
                label: Text(item.done ? l10n.stopVisited : l10n.stopMarkVisited),
                onSelected: onVisited,
              ),
            ],
          ),
          if (editing || showTiming) const SizedBox(height: 8),
          if (editing && !showTiming)
            row(
              l10n.stopTime,
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _showTiming = true),
                  icon: const Icon(Icons.schedule, size: 18),
                  label: Text(l10n.stopAddTime),
                ),
              ),
            )
          else if (editing && showTiming) ...[
            row(
              l10n.stopStarts,
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  start,
                  OutlinedButton.icon(
                    onPressed: widget.onStartTime,
                    icon: const Icon(Icons.schedule, size: 18),
                    label: Text(item.fixed ? l10n.stopChangeTime : l10n.stopSetTime),
                  ),
                  if (item.fixed) TextButton(onPressed: widget.onClearStart, child: Text(l10n.commonClear)),
                ],
              ),
            ),
            row(l10n.stopStay, stepper(value: item.item.stayMinutes, min: 5, less: l10n.stopShorter, more: l10n.stopLonger, onChanged: widget.onStay)),
            if (!isLast)
              row(l10n.stopTravelOn, stepper(value: transit, min: 0, less: l10n.stopLessTravel, more: l10n.stopMoreTravel, onChanged: widget.onTransit)),
          ] else if (showTiming) ...[
            row(l10n.stopStarts, start),
            row(l10n.stopStay, Text(l10n.stopMinutes(item.item.stayMinutes), style: theme.textTheme.titleSmall)),
            if (!isLast && transit > 0) row(l10n.stopTravelOn, Text(l10n.stopMinutes(transit), style: theme.textTheme.titleSmall)),
          ],
          if (showTiming && item.conflict && followsAt != null)
            Padding(
              padding: const EdgeInsets.only(left: 84, bottom: 4),
              child: Text(
                l10n.stopConflict(formatTimelineMinutes(followsAt)),
                style: theme.textTheme.bodySmall?.copyWith(color: p.vermilion),
              ),
            ),
          if (footerParts.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(footerParts.join(' '), style: muted),
          ],
        ],
      ),
    );
  }
}

/// Points to the library place that the user's own parts of the page come from.
/// For a stop whose place isn't in the user's library, as in a trip they
/// joined: saving it gives them a My note, visits and photos of it. With
/// more of the trip's stops missing, they can save them all at once.
class _SaveToLibraryCard extends ConsumerWidget {
  final Stop stop;
  final VoidCallback onSave;
  final VoidCallback onSaveAll;
  final bool busy;

  const _SaveToLibraryCard({required this.stop, required this.onSave, required this.onSaveAll, this.busy = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final missing = ref.watch(tripLibraryDiffProvider(stop.tripId)).valueOrNull?.missingFromLibrary ?? const <Stop>[];
    final missingPlaces = {for (final s in missing) s.placeKey}.length;
    return PageSection(
      title: context.l10n.stopNotInLibrary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.stopNotInLibraryBody,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 4,
            children: [
              if (missingPlaces > 1)
                TextButton(
                  key: const Key('saveAllToLibrary'),
                  onPressed: busy ? null : onSaveAll,
                  child: Text(context.l10n.stopSaveAll(missingPlaces)),
                ),
              FilledButton.tonalIcon(
                key: const Key('saveToLibrary'),
                onPressed: busy ? null : onSave,
                icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                label: Text(context.l10n.stopSaveToMyLibrary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LibraryCard extends StatelessWidget {
  final String placeKey;

  const _LibraryCard({required this.placeKey});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PageSection(
      title: context.l10n.stopInLibrary,
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.stopInLibraryBody,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: () => context.push('/library/places/${Uri.encodeComponent(placeKey)}'),
            child: Text(context.l10n.stopOpenMyPlace),
          ),
        ],
      ),
    );
  }
}
