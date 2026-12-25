import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../shared/theme/app_theme.dart';
import '../../auth/providers/auth_provider.dart';
import '../../library/widgets/place_page_parts.dart' show FrameImage;
import '../models/published_template.dart';
import '../providers/template_providers.dart';

NewReferenceImage _coverFrame(String code, String url) =>
    NewReferenceImage(id: 'tpl-cover:$code', remoteUrl: url, createdAt: DateTime(2026));

/// Community-published templates tab inside `/t` (`ExampleRoutesScreen`).
class CommunityTemplatesTab extends ConsumerStatefulWidget {
  const CommunityTemplatesTab({super.key});

  @override
  ConsumerState<CommunityTemplatesTab> createState() => _CommunityTemplatesTabState();
}

class _CommunityTemplatesTabState extends ConsumerState<CommunityTemplatesTab> {
  final _searchController = TextEditingController();
  String _query = '';
  TemplateSortOrder _sort = TemplateSortOrder.newest;
  bool _onlyMine = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openByCodeDialog() async {
    final code = await showDialog<String>(
      context: context,
      builder: (_) => const _OpenByCodeDialog(),
    );
    if (code != null && mounted) {
      context.push('/t/$code');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final user = ref.watch(authStateChangesProvider).valueOrNull;
    final showingMine = _onlyMine && user != null;
    final asyncList = showingMine
        ? ref.watch(myPublishedTemplatesProvider)
        : ref.watch(publishedTemplatesProvider);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('communitySearchInput'),
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: InputDecoration(
                        hintText: l10n.templateSearchHint,
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                              ),
                        isDense: true,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    key: const Key('openTemplateByCode'),
                    onPressed: _openByCodeDialog,
                    icon: const Icon(Icons.pin_outlined, size: 18),
                    label: Text(l10n.templateOpenByCode),
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  ChoiceChip(
                    key: const Key('templateSortNewest'),
                    label: Text(l10n.templateSortNewest),
                    selected: _sort == TemplateSortOrder.newest,
                    onSelected: (_) => setState(() => _sort = TemplateSortOrder.newest),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    key: const Key('templateSortMostCopied'),
                    label: Text(l10n.templateSortMostCopied),
                    selected: _sort == TemplateSortOrder.mostCopied,
                    onSelected: (_) => setState(() => _sort = TemplateSortOrder.mostCopied),
                  ),
                  if (user != null) ...[
                    const SizedBox(width: 8),
                    FilterChip(
                      key: const Key('templateFilterMine'),
                      label: Text(l10n.templateFilterMine),
                      selected: _onlyMine,
                      onSelected: (selected) => setState(() => _onlyMine = selected),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: asyncList.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.templateLoadFailed, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () {
                            if (showingMine) {
                              ref.invalidate(myPublishedTemplatesProvider);
                            } else {
                              ref.invalidate(publishedTemplatesProvider);
                            }
                          },
                          child: Text(l10n.routesRetry),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (templates) {
                  final items = filterAndSortTemplates(templates, query: _query, sort: _sort);
                  return RefreshIndicator(
                    onRefresh: () async {
                      if (showingMine) {
                        ref.invalidate(myPublishedTemplatesProvider);
                        await ref.read(myPublishedTemplatesProvider.future);
                      } else {
                        ref.invalidate(publishedTemplatesProvider);
                        await ref.read(publishedTemplatesProvider.future);
                      }
                    },
                    child: items.isEmpty
                        ? ListView(
                            padding: const EdgeInsets.all(32),
                            children: [
                              Center(
                                child: Text(
                                  templates.isEmpty ? l10n.templateCommunityEmpty : l10n.templateNoMatches,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium
                                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                ),
                              ),
                            ],
                          )
                        : ListView.separated(
                            key: const Key('communityTemplatesList'),
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                            itemCount: items.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final tpl = items[index];
                              return _TemplateCard(
                                template: tpl,
                                onTap: () => context.push('/t/${tpl.code}'),
                              );
                            },
                          ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OpenByCodeDialog extends StatefulWidget {
  const _OpenByCodeDialog();

  @override
  State<_OpenByCodeDialog> createState() => _OpenByCodeDialogState();
}

class _OpenByCodeDialogState extends State<_OpenByCodeDialog> {
  final _controller = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final normalized = normalizeTemplateCode(_controller.text);
    if (normalized == null) {
      setState(() => _errorText = context.l10n.templateInvalidCode);
    } else {
      Navigator.pop(context, normalized);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.templateOpenByCodeTitle),
      content: TextField(
        key: const Key('templateCodeInput'),
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.characters,
        decoration: InputDecoration(
          hintText: l10n.templateOpenByCodeHint,
          errorText: _errorText,
          border: const OutlineInputBorder(),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.commonCancel)),
        FilledButton(
          key: const Key('templateCodeOpenConfirm'),
          onPressed: _submit,
          child: Text(l10n.templateOpenPage),
        ),
      ],
    );
  }
}

class _TemplateCard extends StatelessWidget {
  final PublishedTemplate template;
  final VoidCallback onTap;

  const _TemplateCard({required this.template, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final p = theme.trip;
    final line = [
      if (template.anime.isNotEmpty) template.anime.join('、'),
      if (template.area != null && template.area!.isNotEmpty) template.area!,
    ].join(' · ');

    return Card(
      key: ValueKey('template:${template.code}'),
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 16 / 6,
              child: template.coverUrl == null
                  ? ColoredBox(
                      color: p.wisteriaSoft,
                      child: Icon(Icons.route_outlined, color: p.wisteria, size: 40),
                    )
                  : FrameImage(frame: _coverFrame(template.code, template.coverUrl!), cacheWidth: 900),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          template.title,
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (template.hidden) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            l10n.templateHiddenBadge,
                            style: theme.textTheme.labelSmall
                                ?.copyWith(color: theme.colorScheme.onErrorContainer),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (line.isNotEmpty)
                    Text(line,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.templateAuthorBy(template.authorName)} · ${template.code}',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${l10n.routeCounts(template.placeCount, template.frameCount)} · ${l10n.templateCopyCount(template.copyCount)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
