import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/providers/thumbnail_cache_provider.dart';
import '../../../core/services/thumbnail_cache_service.dart';
import '../../../core/utils/app_result.dart';
import '../../../core/utils/platform_media.dart';
import '../../../shared/theme/app_theme.dart';
import '../../auth/providers/auth_provider.dart';
import '../../sharing/models/trip_member.dart';
import '../../sharing/providers/group_sharing_providers.dart';
import '../../sharing/widgets/member_avatar.dart';
import '../models/shared_photo_places.dart';
import '../models/trip_photo.dart';
import '../providers/trip_photo_providers.dart';

// The photos a trip's members share with each other: how one shows small and
// full screen, and taking it back.

/// How wide a shared photo's small and full-screen copies are, in pixels.
const sharedPhotoTileWidth = 480;
const sharedPhotoFullWidth = 2048;

/// A copy of a shared photo on this device, at most `width` px wide. Null
/// while offline or when Google refuses.
final _driveImagePathProvider = FutureProvider.autoDispose.family<String?, ({String url, int width})>(
  (ref, key) => ref.watch(thumbnailCacheServiceProvider).getOrFetchDriveImage(key.url, width: key.width),
);

/// A shared photo: from the file on this device when it's the user's own,
/// else a copy from the sharer's Google Drive, no larger than it's shown.
class SharedPhotoImage extends ConsumerWidget {
  final TripPhoto photo;
  final int width;
  final BoxFit fit;

  const SharedPhotoImage(this.photo, {super.key, this.width = sharedPhotoTileWidth, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final broken = ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(child: Icon(Icons.broken_image_outlined, color: scheme.onSurfaceVariant)),
    );
    Widget image(String path, Widget Function() orElse) =>
        PlatformImage(path, fit: fit, cacheWidth: width, errorBuilder: (_, _, _) => orElse());
    Widget remote() {
      if (kIsWeb) {
        return image(ThumbnailCacheService.scaledDriveImageUrl(photo.url, width: width) ?? photo.url, () => broken);
      }
      return ref.watch(_driveImagePathProvider((url: photo.url, width: width))).when(
            data: (path) => path == null ? broken : image(path, () => broken),
            loading: () => ColoredBox(color: scheme.surfaceContainerHighest),
            error: (_, _) => broken,
          );
    }

    final own = ref.watch(ownTripPhotoPathsProvider(photo.tripId))[photo.id];
    return own == null || own.isEmpty ? remote() : image(own, remote);
  }
}

/// Who shared [photo], as the trip names them now: `name` is "You" for the
/// user, and someone who left keeps the name they shared it under. `initial`
/// is the name their avatar takes its letter from.
({String name, String initial, String? avatarUrl}) _sharer(BuildContext context, WidgetRef ref, TripPhoto photo) {
  final l10n = context.l10n;
  final member = ref
      .watch(tripMembersProvider(photo.tripId))
      .valueOrNull
      ?.where((m) => m.userId == photo.uploadedBy)
      .firstOrNull;
  final known = [member?.displayName.trim(), photo.uploadedByName?.trim()]
      .firstWhere((n) => n != null && n.isNotEmpty, orElse: () => null);
  final mine = photo.uploadedBy == ref.watch(currentUserIdProvider);
  return (
    name: mine ? l10n.memberNameYou : known ?? l10n.memberNameFormer,
    initial: known ?? (mine ? l10n.memberNameYou : ''),
    avatarUrl: member?.avatarUrl,
  );
}

/// A shared photo in a grid or a row, with who shared it; opens full screen.
class SharedPhotoTile extends ConsumerWidget {
  final TripPhoto photo;

  /// The stop it's of, when that isn't the page it's shown on: named to
  /// screen readers, and offered on the full-screen page.
  final String? placeName;
  final String? placeStopId;

  const SharedPhotoTile({super.key, required this.photo, this.placeName, this.placeStopId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sharer = _sharer(context, ref, photo);
    return Semantics(
      button: true,
      label: [
        sharer.name,
        ?placeName,
        DateFormat.MMMd(context.dateLocale).format(photo.displayTime.toLocal()),
        ?photo.caption,
      ].join(', '),
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('sharedPhoto:${photo.id}'),
        onTap: () => Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(
          builder: (_) => SharedPhotoScreen(photo: photo, placeName: placeName, placeStopId: placeStopId),
        )),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Stack(
            fit: StackFit.expand,
            children: [
              SharedPhotoImage(photo),
              Positioned(
                left: 4,
                bottom: 4,
                child: MemberAvatar(name: sharer.initial, avatarUrl: sharer.avatarUrl, radius: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A shared photo full screen: who shared it, when, what they wrote, the
/// original on Google Drive, and taking it out of the trip for the person
/// who shared it and the trip's owner.
class SharedPhotoScreen extends ConsumerWidget {
  final TripPhoto photo;
  final String? placeName;

  /// The place's page to offer, when it wasn't opened from there.
  final String? placeStopId;

  const SharedPhotoScreen({super.key, required this.photo, this.placeName, this.placeStopId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sharer = _sharer(context, ref, photo);
    final mine = photo.uploadedBy == ref.watch(currentUserIdProvider);
    final canRemove = mine || ref.watch(myTripRoleProvider(photo.tripId)) == TripMemberRole.owner;
    final removing = ref.watch(photoSharingProvider)[photo.id] == PhotoSharingStep.removing;
    final at = photo.displayTime.toLocal();
    final caption = photo.caption?.trim();
    final outlined = OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white38));

    Future<void> remove() async {
      final navigator = Navigator.of(context);
      if (await removeSharedPhotoFlow(context, ref, photo, sharerName: sharer.name) && navigator.mounted) {
        navigator.pop();
      }
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(placeName ?? l10n.photoTitleFallback, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Column(
        children: [
          Expanded(
            child: InteractiveViewer(
              maxScale: 5,
              child: SizedBox.expand(child: SharedPhotoImage(photo, width: sharedPhotoFullWidth, fit: BoxFit.contain)),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      MemberAvatar(name: sharer.initial, avatarUrl: sharer.avatarUrl, radius: 16),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(sharer.name, style: theme.textTheme.titleSmall?.copyWith(color: Colors.white)),
                            Text(
                              '${DateFormat.yMMMEd(context.dateLocale).format(at)} · ${DateFormat.Hm().format(at)}',
                              style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (caption != null && caption.isNotEmpty)
                    ConstrainedBox(
                      // A long one scrolls, so the photo keeps its room.
                      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.2),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(caption, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white)),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (placeStopId case final stopId?)
                        OutlinedButton(
                          style: outlined,
                          onPressed: () {
                            final router = GoRouter.of(context);
                            Navigator.pop(context);
                            router.push('/trips/${photo.tripId}/places/$stopId');
                          },
                          child: Text(l10n.photoOpenPlace),
                        ),
                      OutlinedButton(
                        style: outlined,
                        onPressed: () => launchUrl(
                          Uri.https('drive.google.com', '/file/d/${photo.driveFileId}/view'),
                          mode: LaunchMode.externalApplication,
                        ),
                        child: Text(l10n.sharedPhotoOpenOriginal),
                      ),
                      if (canRemove)
                        OutlinedButton(
                          key: const Key('sharedPhotoRemove'),
                          style: outlined,
                          onPressed: removing ? null : remove,
                          child: Text(removing ? l10n.photoRemovingNow : l10n.commonRemove),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Asks, then takes [photo] out of its trip and says how it went. True once
/// it's out.
Future<bool> removeSharedPhotoFlow(
  BuildContext context,
  WidgetRef ref,
  TripPhoto photo, {
  required String sharerName,
}) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final sharing = ref.read(photoSharingProvider.notifier);
  final mine = photo.uploadedBy == ref.read(currentUserIdProvider);
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.sharedPhotoRemoveTitle),
      content: Text(mine ? l10n.sharedPhotoRemoveBodyMine : l10n.sharedPhotoRemoveBodyOther(sharerName)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l10n.commonCancel)),
        FilledButton(
          key: const Key('sharedPhotoRemoveConfirm'),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(l10n.commonRemove),
        ),
      ],
    ),
  );
  if (ok != true || sharing.isBusy(photo.id)) return false;
  final result = await sharing.remove(photo);
  messenger.showSnackBar(SnackBar(
    content: Text(switch (result) {
      Success(:final value) => value.driveCleanupDeferred ? l10n.sharedPhotoRemovedLater : l10n.sharedPhotoRemoved,
      Failure(:final error) => l10n.sharedPhotoRemoveFailed(error),
    }),
  ));
  return result is Success;
}

/// The photos the members shared of one place, on the place's page. Takes
/// no room while there are none.
class SharedPhotosOfPlace extends ConsumerWidget {
  final String tripId;

  /// The place's stops: one, or a group's.
  final Set<String> stopIds;
  final String placeName;

  const SharedPhotosOfPlace({super.key, required this.tripId, required this.stopIds, required this.placeName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(sharedTripPhotosProvider(tripId)).valueOrNull ?? const <TripPhoto>[];
    final stops = photos.isEmpty ? null : ref.watch(tripStopLookupProvider(tripId)).valueOrNull;
    final here = stops == null ? const <TripPhoto>[] : sharedPhotosAt(photos, stops, stopIds);
    if (here.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text.rich(TextSpan(children: [
              TextSpan(
                text: context.l10n.sharedPhotosHeading,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: '  ${here.length}', style: theme.textTheme.bodySmall?.copyWith(color: theme.trip.tea)),
            ])),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 112,
            child: ListView.separated(
              key: const Key('placeSharedPhotos'),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: here.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (_, i) => SizedBox(width: 112, child: SharedPhotoTile(photo: here[i], placeName: placeName)),
            ),
          ),
        ],
      ),
    );
  }
}
