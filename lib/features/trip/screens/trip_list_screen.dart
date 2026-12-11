import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/app_result.dart';
import '../../../shared/theme/app_theme.dart';
import '../../auth/providers/auth_provider.dart';
import '../../sharing/providers/group_sharing_providers.dart' show guestUserId;
import '../controllers/trips_controller.dart';
import '../models/trip_summary.dart';
import '../providers/plan_together_providers.dart';
import '../providers/trip_list_providers.dart';
import '../widgets/trip_card.dart';
import '../widgets/trip_form_sheet.dart';

/// The trip list: all trips, the shared ones or the private ones, under
/// sections that say whether each is under way, coming up, undated or over.
class TripListScreen extends ConsumerStatefulWidget {
  const TripListScreen({super.key});

  @override
  ConsumerState<TripListScreen> createState() => _TripListScreenState();
}

class _TripListScreenState extends ConsumerState<TripListScreen> {
  TripFilter _filter = TripFilter.all;

  @override
  Widget build(BuildContext context) {
    final summaries = ref.watch(tripSummariesProvider);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tripListTitle),
        actions: [
          if (ref.watch(deletedTripsProvider).valueOrNull?.isNotEmpty ?? false)
            IconButton(
              key: const Key('tripListDeleted'),
              tooltip: l10n.tripListRecentlyDeleted,
              icon: const Icon(Icons.restore_from_trash_outlined),
              onPressed: () => context.push('/trips/deleted'),
            ),
          IconButton(
            tooltip: l10n.tripListJoin,
            icon: const Icon(Icons.group_add_outlined),
            onPressed: () => context.push('/join'),
          ),
          // Signing in is only for shared trips, so the account shows here,
          // with the trips, once signed in; it opens Settings, where Sign out is.
          if (ref.watch(currentUserIdProvider) != guestUserId)
            IconButton(
              key: const Key('tripListAccount'),
              tooltip: l10n.tripListAccount,
              icon: const Icon(Icons.account_circle_outlined),
              onPressed: () => context.push('/settings'),
            ),
        ],
      ),
      body: summaries.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.tripListLoadFailed('$e'), textAlign: TextAlign.center),
          ),
        ),
        data: (trips) {
          if (trips.isEmpty) return _EmptyTrips(onCreate: () => _createTrip(context, ref));
          final shown = [for (final t in trips) if (_filter.matches(t.trip)) t];
          int count(TripFilter f) => trips.where((t) => f.matches(t.trip)).length;
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<TripFilter>(
                        segments: [
                          for (final (filter, label) in [
                            (TripFilter.all, l10n.tripListFilterAll),
                            (TripFilter.shared, l10n.tripListFilterShared),
                            (TripFilter.private, l10n.tripListFilterPrivate),
                          ])
                            ButtonSegment(value: filter, label: _FilterLabel(label, count(filter))),
                        ],
                        selected: {_filter},
                        onSelectionChanged: (picked) => setState(() => _filter = picked.first),
                      ),
                    ),
                  ),
                  const Padding(padding: EdgeInsets.fromLTRB(16, 4, 16, 4), child: ExampleRoutesEntry()),
                  Expanded(
                    child: shown.isEmpty
                        ? _EmptyFilter(filter: _filter)
                        : ListView(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                            children: [
                              for (final (section, items) in groupTripSummaries(shown)) ...[
                                _SectionHeader(section.title(l10n)),
                                for (final t in items)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: TripCard(
                                      summary: t,
                                      onTap: () => context.push('/trips/${t.trip.id}'),
                                    ),
                                  ),
                              ],
                            ],
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      // The empty state has its own button.
      floatingActionButton: (summaries.valueOrNull?.isEmpty ?? true)
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _createTrip(context, ref),
              icon: const Icon(Icons.add),
              label: Text(l10n.tripListNewTrip),
            ),
    );
  }

  Future<void> _createTrip(BuildContext context, WidgetRef ref) async {
    final form = await showTripForm(context);
    if (form == null || !context.mounted) return;
    final result = await ref.read(tripsControllerProvider.notifier).createTrip(
          title: form.title,
          description: form.description,
          startDate: form.startDate,
          dayCount: form.dayCount,
        );
    if (!context.mounted) return;
    switch (result) {
      case Success(:final value):
        context.push('/trips/${value.id}');
      case Failure(:final error):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.tripListCreateFailed('$error'))),
        );
    }
  }
}

/// "Shared 2": a filter's name and how many trips it holds.
class _FilterLabel extends StatelessWidget {
  final String label;
  final int count;

  const _FilterLabel(this.label, this.count);

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Text.rich(TextSpan(children: [
      TextSpan(text: '$label '),
      TextSpan(text: '$count', style: TextStyle(color: muted)),
    ]));
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 1.1, color: theme.colorScheme.onSurfaceVariant),
      ),
    );
  }
}

/// A filter with nothing in it. The shared one offers to join a trip.
class _EmptyFilter extends StatelessWidget {
  final TripFilter filter;

  const _EmptyFilter({required this.filter});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final (icon, title, text) = switch (filter) {
      TripFilter.shared => (
          Icons.group_outlined,
          l10n.tripListNoShared,
          l10n.tripListNoSharedHint,
        ),
      _ => (
          Icons.lock_outline,
          l10n.tripListNoPrivate,
          l10n.tripListNoPrivateHint,
        ),
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 96),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: theme.trip.wisteriaSoft,
              child: Icon(icon, size: 30, color: theme.trip.wisteria),
            ),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              text,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            if (filter == TripFilter.shared) ...[
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () => context.push('/join'),
                icon: const Icon(Icons.group_add_outlined),
                label: Text(l10n.tripListJoin),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyTrips extends StatelessWidget {
  final VoidCallback onCreate;

  const _EmptyTrips({required this.onCreate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.luggage_outlined, size: 56, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(l10n.tripListEmptyTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              l10n.tripListEmptyBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: Text(l10n.tripListNewTrip),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => context.push('/join'),
              icon: const Icon(Icons.group_add_outlined),
              label: Text(l10n.tripListJoinWithInvite),
            ),
            const SizedBox(height: 16),
            const ExampleRoutesEntry(),
          ],
        ),
      ),
    );
  }
}

/// The way to the example routes, at the top of My Trips: routes we've
/// walked, to copy into a trip of your own.
class ExampleRoutesEntry extends StatelessWidget {
  const ExampleRoutesEntry({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = theme.trip;
    final l10n = context.l10n;
    return Material(
      key: const Key('exampleRoutesEntry'),
      color: p.wisteriaSoft,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('/t'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Icon(Icons.route_outlined, color: p.wisteria),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.routesTitle, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    Text(l10n.routesEntrySubtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
