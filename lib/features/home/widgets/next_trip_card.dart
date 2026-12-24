import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/schedule_logic.dart';
import '../../../shared/theme/app_theme.dart';
import '../../planner/models/planner_view.dart';
import '../../planner/providers/planner_providers.dart';
import '../../trip/models/trip_summary.dart';
import '../providers/home_providers.dart';
import '../../../shared/map/app_map.dart';
import '../../trip/widgets/day_map_pins.dart';
import 'home_mini_map.dart';

/// Home's top card on a day without a trip: the next trip on a small map,
/// with what's still to plan, or a way to start one.
class NextTripCard extends ConsumerWidget {
  final TripSummary? next;

  const NextTripCard({super.key, required this.next});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = this.next;
    return next == null ? const _NoTrip() : _NextTrip(summary: next);
  }
}

/// "Day 3, Days 7–11" for the unplanned day numbers [numbers], in order.
String describeDays(List<int> numbers, {AppLocalizations? l10n}) {
  final runs = <(int, int)>[];
  for (final n in numbers) {
    if (runs.isNotEmpty && runs.last.$2 == n - 1) {
      runs.last = (runs.last.$1, n);
    } else {
      runs.add((n, n));
    }
  }
  return runs.map((r) {
    if (r.$1 == r.$2) {
      return l10n == null ? 'Day ${r.$1}' : l10n.homeSingleDay(r.$1);
    }
    return l10n == null ? 'Days ${r.$1}–${r.$2}' : l10n.homeDayRange(r.$1, r.$2);
  }).join(', ');
}

class _NextTrip extends ConsumerWidget {
  final TripSummary summary;

  const _NextTrip({required this.summary});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final p = theme.trip;
    final today = normalizeDateOnly(ref.watch(homeClockProvider)());
    final first = summary.firstDate;
    final last = summary.lastDate;
    final isPast = last != null && last.isBefore(today);
    final String when;
    if (first == null) {
      when = l10n.homeNextTripNoDates;
    } else if (isPast) {
      final daysAgo = today.difference(last).inDays;
      when = daysAgo == 1 ? l10n.homeRecentTripYesterday : l10n.homeRecentTripDaysAgo(daysAgo);
    } else {
      final days = first.difference(today).inDays;
      when = days == 1 ? l10n.homeNextTripTomorrow : l10n.homeNextTripInDays(days);
    }
    final md = DateFormat.MMMd(context.dateLocale);
    final range = first == null
        ? null
        : summary.lastDate == null || summary.lastDate == first
            ? md.format(first)
            : '${md.format(first)} – ${md.format(summary.lastDate!)}';
    final view = ref.watch(plannerViewProvider(summary.trip.id)).valueOrNull;
    final tripId = summary.trip.id;
    final days = view?.datedDays ?? const <PlannerDay>[];
    final stops = days.fold<int>(0, (n, d) => n + d.items.length);
    final unplanned = [for (final d in days) if (d.items.isEmpty) d.index + 1];
    final firstPlanned = days.where((d) => d.items.isNotEmpty).firstOrNull;

    return Card(
      key: const Key('homeNextTrip'),
      elevation: 0,
      margin: EdgeInsets.zero,
      color: p.wisteriaSoft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(when,
                      style: theme.textTheme.labelMedium
                          ?.copyWith(color: p.wisteria, fontWeight: FontWeight.w700, letterSpacing: 0.6)),
                ),
                if (range != null)
                  DecoratedBox(
                    decoration:
                        BoxDecoration(color: p.wisteria.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(10)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      child: Text(range,
                          style: theme.textTheme.labelMedium?.copyWith(color: p.wisteria, fontWeight: FontWeight.w600)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(summary.trip.title, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            if (stops > 0) ...[
              const SizedBox(height: 12),
              HomeMiniMap(
                key: const Key('homeTripMap'),
                openLabel: l10n.homeOpenMap,
                onOpen: () => context.push('/trips/$tripId/map?day=${Uri.encodeQueryComponent(firstPlanned!.day.id)}'),
                // One pin per block of each day, numbered by its day.
                pins: [
                  for (final d in days)
                    for (final b in planBlocks(d.items))
                      MapPin(
                        id: b.first.stop.id,
                        point: blockPoint(b),
                        name: b.group ?? b.first.stop.name,
                        label: '${d.index + 1}',
                        color: p.wisteria,
                        done: b.items.every((it) => it.done),
                        count: b.items.length,
                      ),
                ],
              ),
            ],
            if (days.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.homeTripDayStopSummary(days.length, stops),
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(width: 12),
                  if (unplanned.isNotEmpty)
                    Expanded(
                      child: Text(l10n.homeDaysNotPlanned(describeDays(unplanned, l10n: l10n)),
                          textAlign: TextAlign.end,
                          style: theme.textTheme.bodyMedium?.copyWith(color: p.vermilion, fontWeight: FontWeight.w600)),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48), backgroundColor: p.wisteria),
              onPressed: () => context.push('/trips/$tripId?tab=plan'),
              child: Text(isPast ? l10n.homeViewTrip : l10n.homeContinuePlanning),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoTrip extends StatelessWidget {
  const _NoTrip();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final p = theme.trip;
    return Card(
      key: const Key('homeNoTrip'),
      elevation: 0,
      margin: EdgeInsets.zero,
      color: p.wisteriaSoft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.homePlanPilgrimageTitle, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(
              l10n.homePlanPilgrimageBody,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: () => context.go('/trips'), child: Text(l10n.homePlanTripButton)),
            const SizedBox(height: 4),
            TextButton(onPressed: () => context.push('/library/import'), child: Text(l10n.homeImportAnitabi)),
            TextButton(
              key: const Key('homeSeeRoutes'),
              onPressed: () => context.push('/t'),
              child: Text(l10n.homeSeeRoutes),
            ),
          ],
        ),
      ),
    );
  }
}
