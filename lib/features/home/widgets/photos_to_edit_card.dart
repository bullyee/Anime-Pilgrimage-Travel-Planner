import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../shared/theme/app_theme.dart';
import '../../camera/providers/shooting_core_providers.dart';

/// Home's row for the photos kept on the spot and not edited yet, under the
/// top card; it opens the Photos to edit list. Nothing shows while there are
/// none.
class PhotosToEditCard extends ConsumerWidget {
  const PhotosToEditCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(photosToEditStreamProvider).valueOrNull?.length ?? 0;
    if (count == 0) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final p = theme.trip;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        key: const Key('homePhotosToEdit'),
        elevation: 0,
        margin: EdgeInsets.zero,
        color: p.vermilionSoft,
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: Icon(Icons.auto_fix_high_outlined, color: p.vermilion),
          title: Text(
            l10n.homePhotosToEditCount(count),
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(l10n.homePhotosToEditSubtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.go('/photos?filter=edit'),
        ),
      ),
    );
  }
}
