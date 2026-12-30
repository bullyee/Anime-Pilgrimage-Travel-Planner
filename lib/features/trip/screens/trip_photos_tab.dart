import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../shared/theme/app_theme.dart';
import '../../photos/screens/photos_screen.dart' show photoDayName;
import '../../sharing/providers/group_sharing_providers.dart';
import '../models/shared_photo_places.dart';
import '../models/trip_photo.dart';
import '../providers/trip_photo_providers.dart';
import '../widgets/shared_photos.dart';

/// A shared trip's Photos tab: the photos its members chose to share, by day
/// or by place, newest first. Sharing one starts from the photo's own page,
/// so this leads there.
class TripPhotosTab extends ConsumerStatefulWidget {
  final String tripId;

  const TripPhotosTab({super.key, required this.tripId});

  @override
  ConsumerState<TripPhotosTab> createState() => _TripPhotosTabState();
}

class _TripPhotosTabState extends ConsumerState<TripPhotosTab> {
  bool _byPlace = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final photos = ref.watch(sharedTripPhotosProvider(widget.tripId));
    final stops = ref.watch(tripStopLookupProvider(widget.tripId)).valueOrNull;
    final canShare = ref.watch(canEditTripProvider(widget.tripId));
    return photos.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.sharedPhotosLoadFailed('$e'))),
      ),
      data: (list) => list.isEmpty ? _Empty(canShare: canShare) : _grid(context, list, stops, canShare: canShare),
    );
  }

  Widget _grid(BuildContext context, List<TripPhoto> photos, TripStopLookup? lookup, {required bool canShare}) {
    final l10n = context.l10n;
    final stops = lookup ?? TripStopLookup(const []);
    final now = DateTime.now();
    final sections = _byPlace
        ? [
            for (final (:stop, photos: group) in groupSharedPhotosByPlace(photos, stops))
              (stop == null ? l10n.sharedPhotosElsewhere : placeNameOf(stop), group),
          ]
        : [
            for (final (day, group) in groupTripPhotosByDay(photos)) (photoDayName(day, now, l10n: l10n), group),
          ];
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: CustomScrollView(
          key: const Key('tripPhotos'),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ChoiceChip(
                      label: Text(l10n.photosByDay),
                      selected: !_byPlace,
                      onSelected: (_) => setState(() => _byPlace = false),
                    ),
                    ChoiceChip(
                      key: const Key('tripPhotosByPlace'),
                      label: Text(l10n.photosByPlace),
                      selected: _byPlace,
                      onSelected: (_) => setState(() => _byPlace = true),
                    ),
                    if (canShare)
                      TextButton.icon(
                        onPressed: () => context.go('/photos'),
                        icon: const Icon(Icons.add_photo_alternate_outlined),
                        label: Text(l10n.sharedPhotosChoose),
                      ),
                  ],
                ),
              ),
            ),
            for (final (title, group) in sections) ...[
              SliverToBoxAdapter(child: _Header(text: title, count: group.length)),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 160,
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                  ),
                  itemCount: group.length,
                  itemBuilder: (context, i) {
                    final stop = stops.stopOf(group[i]);
                    return SharedPhotoTile(
                      photo: group[i],
                      placeName: stop == null ? null : placeNameOf(stop),
                      placeStopId: stop?.id,
                    );
                  },
                ),
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String text;
  final int count;

  const _Header({required this.text, required this.count});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(color: theme.trip.tea, fontWeight: FontWeight.w700),
            ),
          ),
          Text('$count', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final bool canShare;

  const _Empty({required this.canShare});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(Icons.photo_library_outlined, size: 56, color: theme.trip.tea),
            const SizedBox(height: 12),
            Text(l10n.sharedPhotosEmptyTitle, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              canShare ? l10n.sharedPhotosEmptyBody : l10n.sharedPhotosEmptyViewer,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            if (canShare) ...[
              const SizedBox(height: 16),
              FilledButton.tonal(onPressed: () => context.go('/photos'), child: Text(l10n.sharedPhotosChoose)),
            ],
          ],
        ),
      ),
    );
  }
}
