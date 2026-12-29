import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/app_result.dart';
import '../../../shared/theme/app_theme.dart';
import '../../auth/providers/auth_provider.dart';
import '../../sharing/providers/group_sharing_providers.dart';
import '../../sync/providers/trip_photo_upload_quality_provider.dart';
import '../../sync/widgets/trip_photo_upload_quality_picker.dart';
import '../../trip/providers/trip_photo_providers.dart';
import '../../trip/screens/trip_place_screen.dart' show Utf16LengthLimit;
import '../../trip/services/trip_photo_service.dart';
import '../../trip/widgets/shared_photos.dart';

/// On a photo's page: shares it to a trip, or says which trip it's shared to
/// and takes it back. Takes no room for a photo no shared trip can have.
class PhotoShareBar extends ConsumerWidget {
  final Photo photo;

  const PhotoShareBar({super.key, required this.photo});

  Future<void> _share(BuildContext context, WidgetRef ref, List<Trip> trips) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final sharing = ref.read(photoSharingProvider.notifier);
    final choice = await showModalBottomSheet<({Trip trip, String caption})>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _ShareSheet(trips: trips),
    );
    if (choice == null || sharing.isBusy(photo.id)) return;
    final result = await sharing.share(photoId: photo.id, tripId: choice.trip.id, caption: choice.caption);
    messenger.showSnackBar(SnackBar(
      content: Text(switch (result) {
        Success() => l10n.photoSharedTo(choice.trip.title),
        Failure(:final error) => l10n.photoShareFailed(error),
      }),
    ));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final step = ref.watch(photoSharingProvider)[photo.id];
    final trips = ref.watch(photoShareTripsProvider(photo.id)).valueOrNull ?? const <Trip>[];

    if (step != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          key: const Key('photoShareBusy'),
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)),
            const SizedBox(width: 10),
            Text(step == PhotoSharingStep.sharing ? l10n.photoSharingNow : l10n.photoRemovingNow),
          ],
        ),
      );
    }

    if (photo.isShared) {
      final trip = trips.where((t) => t.id == photo.tripId).firstOrNull;
      if (trip == null) return const SizedBox.shrink();
      final me = ref.watch(currentUserIdProvider);
      final shared = ref
          .watch(sharedTripPhotosProvider(trip.id))
          .valueOrNull
          ?.where((p) => p.id == photo.id && p.uploadedBy == me)
          .firstOrNull;
      return Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          children: [
            Icon(Icons.group_outlined, size: 20, color: theme.trip.tea),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.photoSharedTo(trip.title),
                key: const Key('photoSharedTo'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.trip.tea),
              ),
            ),
            if (shared != null)
              TextButton(
                key: const Key('photoUnshare'),
                onPressed: () => removeSharedPhotoFlow(context, ref, shared, sharerName: l10n.memberNameYou),
                child: Text(l10n.commonRemove),
              ),
          ],
        ),
      );
    }

    final open = [for (final t in trips) if (ref.watch(canEditTripProvider(t.id))) t];
    if (open.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FilledButton.tonalIcon(
        key: const Key('photoShareToTrip'),
        onPressed: () => _share(context, ref, open),
        icon: const Icon(Icons.group_add_outlined),
        label: Text(
          open.length == 1 ? l10n.photoShareToNamedTrip(open.single.title) : l10n.photoShareToTrip,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

/// What sharing means, which trip when there are several, a caption and the
/// upload quality. Pops with the trip and caption.
class _ShareSheet extends ConsumerStatefulWidget {
  final List<Trip> trips;

  const _ShareSheet({required this.trips});

  @override
  ConsumerState<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends ConsumerState<_ShareSheet> {
  final _caption = TextEditingController();
  late String _tripId = widget.trips.first.id;

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final quality = ref.watch(tripPhotoUploadQualityProvider);
    final single = widget.trips.length == 1;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                single ? l10n.photoShareToNamedTrip(widget.trips.single.title) : l10n.photoShareToTrip,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.photoShareBody,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              if (!single)
                RadioGroup<String>(
                  groupValue: _tripId,
                  onChanged: (id) => setState(() => _tripId = id ?? _tripId),
                  child: Column(
                    children: [
                      for (final t in widget.trips)
                        RadioListTile<String>(
                          key: ValueKey('shareTo-${t.id}'),
                          value: t.id,
                          contentPadding: EdgeInsets.zero,
                          title: Text(t.title),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('photoShareCaption'),
                controller: _caption,
                minLines: 1,
                maxLines: 4,
                maxLength: TripPhotoService.maxCaptionLength,
                inputFormatters: [Utf16LengthLimit(TripPhotoService.maxCaptionLength)],
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l10n.photoShareCaption),
              ),
              ListTile(
                key: const Key('photoShareQuality'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.photo_size_select_large_outlined),
                title: Text(l10n.settingsTripPhotoUploadQualityTitle),
                subtitle: Text(tripPhotoUploadQualityLabel(l10n, quality)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showTripPhotoUploadQualityPicker(context),
              ),
              const SizedBox(height: 8),
              FilledButton(
                key: const Key('photoShareConfirm'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: () => Navigator.pop(
                  context,
                  (trip: widget.trips.firstWhere((t) => t.id == _tripId), caption: _caption.text),
                ),
                child: Text(l10n.photoShareAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
