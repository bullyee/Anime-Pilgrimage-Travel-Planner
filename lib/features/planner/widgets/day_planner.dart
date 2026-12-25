import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/database/database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/app_result.dart';
import '../../../core/utils/schedule_logic.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/name_dialog.dart';
import '../../sharing/providers/group_sharing_providers.dart';
import '../../trip/models/stop_group.dart';
import '../../trip/providers/trip_providers.dart';
import '../controllers/day_planner_controller.dart';
import '../models/planner_view.dart';
import '../providers/planner_providers.dart';
import 'day_card.dart';
import 'planner_drag.dart';
import 'planner_grid.dart';
import 'planner_sheets.dart';

/// The Plan tab: one day at a time in a carousel, or all days in a grid.
/// Nothing changes unless [editing] is on, except marking stops visited,
/// which a viewer can't do either.
class DayPlanner extends ConsumerStatefulWidget {
  final String tripId;
  final bool grid;
  final bool editing;
  final ValueChanged<bool> onGridChanged;

  const DayPlanner({
    super.key,
    required this.tripId,
    required this.grid,
    required this.editing,
    required this.onGridChanged,
  });

  @override
  ConsumerState<DayPlanner> createState() => _DayPlannerState();
}

class _DayPlannerState extends ConsumerState<DayPlanner> {
  static const _tickEvery = Duration(milliseconds: 16);
  static const _edgeWidth = 32.0;
  static const _edgeDelay = Duration(milliseconds: 550);

  final _drag = PlannerDragState();
  final _lists = <String, ListHandle>{};
  PageController _pages = PageController(viewportFraction: 0.88);
  Timer? _ticker;
  int _edgeDir = 0;
  Duration _edgeHeld = Duration.zero;

  /// The page shown in the carousel, kept across grid round trips.
  int _page = 0;
  bool _startPicked = false;

  /// A day to show once it appears, after it was just added or opened from the grid.
  String? _focusDayId;
  bool _focusBacklog = false;

  /// The groups opened in the days and the backlog, by [groupKey].
  final _openGroups = <String>{};

  final _pointers = <int, Offset>{};
  double? _pinchStart;
  bool _pinchDone = false;

  DayPlannerController get _controller => ref.read(dayPlannerControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    _drag.addListener(_onDragChanged);
  }

  @override
  void didUpdateWidget(DayPlanner old) {
    super.didUpdateWidget(old);
    if (old.grid && !widget.grid) {
      // Coming back from the grid: the carousel is rebuilt at the remembered page.
      _pages.dispose();
      _pages = PageController(viewportFraction: 0.88, initialPage: _page);
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _drag.removeListener(_onDragChanged);
    _drag.dispose();
    _pages.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Dragging: edge paging and scrolling the list under the finger.

  void _onDragChanged() {
    if (_drag.active != null) {
      _ticker ??= Timer.periodic(_tickEvery, (_) => _tick());
    } else {
      _ticker?.cancel();
      _ticker = null;
      _edgeDir = 0;
      _edgeHeld = Duration.zero;
    }
  }

  void _tick() {
    final pointer = _drag.pointer;
    final box = context.findRenderObject() as RenderBox?;
    if (pointer == null || box == null || !mounted || widget.grid) return;
    final local = box.globalToLocal(pointer);

    final dir = local.dx < _edgeWidth ? -1 : (local.dx > box.size.width - _edgeWidth ? 1 : 0);
    if (dir != _edgeDir) {
      _edgeDir = dir;
      _edgeHeld = Duration.zero;
    } else if (dir != 0) {
      _edgeHeld += _tickEvery;
      if (_edgeHeld >= _edgeDelay && _pages.hasClients) {
        _edgeHeld = -const Duration(milliseconds: 250);
        final target = (_pages.page?.round() ?? _page) + dir;
        if (target >= 0) _pages.animateToPage(target, duration: const Duration(milliseconds: 260), curve: Curves.easeOut);
      }
    }

    for (final handle in _lists.values) {
      final rect = handle.globalRect;
      if (rect == null || !rect.contains(pointer) || !handle.controller.hasClients) continue;
      const zone = 56.0;
      double delta = 0;
      if (pointer.dy < rect.top + zone) delta = -(rect.top + zone - pointer.dy) / 4;
      if (pointer.dy > rect.bottom - zone) delta = (pointer.dy - (rect.bottom - zone)) / 4;
      if (delta == 0) continue;
      final position = handle.controller.position;
      handle.controller.jumpTo((position.pixels + delta).clamp(position.minScrollExtent, position.maxScrollExtent));
    }
  }

  // ---------------------------------------------------------------------------
  // Pinch: fingers apart shows one day, together shows all days. Listening to
  // raw pointers keeps the carousel's own swiping working.

  double _spread() {
    final points = _pointers.values.toList();
    return (points[0] - points[1]).distance;
  }

  void _onPointerDown(PointerDownEvent e) {
    _pointers[e.pointer] = e.position;
    if (_pointers.length == 2) {
      _pinchStart = _spread();
      _pinchDone = false;
    }
  }

  void _onPointerMove(PointerMoveEvent e) {
    if (!_pointers.containsKey(e.pointer)) return;
    _pointers[e.pointer] = e.position;
    // The dragged row reports moves only while it exists; once the carousel
    // pages past its day it's disposed, so follow the finger from here too.
    if (_drag.active != null && _pointers.length == 1) _drag.move(e.position);
    final start = _pinchStart;
    if (_pointers.length != 2 || start == null || start == 0 || _pinchDone || _drag.active != null) return;
    final ratio = _spread() / start;
    if (!widget.grid && ratio < 0.72) {
      _pinchDone = true;
      widget.onGridChanged(true);
    } else if (widget.grid && ratio > 1.38) {
      _pinchDone = true;
      widget.onGridChanged(false);
    }
  }

  void _onPointerUp(PointerEvent e) {
    _pointers.remove(e.pointer);
    if (_pointers.length < 2) _pinchStart = null;
  }

  // ---------------------------------------------------------------------------
  // Changes.

  void _report(AppResult<dynamic> result, {String? ok, SnackBarAction? action}) =>
      reportResult(context, result, ok: ok, action: action);

  /// Safe after an await: once unmounted, [_report] shows nothing anyway.
  AppLocalizations get _l10n => mounted ? context.l10n : lookupAppLocalizations(const Locale('en'));

  void _toggleGroup(String key) =>
      setState(() => _openGroups.contains(key) ? _openGroups.remove(key) : _openGroups.add(key));

  Future<void> _dropOnDay(PlannerDrag drag, DropSlot slot) async {
    final result = switch (drag) {
      ItemDrag(:final itemId) =>
        await _controller.moveItem(itemId: itemId, toDayId: slot.dayId, beforeItemId: slot.beforeItemId),
      BacklogDrag(:final stopId) => await _controller.scheduleStop(
          tripId: widget.tripId,
          stopId: stopId,
          dayId: slot.dayId,
          beforeItemId: slot.beforeItemId,
        ),
      GroupDrag(:final itemIds) =>
        await _controller.moveItems(itemIds: itemIds, toDayId: slot.dayId, beforeItemId: slot.beforeItemId),
      BacklogGroupDrag(:final stopIds) => await _controller.scheduleStops(
          tripId: widget.tripId,
          stopIds: stopIds,
          dayId: slot.dayId,
          beforeItemId: slot.beforeItemId,
        ),
    };
    _report(result);
  }

  /// Takes a dragged stop or group off its day, with an Undo.
  Future<void> _toBacklog(PlannerDrag drag, PlannerView view) async {
    switch (drag) {
      case ItemDrag(:final itemId):
        final name = view.days.expand((d) => d.items).where((it) => it.item.id == itemId).firstOrNull?.stop.name;
        final result = await _controller.unschedule(itemId);
        _report(result,
            ok: name == null ? _l10n.plannerMovedStopToBacklogUnnamed : _l10n.plannerMovedToBacklog(name),
            action: SnackBarAction(label: _l10n.commonUndo, onPressed: () => _controller.restoreItem(itemId)));
      case GroupDrag(:final itemIds, :final group):
        final result = await _controller.unscheduleItems(itemIds);
        _report(result,
            ok: _l10n.plannerMovedGroupToBacklog(itemIds.length, group),
            action: SnackBarAction(label: _l10n.commonUndo, onPressed: () => _controller.restoreItems(itemIds)));
      case BacklogDrag() || BacklogGroupDrag():
        break;
    }
  }

  Future<void> _dropOnNewDay(PlannerDrag drag) async {
    final added = await _controller.addDay(widget.tripId, backup: false);
    if (added case Success(:final value)) {
      _focusDayId = value;
      await _dropOnDay(drag, DropSlot(value, null));
    } else {
      _report(added);
    }
  }

  Future<void> _addDay({required bool backup}) async {
    final added = await _controller.addDay(widget.tripId, backup: backup);
    if (added case Success(:final value)) {
      setState(() => _focusDayId = value);
    } else {
      _report(added);
    }
  }

  Future<void> _removeDay(PlannerDay day) async {
    if (day.items.isNotEmpty) {
      _report(Failure(_l10n.plannerRemoveDayNotEmpty));
      return;
    }
    _report(await _controller.removeDay(widget.tripId, day.day.id), ok: _l10n.plannerRemovedDay(dayLabel(day, _l10n)));
  }

  void _showDayFromGrid(PlannerView view, {PlannerDay? day, bool backlog = false}) {
    _focusDayId = day?.day.id;
    _focusBacklog = backlog;
    _page = backlog ? view.days.length + (widget.editing ? 1 : 0) : (day?.index ?? _page);
    widget.onGridChanged(false);
  }

  /// Opens on today's day while the trip is under way. Runs before the
  /// carousel is first built, so its controller can still be swapped.
  void _startAtToday(PlannerView view) {
    final today = normalizeDateOnly(DateTime.now());
    final day = view.datedDays.where((d) => d.date == today).firstOrNull;
    if (day == null || day.index == _page) return;
    _page = day.index;
    _pages.dispose();
    _pages = PageController(viewportFraction: 0.88, initialPage: _page);
  }

  /// Moves the carousel to a day that was just added or opened, once it's there.
  void _applyFocus(PlannerView view) {
    final pageCount = view.days.length + (widget.editing ? 2 : 1);
    int? target;
    if (_focusBacklog) {
      target = pageCount - 1;
    } else if (_focusDayId != null) {
      target = view.dayById(_focusDayId!)?.index;
    }
    if (target == null) return;
    _focusDayId = null;
    _focusBacklog = false;
    final page = target;
    _page = page;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pages.hasClients) _pages.animateToPage(page, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewAsync = ref.watch(plannerViewProvider(widget.tripId));
    return viewAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(context.l10n.plannerLoadFailed('$e'))),
      data: (view) {
        if (view == null) return Center(child: Text(context.l10n.plannerTripDeleted));
        // The view can come before the trip's days do. Wait for them, so the
        // carousel is first built on the right day.
        final days = ref.watch(tripDaysProvider(widget.tripId));
        if (!days.hasValue && !days.hasError) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!_startPicked) {
          _startPicked = true;
          _startAtToday(view);
        }
        if (!widget.grid) _applyFocus(view);
        return Listener(
          onPointerDown: _onPointerDown,
          onPointerMove: _onPointerMove,
          onPointerUp: _onPointerUp,
          onPointerCancel: _onPointerUp,
          child: widget.grid ? _grid(view) : _single(view),
        );
      },
    );
  }

  Widget _grid(PlannerView view) {
    final current = _page < view.days.length ? view.days[_page].day.id : null;
    return PlannerGrid(
      view: view,
      editing: widget.editing,
      currentDayId: current,
      onOpenDay: (day) => _showDayFromGrid(view, day: day),
      onOpenBacklog: () => _showDayFromGrid(view, backlog: true),
      onSwap: (dragged, target) async =>
          _report(await _controller.swapDays(a: dragged.day, b: target.day), ok: _l10n.plannerSwappedDays(dayLabel(dragged, _l10n), dayLabel(target, _l10n))),
      onMoveToTrip: (day) async =>
          _report(await _controller.moveDayToTrip(widget.tripId, day.day), ok: _l10n.plannerBackupDayAdded),
      onMoveToBackup: (day) async =>
          _report(await _controller.moveDayToBackup(widget.tripId, day.day), ok: _l10n.plannerMovedDayToBackup(dayLabel(day, _l10n))),
      onAddDay: () => _addDay(backup: false),
      onAddBackup: () => _addDay(backup: true),
      onNotice: (message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message))),
    );
  }

  Widget _single(PlannerView view) {
    final actions = DayCardActions(
      onDrop: _dropOnDay,
      onOpenStop: (item) => openPlannerStop(context, tripId: widget.tripId, stopId: item.stop.id, editing: widget.editing),
      onToggleVisited: ref.watch(canEditTripProvider(widget.tripId))
          ? (item) async => _report(await _controller.setVisited(item.item.id, !item.done))
          : null,
      onPin: (day) => showPinSheet(context, ref, view, day),
      onAddFromBacklog: (day) => showAddFromBacklogSheet(context, tripId: widget.tripId, day: day),
      onMoveToBackup: (day) async =>
          _report(await _controller.moveDayToBackup(widget.tripId, day.day), ok: _l10n.plannerMovedDayToBackup(dayLabel(day, _l10n))),
      onMoveToTrip: (day) async =>
          _report(await _controller.moveDayToTrip(widget.tripId, day.day), ok: _l10n.plannerBackupDayAdded),
      onRemove: _removeDay,
      onRename: (day) async {
        final title = await askName(
          context,
          title: day.day.title == null ? _l10n.plannerNameDayTitle(dayLabel(day, _l10n)) : _l10n.plannerRenameDayTitle(dayLabel(day, _l10n)),
          action: _l10n.commonSave,
          initial: day.day.title ?? '',
          allowEmpty: true,
          message: _l10n.plannerDayNameHint,
        );
        if (title == null) return;
        _report(await _controller.setDayTitle(day.day.id, title));
      },
      onZoomOut: () => widget.onGridChanged(true),
      isGroupExpanded: _openGroups.contains,
      onToggleGroup: _toggleGroup,
      registerList: (id, handle) => _lists[id] = handle,
      unregisterList: (id, handle) {
        if (_lists[id] == handle) _lists.remove(id);
      },
    );
    final pageCount = view.days.length + (widget.editing ? 2 : 1);
    final currentPage = _page.clamp(0, pageCount - 1);
    final platform = Theme.of(context).platform;
    final isDesktopPlatform = platform == TargetPlatform.macOS ||
        platform == TargetPlatform.windows ||
        platform == TargetPlatform.linux;
    final showSwitcherBar = isDesktopPlatform || MediaQuery.sizeOf(context).width >= 600;
    final baseScroll = ScrollConfiguration.of(context);
    final desktopScroll = baseScroll.copyWith(
      dragDevices: {...baseScroll.dragDevices, PointerDeviceKind.mouse},
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () {
          if (currentPage > 0) _goToPage(currentPage - 1, pageCount);
        },
        const SingleActivator(LogicalKeyboardKey.arrowRight): () {
          if (currentPage < pageCount - 1) _goToPage(currentPage + 1, pageCount);
        },
      },
      child: Focus(
        autofocus: true,
        debugLabel: 'DayPlanner',
        child: ScrollConfiguration(
          behavior: desktopScroll,
          child: Column(
            children: [
              if (showSwitcherBar)
                _DaySwitcherBar(
                  view: view,
                  editing: widget.editing,
                  currentPage: currentPage,
                  pageCount: pageCount,
                  onSelectPage: (i) => _goToPage(i, pageCount),
                ),
              Expanded(
                child: Stack(
                  children: [
                    PageView.builder(
                      controller: _pages,
                      itemCount: pageCount,
                      onPageChanged: (i) => setState(() => _page = i),
                      itemBuilder: (context, i) {
                        final Widget page;
                        if (i < view.days.length) {
                          page = DayCard(day: view.days[i], editing: widget.editing, drag: _drag, actions: actions);
                        } else if (widget.editing && i == view.days.length) {
                          page = _AddDayPage(
                            view: view,
                            onAddDay: () => _addDay(backup: false),
                            onAddBackup: () => _addDay(backup: true),
                            onDrop: _dropOnNewDay,
                          );
                        } else {
                          page = _BacklogPage(
                            view: view,
                            tripId: widget.tripId,
                            editing: widget.editing,
                            drag: _drag,
                            onDrop: (drag) => _toBacklog(drag, view),
                            isGroupExpanded: _openGroups.contains,
                            onToggleGroup: _toggleGroup,
                          );
                        }
                        final padded =
                            Padding(padding: EdgeInsets.fromLTRB(5, showSwitcherBar ? 8 : 12, 5, 16), child: page);
                        if (i == currentPage) return padded;
                        return ListenableBuilder(
                          listenable: _drag,
                          builder: (context, child) {
                            if (_drag.active != null) return child!;
                            return MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => _goToPage(i, pageCount),
                                child: AbsorbPointer(child: child),
                              ),
                            );
                          },
                          child: padded,
                        );
                      },
                    ),
                    ListenableBuilder(
                      listenable: _drag,
                      builder: (context, _) {
                        final drag = _drag.active;
                        if (drag == null || !_fromDay(drag)) return const SizedBox.shrink();
                        return Positioned(
                          left: 16,
                          right: 16,
                          bottom: 16,
                          child: _DropBar(onDrop: (d) => _toBacklog(d, view)),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _goToPage(int target, int pageCount) {
    if (pageCount <= 0) return;
    final clamped = target.clamp(0, pageCount - 1);
    if (clamped == _page) return;
    setState(() => _page = clamped);
    if (_pages.hasClients) {
      _pages.animateToPage(
        clamped,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    }
  }
}

/// Horizontal day strip with previous/next controls for desktop pointers and
/// quick jumping across long trips.
class _DaySwitcherBar extends StatefulWidget {
  final PlannerView view;
  final bool editing;
  final int currentPage;
  final int pageCount;
  final ValueChanged<int> onSelectPage;

  const _DaySwitcherBar({
    required this.view,
    required this.editing,
    required this.currentPage,
    required this.pageCount,
    required this.onSelectPage,
  });

  @override
  State<_DaySwitcherBar> createState() => _DaySwitcherBarState();
}

class _DaySwitcherBarState extends State<_DaySwitcherBar> {
  late List<GlobalKey> _pillKeys = List.generate(widget.pageCount, (_) => GlobalKey());

  @override
  void didUpdateWidget(covariant _DaySwitcherBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pageCount != _pillKeys.length) {
      _pillKeys = List.generate(widget.pageCount, (i) => i < _pillKeys.length ? _pillKeys[i] : GlobalKey());
    }
    if (oldWidget.currentPage != widget.currentPage || oldWidget.pageCount != widget.pageCount) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || widget.currentPage >= _pillKeys.length) return;
        final ctx = _pillKeys[widget.currentPage].currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            alignment: 0.5,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  String _labelFor(int index) {
    if (index < widget.view.days.length) {
      final day = widget.view.days[index];
      return day.isBackup ? context.l10n.plannerBackup : dayLabel(day, context.l10n);
    }
    if (widget.editing && index == widget.view.days.length) {
      return context.l10n.plannerAddDayShort;
    }
    return context.l10n.plannerBacklog;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = theme.trip;
    final canPrev = widget.currentPage > 0;
    final canNext = widget.currentPage < widget.pageCount - 1;

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
            IconButton(
              tooltip: context.l10n.plannerPreviousDay,
              visualDensity: VisualDensity.compact,
              onPressed: canPrev ? () => widget.onSelectPage(widget.currentPage - 1) : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                itemCount: widget.pageCount,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (context, i) {
                  final selected = i == widget.currentPage;
                  return Semantics(
                    key: _pillKeys[i],
                    button: true,
                    selected: selected,
                    child: Material(
                      color: selected ? p.tea : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(999),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => widget.onSelectPage(i),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: Center(
                            child: Text(
                              _labelFor(i),
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                color: selected ? theme.colorScheme.surface : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            IconButton(
              tooltip: context.l10n.plannerNextDay,
              visualDensity: VisualDensity.compact,
              onPressed: canNext ? () => widget.onSelectPage(widget.currentPage + 1) : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ),
    );
  }
}

/// Whether [drag] is of stops on a day, which can go back to the backlog.
bool _fromDay(PlannerDrag drag) => drag is ItemDrag || drag is GroupDrag;

/// Shown at the bottom while a stop or group is dragged: drop it here to take
/// it off its day without paging to the backlog.
class _DropBar extends StatelessWidget {
  final void Function(PlannerDrag drag) onDrop;

  const _DropBar({required this.onDrop});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = theme.trip;
    return DragTarget<PlannerDrag>(
      onWillAcceptWithDetails: (details) => _fromDay(details.data),
      onAcceptWithDetails: (details) => onDrop(details.data),
      builder: (context, candidates, _) {
        final hovering = candidates.isNotEmpty;
        final foreground = hovering ? scheme.surface : p.tea;
        return Material(
          elevation: 6,
          color: hovering ? p.tea : p.teaSoft,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: p.tea, width: 1.5),
          ),
          child: SizedBox(
            height: 64,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, color: foreground),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      context.l10n.plannerDropToBacklog,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: foreground, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The page after the last day while editing: add a day or a backup day, or
/// drop a stop here to start a new day with it.
class _AddDayPage extends StatelessWidget {
  final PlannerView view;
  final VoidCallback onAddDay;
  final VoidCallback onAddBackup;
  final void Function(PlannerDrag drag) onDrop;

  const _AddDayPage({required this.view, required this.onAddDay, required this.onAddBackup, required this.onDrop});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = theme.trip;
    final next = view.nextDayDate;
    return DragTarget<PlannerDrag>(
      onAcceptWithDetails: (details) => onDrop(details.data),
      builder: (context, candidates, _) => Card(
        margin: EdgeInsets.zero,
        color: candidates.isNotEmpty ? p.teaSoft : theme.colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.tea.withValues(alpha: candidates.isNotEmpty ? 1 : 0.45), width: 1.5),
        ),
        // Scrolls when a banner above the planner leaves it short.
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(color: p.teaSoft, shape: BoxShape.circle),
                  child: Icon(Icons.add, size: 40, color: p.tea),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  key: const Key('addDayButton'),
                  onPressed: onAddDay,
                  style: FilledButton.styleFrom(backgroundColor: p.tea, foregroundColor: theme.colorScheme.surface),
                  child: Text(context.l10n.plannerAddDayN(view.datedDays.length + 1)),
                ),
                const SizedBox(height: 6),
                Text(
                  next == null ? context.l10n.plannerNewDayNoDate : context.l10n.plannerNewDayDate(DateFormat.MMMEd(context.dateLocale).format(next)),
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                OutlinedButton(onPressed: onAddBackup, child: Text(context.l10n.plannerAddBackupDay)),
                const SizedBox(height: 20),
                Text(
                  context.l10n.plannerDropForNewDay,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The trip's stops that are on no day. While editing, they are dragged onto
/// days from here, and stops dropped here leave their day.
class _BacklogPage extends StatelessWidget {
  final PlannerView view;
  final String tripId;
  final bool editing;
  final PlannerDragState drag;
  final void Function(PlannerDrag drag) onDrop;
  final bool Function(String key) isGroupExpanded;
  final void Function(String key) onToggleGroup;

  const _BacklogPage({
    required this.view,
    required this.tripId,
    required this.editing,
    required this.drag,
    required this.onDrop,
    required this.isGroupExpanded,
    required this.onToggleGroup,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DragTarget<PlannerDrag>(
      onWillAcceptWithDetails: (details) => editing && _fromDay(details.data),
      onAcceptWithDetails: (details) => onDrop(details.data),
      builder: (context, candidates, _) => Card(
        margin: EdgeInsets.zero,
        color: candidates.isNotEmpty ? theme.trip.teaSoft : theme.colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: candidates.isNotEmpty ? BorderSide(color: theme.trip.tea, width: 2) : BorderSide.none,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 2),
              child: Row(
                children: [
                  Icon(Icons.inbox_outlined, size: 16, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Text(context.l10n.plannerBacklog.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                          letterSpacing: 1.1, fontWeight: FontWeight.w700, color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                view.backlog.isEmpty ? context.l10n.plannerAllPlanned : context.l10n.plannerNotPlannedCount(view.backlog.length),
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(
                editing ? context.l10n.plannerBacklogEditHint : context.l10n.plannerBacklogHint,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 96),
                children: [
                  for (final entry in view.backlogEntries)
                    if (entry.group case final group?)
                      ..._groupRows(context, group, entry.stops)
                    else
                      _backlogRow(context, entry.stops.single.id, entry.stops.single.name),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A group's stops in the backlog: one entry, dragged as one, that opens
  /// to show them.
  List<Widget> _groupRows(BuildContext context, String group, List<Stop> stops) {
    final theme = Theme.of(context);
    final key = groupKey('backlog', group);
    final expanded = isGroupExpanded(key);
    final header = ListTile(
      leading: Icon(Icons.layers_outlined, color: theme.trip.tea),
      title: Text(group, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(stopCount(stops.length, context.l10n)),
      trailing: Icon(expanded ? Icons.expand_less : Icons.expand_more),
      onTap: () => onToggleGroup(key),
    );
    return [
      _draggable(context, BacklogGroupDrag(stopIds: [for (final s in stops) s.id], group: group), header,
          title: group, subtitle: stopCount(stops.length, context.l10n)),
      if (expanded)
        for (final s in stops)
          Padding(
            padding: const EdgeInsets.only(left: 24),
            child: ListTile(
              dense: true,
              title: Text(s.name, maxLines: 1, overflow: TextOverflow.ellipsis),
              onTap: () => openPlannerStop(context, tripId: tripId, stopId: s.id, editing: editing),
            ),
          ),
    ];
  }

  Widget _backlogRow(BuildContext context, String stopId, String name) {
    final row = ListTile(
      leading: Icon(Icons.place_outlined, color: Theme.of(context).trip.tea),
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: () => openPlannerStop(context, tripId: tripId, stopId: stopId, editing: editing),
    );
    return _draggable(context, BacklogDrag(stopId: stopId), row, title: name);
  }

  Widget _draggable(BuildContext context, PlannerDrag data, Widget row, {required String title, String? subtitle}) {
    if (!editing) return row;
    return LongPressDraggable<PlannerDrag>(
      data: data,
      delay: const Duration(milliseconds: 350),
      hapticFeedbackOnStart: true,
      onDragStarted: () {
        // An Undo from the last move would cover the backlog bar.
        ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
        drag.start(data);
      },
      onDragUpdate: (details) => drag.move(details.globalPosition),
      // Not onDragEnd, which is skipped once this row is disposed (see StopRow).
      onDragCompleted: drag.end,
      onDraggableCanceled: (_, _) => drag.end(),
      feedback: DragFeedbackCard(title: title, subtitle: subtitle),
      childWhenDragging: Opacity(opacity: 0.3, child: row),
      child: row,
    );
  }
}
