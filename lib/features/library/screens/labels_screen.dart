import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/app_result.dart';
import '../controllers/library_controller.dart';
import '../models/library_entry.dart';
import '../providers/library_providers.dart';
import '../providers/place_providers.dart';
import '../../../shared/widgets/name_dialog.dart';
import '../widgets/label_widgets.dart';

/// The labels places are grouped by, one tab per kind: create, rename, merge
/// and delete them.
class LabelsScreen extends ConsumerWidget {
  const LabelsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return DefaultTabController(
      length: labelKinds.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.labelsTitle),
          actions: [
            PopupMenuButton<String>(
              tooltip: l10n.libraryMoreTooltip,
              onSelected: (_) async {
                final result = await ref.read(libraryControllerProvider.notifier).deleteUnusedLabels();
                if (!context.mounted) return;
                final msgL10n = context.l10n;
                _report(
                  context,
                  result,
                  ok: switch (result) {
                    Success(value: 0) => msgL10n.labelsAllInUse,
                    Success(:final value) => msgL10n.labelsDeletedUnused(value),
                    Failure() => null,
                  },
                );
              },
              itemBuilder: (ctx) => [
                PopupMenuItem(value: 'unused', child: Text(ctx.l10n.labelsDeleteUnusedMenu)),
              ],
            ),
          ],
          bottom: TabBar(tabs: [for (final kind in labelKinds) Tab(text: labelKindTitle(kind, l10n: l10n))]),
        ),
        body: TabBarView(children: [for (final kind in labelKinds) _LabelList(kind: kind)]),
        floatingActionButton: Builder(
          builder: (context) => FloatingActionButton.extended(
            onPressed: () => _create(context, ref, labelKinds[DefaultTabController.of(context).index]),
            icon: const Icon(Icons.add),
            label: Text(l10n.labelsNewButton),
          ),
        ),
      ),
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref, String kind) async {
    final l10n = context.l10n;
    final title = switch (kind) {
      'anime' => l10n.labelsNewAnimeTitle,
      'tag' => l10n.labelsNewTagTitle,
      _ => l10n.labelsNewRegionTitle,
    };
    final name = await askName(context, title: title, action: l10n.placesCreate);
    if (name == null || !context.mounted) return;
    final result = await ref.read(libraryControllerProvider.notifier).createLabel(kind: kind, name: name);
    if (!context.mounted) return;
    _report(context, result, ok: context.l10n.labelsCreated(name));
  }
}

void _report(BuildContext context, AppResult<dynamic> result, {String? ok}) {
  final messenger = ScaffoldMessenger.of(context);
  switch (result) {
    case Failure(:final error):
      messenger.showSnackBar(SnackBar(content: Text(error)));
    case Success():
      if (ok != null) messenger.showSnackBar(SnackBar(content: Text(ok)));
  }
}

class _LabelList extends ConsumerWidget {
  final String kind;

  const _LabelList({required this.kind});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final labelsAsync = ref.watch(labelsListProvider(kind));
    final counts = ref.watch(labelPlaceCountsProvider);
    final (background, foreground) = labelColors(theme, kind);

    return labelsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(l10n.labelsLoadFailed(e.toString()))),
      data: (labels) {
        if (labels.isEmpty) {
          final emptyText = switch (kind) {
            'anime' => l10n.labelsEmptyAnime,
            'tag' => l10n.labelsEmptyTags,
            _ => l10n.labelsEmptyRegions,
          };
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                emptyText,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          );
        }
        final sorted = [...labels]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        return ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            for (final l in sorted)
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: background,
                  foregroundColor: foreground,
                  child: Icon(labelKindIcon(kind), size: 20),
                ),
                title: Text(l.name),
                subtitle: Text(l10n.libraryPlaceCount(counts[l.id] ?? 0)),
                trailing: PopupMenuButton<String>(
                  tooltip: l10n.labelsOptionsTooltip,
                  onSelected: (action) => switch (action) {
                    'rename' => _rename(context, ref, l),
                    'merge' => _merge(context, ref, l, sorted),
                    _ => _delete(context, ref, l, counts[l.id] ?? 0),
                  },
                  itemBuilder: (ctx) => [
                    PopupMenuItem(value: 'rename', child: Text(ctx.l10n.placesRename)),
                    PopupMenuItem(value: 'merge', enabled: sorted.length > 1, child: Text(ctx.l10n.labelsMergeIntoMenu)),
                    PopupMenuItem(value: 'delete', child: Text(ctx.l10n.commonDelete)),
                  ],
                ),
                onTap: () => _rename(context, ref, l),
              ),
          ],
        );
      },
    );
  }

  Future<void> _rename(BuildContext context, WidgetRef ref, Label label) async {
    final l10n = context.l10n;
    final name = await askName(context, title: l10n.labelsRenameTitle, action: l10n.placesRename, initial: label.name);
    if (name == null || name == label.name || !context.mounted) return;
    final result = await ref.read(libraryControllerProvider.notifier).renameLabel(label.id, name);
    if (!context.mounted) return;
    final msgL10n = context.l10n;
    switch (result) {
      case Success(:final value) when value.id != label.id:
        _report(context, result, ok: msgL10n.labelsRenameMerged(value.name));
      case _:
        _report(context, result, ok: msgL10n.labelsRenamed(name));
    }
  }

  Future<void> _merge(BuildContext context, WidgetRef ref, Label source, List<Label> all) async {
    final target = await showModalBottomSheet<Label>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
          child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(context.l10n.labelsMergeSheetTitle(source.name), style: Theme.of(context).textTheme.titleLarge),
              ),
              for (final l in all)
                if (l.id != source.id)
                  ListTile(
                    leading: Icon(labelKindIcon(l.kind)),
                    title: Text(l.name),
                    onTap: () => Navigator.pop(context, l),
                  ),
            ],
          ),
        ),
      ),
    );
    if (target == null || !context.mounted) return;
    final result = await ref.read(libraryControllerProvider.notifier).mergeLabels(source: source, target: target);
    if (!context.mounted) return;
    _report(context, result, ok: context.l10n.labelsMerged(source.name, target.name));
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Label label, int places) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = context.l10n;
        return AlertDialog(
          title: Text(l10n.labelsDeleteTitle(label.name)),
          content: Text(
            places == 0 ? l10n.labelsDeleteBodyUnused : l10n.labelsDeleteBodyUsed(l10n.libraryPlaceCount(places)),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.commonCancel)),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.commonDelete)),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) return;
    final result = await ref.read(libraryControllerProvider.notifier).deleteLabel(label.id);
    if (!context.mounted) return;
    _report(context, result, ok: context.l10n.labelsDeleted(label.name));
  }
}
