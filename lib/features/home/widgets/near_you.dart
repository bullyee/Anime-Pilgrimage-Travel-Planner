import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../shared/theme/app_theme.dart';
import '../../camera/services/anime_camera_launcher.dart';
import '../../library/providers/library_providers.dart';
import '../../library/services/place_display_name.dart';
import '../../library/widgets/spot_thumb.dart';
import '../providers/home_providers.dart';

/// Library places near the phone, the same on every day: a trip is one card
/// on Home, not the whole of it. Home never asks for location by itself;
/// until the app may use it, this is a button that asks.
class NearYou extends ConsumerWidget {
  const NearYou({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final p = theme.trip;
    final where = ref.watch(homeWhereProvider).valueOrNull;
    final entries = ref.watch(libraryEntriesProvider).valueOrNull;
    if (where == null || entries == null || !entries.any((e) => e.isSaved)) return const SizedBox.shrink();

    final header = Row(
      children: [
        Expanded(child: Text(l10n.homeNearYouTitle, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
        TextButton(onPressed: () => context.go('/library'), child: Text(l10n.navLibrary)),
      ],
    );

    if (!where.allowed) {
      return Column(
        key: const Key('homeNearYou'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          OutlinedButton.icon(
            onPressed: () => allowHomeLocation(ref),
            icon: Icon(Icons.near_me_outlined, color: p.tea),
            label: Text(l10n.homeNearShowPlaces),
          ),
        ],
      );
    }
    final at = where.at;
    if (at == null) {
      // Allowed, but no fix this time (no last known position, or GPS took
      // too long): say so and offer another try rather than vanishing.
      return Column(
        key: const Key('homeNearYou'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          Text(l10n.homeNearNoLocation,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => ref.invalidate(homeWhereProvider),
            icon: Icon(Icons.my_location, color: p.tea),
            label: Text(l10n.homeNearTryAgain),
          ),
        ],
      );
    }
    final near = nearbyPlaces(entries, at);

    return Column(
      key: const Key('homeNearYou'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        if (near.isEmpty)
          Text(l10n.homeNearEmpty,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))
        else
          for (final n in near)
            ListTile(
              key: ValueKey('homeNear:${n.entry.place.placeKey}'),
              contentPadding: EdgeInsets.zero,
              leading: SpotThumb(
                placeKey: n.entry.place.placeKey,
                size: 52,
                fallback: CircleAvatar(
                  radius: 26,
                  backgroundColor: p.wisteriaSoft,
                  child: Icon(Icons.place_outlined, color: p.wisteria),
                ),
              ),
              title: Text(placeDisplayName(n.entry.place, localeForContext(context)),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(
                [formatMeters(n.meters), ...n.entry.labelsOf('anime').take(1).map((l) => l.name)].join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: animeCameraSupported
                  ? IconButton(
                      tooltip: l10n.homeNearTakePhotoTooltip,
                      icon: const Icon(Icons.photo_camera_outlined),
                      onPressed: () => openAnimeCamera(context, ref, placeKey: n.entry.place.placeKey),
                    )
                  : null,
              onTap: () => context.push('/library/places/${Uri.encodeComponent(n.entry.place.placeKey)}'),
            ),
      ],
    );
  }
}
