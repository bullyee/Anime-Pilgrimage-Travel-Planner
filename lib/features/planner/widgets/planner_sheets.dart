import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/database/database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/app_result.dart';
import '../../../core/utils/schedule_logic.dart';
import '../../../shared/theme/app_theme.dart';
import '../../sharing/providers/group_sharing_providers.dart';
import '../../trip/controllers/trip_stops_controller.dart';
import '../../trip/models/stop_group.dart';
import '../controllers/day_planner_controller.dart';
import '../models/planner_view.dart';
import '../providers/planner_providers.dart';
import 'day_card.dart' show dayLabel, dayName, dayWithDate;

/// Shows [result]'s error, or [ok] when it worked. An [action] (Undo) goes
/// away with the message: a SnackBar with an action would otherwise stay until
/// dismissed, covering the backlog drop bar.
void reportResult(BuildContext context, AppResult<dynamic> result, {String? ok, SnackBarAction? action}) {
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  switch (result) {
    case Failure(:final error):
      messenger.showSnackBar(SnackBar(content: Text(error)));
    case Success():
      if (ok != null) messenger.showSnackBar(SnackBar(content: Text(ok), action: action, persist: false));
  }
}

/// Opens a stop from the plan: its page when the plan is read-only, where
/// everything about it is (frames, Take photo, notes, Mark visited); its
/// sheet while editing, for quick changes (time, stay, another day, the
/// backlog) without leaving the plan.
void openPlannerStop(BuildContext context, {required String tripId, required String stopId, required bool editing}) {
  if (editing) {
    showPlannerStopSheet(context, tripId: tripId, stopId: stopId, editing: true);
  } else {
    context.push('/trips/$tripId/stops/${Uri.encodeComponent(stopId)}');
  }
}

/// A stop's details and the quick actions for it. While editing, the stay
/// can be changed and the stop moved to another day or back to the backlog.
Future<void> showPlannerStopSheet(
  BuildContext context, {
  required String tripId,
  required String stopId,
  required bool editing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _StopSheet(tripId: tripId, stopId: stopId, editing: editing),
  );
}

class _StopSheet extends ConsumerStatefulWidget {
  final String tripId;
  final String stopId;
  final bool editing;

  const _StopSheet({required this.tripId, required this.stopId, required this.editing});

  @override
  ConsumerState<_StopSheet> createState() => _StopSheetState();
}

class _StopSheetState extends ConsumerState<_StopSheet> {
  bool _showTiming = false;

  @override
  Widget build(BuildContext context) {
    final tripId = widget.tripId;
    final stopId = widget.stopId;
    final editing = widget.editing;
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final locale = context.dateLocale;
    final view = ref.watch(plannerViewProvider(tripId)).valueOrNull;
    if (view == null) return const SizedBox(height: 160, child: Center(child: CircularProgressIndicator()));

    PlannerDay? foundDay;
    PlannerItem? foundItem;
    for (final d in view.days) {
      for (final it in d.items) {
        if (it.stop.id == stopId) {
          foundDay = d;
          foundItem = it;
        }
      }
    }
    // Final copies, so they stay promoted inside the callbacks below.
    final day = foundDay;
    final item = foundItem;
    final stop = item?.stop ?? view.backlog.where((s) => s.id == stopId).firstOrNull;
    if (stop == null) {
      return Padding(padding: const EdgeInsets.all(24), child: Text(l10n.tripErrorStopGone));
    }
    final controller = ref.read(dayPlannerControllerProvider.notifier);
    final canEdit = ref.watch(canEditTripProvider(tripId));
    final group = stopGroup(stop);
    // A stop shown inside its group's block, on its day or in the backlog,
    // moves with the group; taken out of the group, it moves on its own.
    final movesWithGroup = group != null &&
        (day != null
            ? day.blocks.any((b) => b.isGroup && b.items.contains(item))
            : view.backlogEntries.any((e) => e.isGroup && e.stops.contains(stop)));

    Widget fact(String label, Widget value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(width: 96, child: Text(label, style: theme.textTheme.labelLarge)),
              Expanded(child: value),
            ],
          ),
        );
    Widget text(String? value) => Text(value ?? '', style: theme.textTheme.bodyMedium);

    // The stop before this one on its day, and when this stop would start
    // after it: its end plus the travel time from it.
    final index = item == null ? -1 : day!.items.indexOf(item);
    final previous = index > 0 ? day!.items[index - 1] : null;
    final followsAt = previous == null ? null : previous.endMinutes + previous.item.transitMinutes;
    final isLast = item != null && index == day!.items.length - 1;
    final hasTimes = day?.hasTimes ?? false;
    final showTiming = _showTiming || hasTimes;

    final String when;
    if (item == null) {
      when = l10n.plannerNotOnDay;
    } else {
      final range = '${formatTimelineMinutes(item.startMinutes)}–${formatTimelineMinutes(item.endMinutes)}';
      final slot = !hasTimes
          ? l10n.plannerStopNumber(index + 1)
          : item.fixed
              ? l10n.plannerTimeRangeFixed(range)
              : range;
      when = '${dayWithDate(day!, l10n, locale)} · $slot';
    }

    Widget stepper({
      required int value,
      required int min,
      required String less,
      required String more,
      required ValueChanged<int> onChanged,
    }) =>
        Row(
          children: [
            IconButton.outlined(
              tooltip: less,
              onPressed: value - 5 < min ? null : () => onChanged(value - 5),
              icon: const Icon(Icons.remove),
            ),
            SizedBox(width: 72, child: Text(l10n.plannerMinutes(value), textAlign: TextAlign.center, style: theme.textTheme.titleSmall)),
            IconButton.outlined(tooltip: more, onPressed: () => onChanged(value + 5), icon: const Icon(Icons.add)),
          ],
        );

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          children: [
            Text(stop.name, style: theme.textTheme.titleLarge),
            Text(
              stop.source == null ? l10n.plannerOwnSpot : l10n.plannerSpotFrom(stop.source!),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            fact(l10n.plannerFactWhen, text(when)),
            if (group != null)
              fact(
                l10n.plannerFactGroup,
                Row(
                  children: [
                    Expanded(child: text(group)),
                    if (editing)
                      TextButton(
                        onPressed: () async {
                          final result = await ref
                              .read(tripStopsControllerProvider.notifier)
                              .ungroupStops(tripId: tripId, stopIds: [stop.id]);
                          if (context.mounted) reportResult(context, result, ok: l10n.plannerTookOutOfGroup(stop.name, group));
                        },
                        child: Text(l10n.plannerTakeOutOfGroup),
                      ),
                  ],
                ),
              ),
            if (item != null && editing && !showTiming)
              fact(
                l10n.plannerFactTime,
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => setState(() => _showTiming = true),
                    icon: const Icon(Icons.schedule, size: 18),
                    label: Text(l10n.plannerAddTime),
                  ),
                ),
              ),
            if (item != null && editing && showTiming)
              fact(
                l10n.plannerFactStarts,
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      formatTimelineMinutes(item.startMinutes),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: item.conflict ? theme.trip.vermilion : item.fixed ? theme.trip.tea : null,
                      ),
                    ),
                    Text(
                      item.fixed
                          ? l10n.plannerStartFixed
                          : previous == null
                              ? l10n.plannerStartOfDay
                              : l10n.plannerStartAfterPrevious,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    TextButton(
                      onPressed: () async {
                        final minutes = await pickStartTime(context, initial: item.startMinutes, followsAt: followsAt);
                        if (minutes != null) await controller.setFixedTime(item.item.id, minutes);
                      },
                      child: Text(item.fixed ? l10n.plannerChangeTime : l10n.plannerSetTime),
                    ),
                    if (item.fixed)
                      IconButton(
                        tooltip: l10n.plannerClearFixedTime,
                        onPressed: () => controller.setFixedTime(item.item.id, null),
                        icon: const Icon(Icons.close),
                      ),
                  ],
                ),
              ),
            if (item != null && showTiming && item.conflict && followsAt != null)
              Padding(
                padding: const EdgeInsets.only(left: 96, bottom: 4),
                child: Text(
                  l10n.plannerStartsTooEarly(formatTimelineMinutes(followsAt)),
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.trip.vermilion),
                ),
              ),
            if (item != null && showTiming)
              fact(
                l10n.plannerFactStay,
                editing
                    ? stepper(
                        value: item.item.stayMinutes,
                        min: 5,
                        less: l10n.plannerStayShorter,
                        more: l10n.plannerStayLonger,
                        onChanged: (m) => controller.setStay(item.item.id, m),
                      )
                    : text(l10n.plannerMinutes(item.item.stayMinutes)),
              ),
            if (item != null && showTiming && !isLast && (editing || item.item.transitMinutes > 0))
              fact(
                l10n.plannerFactTravel,
                editing
                    ? stepper(
                        value: item.item.transitMinutes,
                        min: 0,
                        less: l10n.plannerTravelLess,
                        more: l10n.plannerTravelMore,
                        onChanged: (m) => controller.setTransit(item.item.id, m),
                      )
                    : text(l10n.plannerTravelToNext(item.item.transitMinutes)),
              ),
            if (stop.note?.trim().isNotEmpty ?? false) fact(l10n.plannerFactTripNote, text(stop.note)),
            if (stop.address?.trim().isNotEmpty ?? false) fact(l10n.plannerFactAddress, text(stop.address)),
            if (stop.description?.trim().isNotEmpty ?? false) fact(l10n.plannerFactAbout, text(stop.description)),
            if (stop.accessTips?.trim().isNotEmpty ?? false) fact(l10n.plannerFactGettingThere, text(stop.accessTips)),
            if (stop.businessHours?.trim().isNotEmpty ?? false) fact(l10n.plannerFactHours, text(stop.businessHours)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    // The sheet's context is gone once it closes, so take the router first.
                    final router = GoRouter.of(context);
                    Navigator.pop(context);
                    router.push('/trips/$tripId/stops/${stop.id}');
                  },
                  icon: const Icon(Icons.open_in_full),
                  label: Text(l10n.plannerOpenStopPage),
                ),
                if (item != null && canEdit)
                  OutlinedButton.icon(
                    onPressed: () => controller.setVisited(item.item.id, !item.done),
                    icon: Icon(item.done ? Icons.check_circle : Icons.radio_button_unchecked),
                    label: Text(item.done ? l10n.plannerMarkNotVisited : l10n.plannerMarkVisited),
                  ),
                if (editing && item != null && !movesWithGroup && day!.items.length > 1) ...[
                  if (index > 0)
                    OutlinedButton.icon(
                      onPressed: () async {
                        final result = await controller.moveItem(
                          itemId: item.item.id,
                          toDayId: day.day.id,
                          beforeItemId: day.items[index - 1].item.id,
                        );
                        if (context.mounted && result is Failure) reportResult(context, result);
                      },
                      icon: const Icon(Icons.arrow_upward),
                      label: Text(l10n.placesMoveUp),
                    ),
                  if (!isLast)
                    OutlinedButton.icon(
                      onPressed: () async {
                        final beforeId = index + 2 < day.items.length ? day.items[index + 2].item.id : null;
                        final result = await controller.moveItem(
                          itemId: item.item.id,
                          toDayId: day.day.id,
                          beforeItemId: beforeId,
                        );
                        if (context.mounted && result is Failure) reportResult(context, result);
                      },
                      icon: const Icon(Icons.arrow_downward),
                      label: Text(l10n.placesMoveDown),
                    ),
                ],
                if (editing && item != null && !movesWithGroup)
                  OutlinedButton.icon(
                    onPressed: () async {
                      final itemId = item.item.id;
                      final result = await controller.unschedule(itemId);
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      reportResult(context, result,
                          ok: l10n.plannerMovedToBacklog(stop.name),
                          action: SnackBarAction(label: l10n.commonUndo, onPressed: () => controller.restoreItem(itemId)));
                    },
                    icon: const Icon(Icons.inbox_outlined),
                    label: Text(l10n.plannerMoveToBacklog),
                  ),
                if (editing)
                  OutlinedButton.icon(
                    onPressed: () => _remove(context, ref, stop, day),
                    icon: const Icon(Icons.delete_outline),
                    label: Text(l10n.plannerRemoveFromTrip),
                  ),
              ],
            ),
            if (editing && movesWithGroup) ...[
              const SizedBox(height: 16),
              Text(
                l10n.plannerMovesWithGroup,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
            if (editing && !movesWithGroup) ...[
              const SizedBox(height: 16),
              Text(item == null ? l10n.plannerAddToDay : l10n.plannerMoveToAnotherDay, style: theme.textTheme.titleSmall),
              for (final d in view.days)
                if (d != day)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(d.isBackup ? Icons.beach_access_outlined : Icons.today_outlined),
                    title: Text(dayWithDate(d, l10n, locale)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      final result = item == null
                          ? await controller.scheduleStop(tripId: tripId, stopId: stop.id, dayId: d.day.id)
                          : await controller.moveItem(itemId: item.item.id, toDayId: d.day.id);
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      reportResult(context, result, ok: l10n.plannerMovedToDay(stop.name, dayName(d, l10n)));
                    },
                  ),
            ],
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(onPressed: () => Navigator.pop(context), child: Text(l10n.commonDone)),
            ),
          ],
        ),
      ),
    );
  }

  /// Takes [stop] out of the trip after asking, as the stop page does, so a
  /// stop in the backlog can go without opening its page.
  Future<void> _remove(BuildContext context, WidgetRef ref, Stop stop, PlannerDay? day) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.plannerRemoveStopTitle(stop.name)),
        content: Text(day == null ? l10n.plannerRemoveStopBody : l10n.plannerRemoveStopBodyOnDay(dayName(day, l10n))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l10n.commonRemove)),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final result = await ref.read(tripStopsControllerProvider.notifier).removeStop(stop.id);
    if (!context.mounted) return;
    Navigator.pop(context);
    reportResult(context, result, ok: l10n.plannerRemovedStop(stop.name));
  }
}

/// Asks for a stop's start time, in minutes from the day's midnight. A time
/// in the small hours after an evening counts as the same night, so it runs
/// past 24:00 (01:30 becomes 25:30), the way late pilgrimage spots are planned.
Future<int?> pickStartTime(BuildContext context, {required int initial, int? followsAt}) async {
  final picked = await showTimePicker(
    context: context,
    helpText: context.l10n.plannerStartTime,
    initialTime: TimeOfDay(hour: (initial ~/ 60) % 24, minute: initial % 60),
  );
  if (picked == null) return null;
  return startMinutesFor(picked.hour * 60 + picked.minute, after: followsAt ?? initial);
}

/// [clock] minutes on the day, moved past midnight when it falls in the
/// small hours and [after] (when the stop would otherwise start) is in the
/// evening or later.
int startMinutesFor(int clock, {required int after}) {
  const evening = 18 * 60;
  const smallHours = 6 * 60;
  return clock < smallHours && after >= evening ? clock + 24 * 60 : clock;
}

/// "Pick a date between Fri, Apr 30 and Sat, May 1.", "... on Fri, Apr 30 or
/// later.", or "... on Sat, May 1 or earlier.". [locale] is a `DateFormat` locale.
String pinRangeText(PinRange range, AppLocalizations l10n, [String? locale]) {
  final f = DateFormat.MMMEd(locale);
  if (range.min != null && range.max != null) return l10n.plannerPinPickBetween(f.format(range.min!), f.format(range.max!));
  if (range.min != null) return l10n.plannerPinPickFrom(f.format(range.min!));
  if (range.max != null) return l10n.plannerPinPickUntil(f.format(range.max!));
  return l10n.plannerPinPickAny;
}

/// Pins a day to a date the user picks, or unpins it.
Future<void> showPinSheet(BuildContext context, WidgetRef ref, PlannerView view, PlannerDay day) {
  final range = view.pinRangeFor(day);
  final controller = ref.read(dayPlannerControllerProvider.notifier);
  final next = range.nextPinned;
  final l10n = context.l10n;
  final locale = context.dateLocale;
  final why = next == null
      ? ''
      : ' ${l10n.plannerPinNextPinned(dayLabel(next, l10n), DateFormat.MMMEd(locale).format(next.date!))}';

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      DateTime local(DateTime d) => DateTime(d.year, d.month, d.day);
      Future<void> pick() async {
        final today = DateUtils.dateOnly(DateTime.now());
        final first = range.min == null ? DateTime(today.year - 5) : local(range.min!);
        final last = range.max == null ? DateTime(today.year + 5, 12, 31) : local(range.max!);
        var initial = day.date == null ? (range.min == null ? today : first) : local(day.date!);
        if (initial.isBefore(first)) initial = first;
        if (initial.isAfter(last)) initial = last;
        final picked = await showDatePicker(
          context: sheetContext,
          initialDate: initial,
          firstDate: first,
          lastDate: last,
          helpText: l10n.plannerPinPickerHelp(dayLabel(day, l10n)),
        );
        if (picked == null || !sheetContext.mounted) return;
        final result = await controller.pinDay(day.day.id, picked);
        if (!sheetContext.mounted) return;
        Navigator.pop(sheetContext);
        reportResult(context, result, ok: l10n.plannerDayPinned(dayLabel(day, l10n), DateFormat.MMMEd(locale).format(picked)));
      }

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                day.isPinned ? l10n.plannerChangePinTitle(dayLabel(day, l10n)) : l10n.plannerPinTitle(dayLabel(day, l10n)),
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.plannerPinExplain,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Text(
                range.isEmpty
                    ? '${l10n.plannerPinRangeEmpty}$why'
                    : '${pinRangeText(range, l10n, locale)}$why',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  if (day.isPinned)
                    TextButton(
                      onPressed: () async {
                        final result = await controller.pinDay(day.day.id, null);
                        if (!sheetContext.mounted) return;
                        Navigator.pop(sheetContext);
                        reportResult(context, result, ok: l10n.plannerDayUnpinned(dayLabel(day, l10n)));
                      },
                      child: Text(l10n.plannerUnpin),
                    ),
                  const Spacer(),
                  TextButton(onPressed: () => Navigator.pop(sheetContext), child: Text(l10n.commonCancel)),
                  const SizedBox(width: 8),
                  FilledButton(onPressed: range.isEmpty ? null : pick, child: Text(l10n.plannerPickDate)),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Lists the backlog so stops can be put on [day] without dragging. The
/// sheet stays open, so several stops can be added in a row.
Future<void> showAddFromBacklogSheet(BuildContext context, {required String tripId, required PlannerDay day}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _AddFromBacklogSheet(tripId: tripId, dayId: day.day.id),
  );
}

class _AddFromBacklogSheet extends ConsumerWidget {
  final String tripId;
  final String dayId;

  const _AddFromBacklogSheet({required this.tripId, required this.dayId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final view = ref.watch(plannerViewProvider(tripId)).valueOrNull;
    final day = view?.dayById(dayId);
    if (view == null || day == null) return const SizedBox(height: 160);
    final controller = ref.read(dayPlannerControllerProvider.notifier);

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(l10n.plannerAddToDayTitle(dayWithDate(day, l10n, context.dateLocale)), style: theme.textTheme.titleLarge),
            ),
            if (view.backlog.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.plannerBacklogEmpty,
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: () {
                            final router = GoRouter.of(context);
                            Navigator.pop(context);
                            router.push('/trips/$tripId/stops/add?day=${Uri.encodeQueryComponent(dayId)}');
                          },
                          icon: const Icon(Icons.collections_bookmark_outlined),
                          label: Text(l10n.placesAddFromLibrary),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            final router = GoRouter.of(context);
                            Navigator.pop(context);
                            router.push('/trips/$tripId/stops/new');
                          },
                          icon: const Icon(Icons.add_location_alt_outlined),
                          label: Text(l10n.placesAddNewSpot),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final entry in view.backlogEntries)
                      if (entry.group case final group?)
                        ListTile(
                          leading: Icon(Icons.layers_outlined, color: theme.trip.tea),
                          title: Text(group),
                          subtitle: Text(stopCount(entry.stops.length, l10n)),
                          trailing: const Icon(Icons.add_circle_outline),
                          onTap: () async {
                            final result = await controller.scheduleStops(
                              tripId: tripId,
                              stopIds: [for (final s in entry.stops) s.id],
                              dayId: dayId,
                            );
                            if (context.mounted && result is Failure) reportResult(context, result);
                          },
                        )
                      else
                        ListTile(
                          title: Text(entry.stops.single.name),
                          subtitle: entry.stops.single.address == null
                              ? null
                              : Text(entry.stops.single.address!, maxLines: 1, overflow: TextOverflow.ellipsis),
                          trailing: const Icon(Icons.add_circle_outline),
                          onTap: () async {
                            final result =
                                await controller.scheduleStop(tripId: tripId, stopId: entry.stops.single.id, dayId: dayId);
                            if (context.mounted && result is Failure) reportResult(context, result);
                          },
                        ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Row(
                children: [
                  if (view.backlog.isNotEmpty)
                    TextButton.icon(
                      onPressed: () {
                        final router = GoRouter.of(context);
                        Navigator.pop(context);
                        router.push('/trips/$tripId/stops/add?day=${Uri.encodeQueryComponent(dayId)}');
                      },
                      icon: const Icon(Icons.collections_bookmark_outlined, size: 18),
                      label: Text(l10n.placesAddFromLibrary),
                    ),
                  const Spacer(),
                  FilledButton(onPressed: () => Navigator.pop(context), child: Text(l10n.commonDone)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
