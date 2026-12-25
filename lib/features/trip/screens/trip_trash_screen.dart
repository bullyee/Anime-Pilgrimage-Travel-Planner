import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/database/database.dart';
import '../../../core/l10n/l10n.dart';
import '../../sharing/providers/group_sharing_providers.dart';
import '../providers/plan_together_providers.dart';
import '../providers/trip_providers.dart';
import '../../../shared/widgets/up_button.dart';

/// "today", "yesterday", "3 days ago", or the date, in the UI language: the
/// "when" that [AppLocalizations.tripTrashDeletedBy] and friends slot in.
String deletedWhen(BuildContext context, DateTime at, {DateTime? now}) {
  final today = DateUtils.dateOnly(now ?? DateTime.now());
  final days = today.difference(DateUtils.dateOnly(at)).inDays;
  final kind = days <= 0
      ? 'today'
      : days == 1
          ? 'yesterday'
          : days < 7
              ? 'ago'
              : 'date';
  return context.l10n.tripTrashWhen(kind, days, DateFormat.MMMd(context.dateLocale).format(at));
}

/// A trip's trash: the days and stops deleted in the last 30 days, with who
/// deleted them and when, and **Restore** for the people who can edit the
/// trip. Opened from the trip's ⋮ menu.
class TripTrashScreen extends ConsumerWidget {
  final String tripId;

  const TripTrashScreen({super.key, required this.tripId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final trash = ref.watch(tripTrashProvider(tripId));
    final canEdit = ref.watch(canEditTripProvider(tripId));
    final trip = ref.watch(tripDetailProvider(tripId)).valueOrNull;
    return Scaffold(
      appBar: AppBar(
        leading: UpButton.ifAlone(context, fallback: '/trips/$tripId'),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.tripPlanRecentlyDeleted),
            if (trip != null)
              Text(trip.title,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
      body: trash.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(context.l10n.tripTrashLoadFailed('$e'))),
        data: (entries) {
          if (entries.isEmpty) {
            return _Empty(
              icon: Icons.delete_outline,
              text: context.l10n.tripTrashEmpty,
            );
          }
          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text(
                  canEdit ? context.l10n.tripTrashIntroEditor : context.l10n.tripTrashIntroViewer,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
              for (final entry in entries) _TrashTile(entry: entry, canRestore: canEdit),
            ],
          );
        },
      ),
    );
  }
}

class _TrashTile extends ConsumerStatefulWidget {
  final TrashEntry entry;
  final bool canRestore;

  const _TrashTile({required this.entry, required this.canRestore});

  @override
  ConsumerState<_TrashTile> createState() => _TrashTileState();
}

class _TrashTileState extends ConsumerState<_TrashTile> {
  bool _busy = false;

  Future<void> _restore() async {
    final entry = widget.entry;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      final repo = ref.read(tripRepositoryProvider);
      if (entry.kind == 'day') {
        await repo.restoreDayBlock(entry.id, window: trashWindow);
      } else {
        await repo.restoreStop(entry.id, window: trashWindow);
      }
      messenger.showSnackBar(
          SnackBar(content: Text(entry.kind == 'day' ? l10n.tripTrashRestoredDay : l10n.tripTrashRestored(entry.title))));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.tripTrashRestoreFailed('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entry = widget.entry;
    final who = ref.watch(memberNameProvider((tripId: entry.tripId, userId: entry.deletedBy)));
    final left = entry.daysLeft(DateTime.now());
    final lines = [
      if (entry.detail != null && entry.detail!.isNotEmpty) entry.detail!,
      context.l10n.tripTrashDeletedBy(left, who, deletedWhen(context, entry.deletedAt)),
    ];
    return ListTile(
      key: Key('trash_${entry.id}'),
      leading: Icon(entry.kind == 'day' ? Icons.calendar_today_outlined : Icons.place_outlined),
      title: Text(entry.kind == 'day' ? context.l10n.tripTrashDayTitle(entry.title) : entry.title,
          maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(lines.join('\n'), style: theme.textTheme.bodySmall),
      isThreeLine: lines.length > 1,
      trailing: widget.canRestore
          ? (_busy
              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
              : TextButton(onPressed: _restore, child: Text(context.l10n.commonRestore)))
          : null,
    );
  }
}

/// Trips the user deleted in the last 30 days, with **Restore**. Opened from
/// My Trips when there are any.
class DeletedTripsScreen extends ConsumerWidget {
  const DeletedTripsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final trips = ref.watch(deletedTripsProvider);
    return Scaffold(
      appBar: AppBar(leading: UpButton.ifAlone(context, fallback: '/trips'), title: Text(context.l10n.tripTrashTripsTitle)),
      body: trips.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(context.l10n.tripTrashTripsLoadFailed('$e'))),
        data: (list) {
          if (list.isEmpty) {
            return _Empty(icon: Icons.delete_outline, text: context.l10n.tripTrashTripsEmpty);
          }
          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text(
                  context.l10n.tripTrashTripsIntro,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
              for (final trip in list) _DeletedTripTile(trip: trip),
            ],
          );
        },
      ),
    );
  }
}

class _DeletedTripTile extends ConsumerStatefulWidget {
  final Trip trip;

  const _DeletedTripTile({required this.trip});

  @override
  ConsumerState<_DeletedTripTile> createState() => _DeletedTripTileState();
}

class _DeletedTripTileState extends ConsumerState<_DeletedTripTile> {
  bool _busy = false;

  Future<void> _restore() async {
    final trip = widget.trip;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final l10n = context.l10n;
    try {
      await ref.read(tripRepositoryProvider).restoreTrip(trip.id, window: trashWindow);
      messenger.showSnackBar(SnackBar(
        content: Text(l10n.tripTrashRestoredTrip(trip.title)),
        action: SnackBarAction(label: l10n.tripTrashOpen, onPressed: () => router.push('/trips/${trip.id}')),
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.tripTrashTripRestoreFailed('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;
    final left = deletedTripDaysLeft(trip, DateTime.now());
    final shared = trip.sharing == 'group';
    return ListTile(
      key: Key('deletedTrip_${trip.id}'),
      leading: Icon(shared ? Icons.group_outlined : Icons.luggage_outlined),
      title: Text(trip.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        shared
            ? context.l10n.tripTrashTripDeletedShared(left, deletedWhen(context, trip.deletedAt!))
            : context.l10n.tripTrashTripDeleted(left, deletedWhen(context, trip.deletedAt!)),
      ),
      trailing: _busy
          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
          : TextButton(onPressed: _restore, child: Text(context.l10n.commonRestore)),
    );
  }
}

int deletedTripDaysLeft(Trip trip, DateTime now) {
  final left = trip.deletedAt!.add(trashWindow).difference(now);
  return left.isNegative ? 0 : (left.inHours / 24).ceil();
}

class _Empty extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Empty({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
