import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/database_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../library/widgets/place_page_parts.dart' show FrameImage;
import '../../planner/models/planner_view.dart';
import '../../routes/models/example_route.dart';
import '../../routes/services/example_route_service.dart';
import '../../trip/providers/trip_providers.dart';
import '../models/published_template.dart';
import '../providers/template_providers.dart';

/// Opens the modal sheet for publishing, updating, or unpublishing a trip
/// as a public route template.
Future<void> showPublishTemplateSheet(BuildContext context, Trip trip) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (_) => PublishTemplateSheet(trip: trip),
  );
}

class PublishTemplateSheet extends ConsumerStatefulWidget {
  final Trip trip;

  const PublishTemplateSheet({super.key, required this.trip});

  @override
  ConsumerState<PublishTemplateSheet> createState() => _PublishTemplateSheetState();
}

class _PublishTemplateSheetState extends ConsumerState<PublishTemplateSheet> {
  final _titleController = TextEditingController();
  final _areaController = TextEditingController();
  final _descController = TextEditingController();

  bool _loading = true;
  bool _busy = false;
  bool _initializedForUid = false;
  String? _loadedForUid;
  String? _error;

  ExampleRouteExport? _export;
  PublishedTemplate? _published;
  List<String> _coverCandidates = const [];
  String? _selectedCover;
  bool _justPublished = false;

  @override
  void dispose() {
    _titleController.dispose();
    _areaController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _loadForUser(User user) async {
    setState(() {
      _loading = true;
      _error = null;
      _loadedForUid = user.uid;
    });
    try {
      final db = ref.read(databaseProvider);
      final repo = ref.read(tripRepositoryProvider);
      final days = await repo.getDaysForTrip(widget.trip.id);
      final stops = await repo.getStopsForTrip(widget.trip.id);
      final items = await repo.getScheduleItemsForTrip(widget.trip.id);
      final view = buildPlannerView(trip: widget.trip, days: days, stops: stops, items: items);
      final stopIds = [for (final s in stops) s.id];
      final frames = stopIds.isEmpty
          ? const <NewReferenceImage>[]
          : await (db.select(db.newReferenceImages)..where((f) => f.stopId.isIn(stopIds))).get();
      final labels = await (db.select(db.labels)..where((l) => l.kind.equals('anime'))).get();
      final animeOfLabel = {for (final l in labels) l.id: l.name};
      final usedAnime = <String>{for (final f in frames) ?animeOfLabel[f.animeLabelId]};
      final export = exportExampleRoute(
        trip: widget.trip,
        view: view,
        frames: frames,
        animeOfLabel: animeOfLabel,
        anime: usedAnime.toList(),
      );

      final areaCounts = <String, int>{};
      for (final stop in stops) {
        final raw = stop.area?.trim();
        if (raw != null && raw.isNotEmpty) {
          areaCounts[raw] = (areaCounts[raw] ?? 0) + 1;
        }
      }
      String? topArea;
      var topCount = 0;
      areaCounts.forEach((area, count) {
        if (count > topCount) {
          topArea = area;
          topCount = count;
        }
      });

      final hash = templateSourceTripHash(user.uid, widget.trip.id);
      PublishedTemplate? existing;
      try {
        final mine = await ref.read(myPublishedTemplatesProvider.future);
        existing = mine.where((t) => t.sourceTripHash == hash).firstOrNull;
      } catch (_) {
        // Keep publishing usable even if checking prior template failed transiently.
      }

      if (!mounted) return;
      final candidates = templateCoverCandidates(export.route);
      final initialCover = (existing?.coverUrl != null && candidates.contains(existing!.coverUrl))
          ? existing.coverUrl
          : candidates.firstOrNull;
      _titleController.text = existing?.title ?? widget.trip.title;
      _areaController.text = existing?.area ?? topArea ?? '';
      _descController.text = existing?.description ?? widget.trip.description ?? '';
      setState(() {
        _export = export;
        _published = existing;
        _coverCandidates = candidates;
        _selectedCover = initialCover;
        _loading = false;
        _initializedForUid = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
        _initializedForUid = true;
      });
    }
  }

  Future<void> _signIn() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).signInWithGoogle();
    } catch (e) {
      if (mounted) {
        setState(() => _error = '$e');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copyText(String text, String message) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await Clipboard.setData(ClipboardData(text: text));
    } catch (_) {
      if (mounted) messenger.showSnackBar(SnackBar(content: SelectableText(text)));
      return;
    }
    if (mounted) messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _publishOrUpdate(User user) async {
    final l10n = context.l10n;
    final export = _export;
    if (export == null) return;
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _error = l10n.templateTitleRequired);
      return;
    }
    if (export.route.placeCount < 1) {
      setState(() => _error = l10n.templateEmptyTrip);
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    final rawArea = _areaController.text.trim();
    final rawDesc = _descController.text.trim();
    final updatedRoute = ExampleRoute(
      id: export.route.id,
      title: title,
      description: rawDesc.isEmpty ? null : rawDesc,
      anime: export.route.anime,
      area: rawArea.isEmpty ? null : rawArea,
      updated: export.route.updated,
      groups: export.route.groups,
      credits: const [RouteCredit.anitabi],
    );
    final authorName = (user.displayName?.trim().isNotEmpty ?? false)
        ? user.displayName!.trim()
        : l10n.templateAnonymousAuthor;
    final hash = templateSourceTripHash(user.uid, widget.trip.id);
    final repo = ref.read(templateRepositoryProvider);
    final existing = _published;

    try {
      final saved = existing == null
          ? await repo.publishTemplate(
              authorId: user.uid,
              authorName: authorName,
              sourceTripHash: hash,
              route: updatedRoute,
              area: rawArea.isEmpty ? null : rawArea,
              coverUrl: _selectedCover,
            )
          : await repo.republishTemplate(
              code: existing.code,
              authorId: user.uid,
              authorName: authorName,
              sourceTripHash: hash,
              route: updatedRoute,
              area: rawArea.isEmpty ? null : rawArea,
              coverUrl: _selectedCover,
              existing: existing,
            );
      ref.invalidate(publishedTemplatesProvider);
      ref.invalidate(myPublishedTemplatesProvider);
      ref.invalidate(publishedTemplateProvider(saved.code));
      if (!mounted) return;
      setState(() {
        _published = saved;
        _justPublished = true;
        _busy = false;
      });
      if (existing != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.templateUpdatedSnackbar)));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.templatePublishFailed('$e');
      });
    }
  }

  Future<void> _unpublish() async {
    final existing = _published;
    if (existing == null) return;
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.templateUnpublishConfirmTitle),
        content: Text(l10n.templateUnpublishConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l10n.commonCancel)),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.templateUnpublish),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(templateRepositoryProvider).unpublishTemplate(code: existing.code);
      ref.invalidate(publishedTemplatesProvider);
      ref.invalidate(myPublishedTemplatesProvider);
      ref.invalidate(publishedTemplateProvider(existing.code));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.templateUnpublishedSnackbar)));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.templateUnpublishFailed('$e');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final user = ref.watch(authStateChangesProvider).valueOrNull;

    if (user != null && (!_initializedForUid || _loadedForUid != user.uid)) {
      _initializedForUid = true;
      _loadedForUid = user.uid;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadForUser(user);
      });
    }

    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: user == null
            ? _buildSignedOut(theme, l10n)
            : _loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : _justPublished && _published != null
                    ? _buildSuccess(theme, l10n, _published!)
                    : _buildForm(theme, l10n, user),
      ),
    );
  }

  Widget _buildSignedOut(ThemeData theme, AppLocalizations l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.templatePublishTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Text(l10n.templateSignInRequired, style: theme.textTheme.bodyMedium),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
        ],
        const SizedBox(height: 20),
        FilledButton.icon(
          key: const Key('templateSignInButton'),
          onPressed: _busy ? null : _signIn,
          icon: _busy
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.login),
          label: Text(l10n.templateSignInButton),
        ),
      ],
    );
  }

  Widget _buildSuccess(ThemeData theme, AppLocalizations l10n, PublishedTemplate tpl) {
    final link = templateShareLink(tpl.code);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.check_circle, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(l10n.templatePublishedHeading,
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(l10n.templatePublishedMessage, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 16),
        _ShareCodeCard(
          code: tpl.code,
          link: link,
          onCopyCode: () => _copyText(tpl.code, l10n.templateCodeCopied),
          onCopyLink: () => _copyText(link, l10n.routeLinkCopied),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const Key('templateOpenPublished'),
          onPressed: () {
            final router = GoRouter.of(context);
            Navigator.pop(context);
            router.push('/t/${tpl.code}');
          },
          icon: const Icon(Icons.open_in_new),
          label: Text(l10n.templateOpenPage),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => setState(() => _justPublished = false),
          child: Text(l10n.templateRepublishTitle),
        ),
      ],
    );
  }

  Widget _buildForm(ThemeData theme, AppLocalizations l10n, User user) {
    final export = _export;
    final existing = _published;
    final displayName = (user.displayName?.trim().isNotEmpty ?? false)
        ? user.displayName!.trim()
        : l10n.templateAnonymousAuthor;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          existing == null ? l10n.templatePublishTitle : l10n.templateRepublishTitle,
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.templateAuthorBy(displayName),
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        if (existing != null) ...[
          const SizedBox(height: 12),
          _ShareCodeCard(
            code: existing.code,
            link: templateShareLink(existing.code),
            onCopyCode: () => _copyText(existing.code, l10n.templateCodeCopied),
            onCopyLink: () => _copyText(templateShareLink(existing.code), l10n.routeLinkCopied),
          ),
          if (existing.hidden) ...[
            const SizedBox(height: 8),
            Text(
              l10n.templateHiddenNotice,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
            ),
          ],
        ],
        const SizedBox(height: 14),
        TextField(
          key: const Key('templateTitleInput'),
          controller: _titleController,
          maxLength: maxRouteTitleLength,
          enabled: !_busy,
          decoration: InputDecoration(
            labelText: l10n.templateTitleLabel,
            border: const OutlineInputBorder(),
            counterText: '',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('templateAreaInput'),
          controller: _areaController,
          maxLength: maxTemplateAreaLength,
          enabled: !_busy,
          decoration: InputDecoration(
            labelText: l10n.templateAreaLabel,
            hintText: l10n.templateAreaHint,
            border: const OutlineInputBorder(),
            counterText: '',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('templateDescInput'),
          controller: _descController,
          maxLength: maxRouteDescriptionLength,
          maxLines: 3,
          minLines: 2,
          enabled: !_busy,
          decoration: InputDecoration(
            labelText: l10n.templateDescriptionLabel,
            hintText: l10n.templateDescriptionHint,
            border: const OutlineInputBorder(),
            counterText: '',
          ),
        ),
        if (_coverCandidates.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            l10n.templateCoverLabel,
            style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 76,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _coverCandidates.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final url = _coverCandidates[index];
                final selected = url == _selectedCover;
                return InkWell(
                  key: ValueKey('templateCoverChoice:$index'),
                  borderRadius: BorderRadius.circular(8),
                  onTap: _busy ? null : () => setState(() => _selectedCover = url),
                  child: Container(
                    width: 120,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selected ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
                        width: selected ? 2.5 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        FrameImage(
                          frame: NewReferenceImage(
                            id: 'tpl-pick:$index',
                            remoteUrl: url,
                            createdAt: DateTime(2026),
                          ),
                          cacheWidth: 320,
                        ),
                        if (selected)
                          Positioned(
                            right: 4,
                            top: 4,
                            child: CircleAvatar(
                              radius: 10,
                              backgroundColor: theme.colorScheme.primary,
                              child: Icon(Icons.check, size: 13, color: theme.colorScheme.onPrimary),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
        if (export != null) ...[
          const SizedBox(height: 12),
          Text(
            l10n.routeCounts(export.route.placeCount, export.route.frameCount),
            style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (export.framesWithoutPicture > 0 || export.skippedFrames > 0)
            Text(
              l10n.templateSkippedSummary(export.framesWithoutPicture, export.skippedFrames),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          if (export.route.groups.isNotEmpty) ...[
            const SizedBox(height: 8),
            _RoutePreviewBox(route: export.route),
          ],
        ],
        const SizedBox(height: 10),
        Text(
          '${l10n.templatePrivacyNote}\n${l10n.templateCreditNote}',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const Key('templatePublishSubmit'),
          onPressed: _busy || export == null ? null : () => _publishOrUpdate(user),
          icon: _busy
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : Icon(existing == null ? Icons.publish : Icons.update),
          label: Text(
            _busy
                ? (existing == null ? l10n.templatePublishing : l10n.templateUpdating)
                : (existing == null ? l10n.templatePublishButton : l10n.templateRepublishButton),
          ),
        ),
        if (existing != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy
                      ? null
                      : () {
                          final router = GoRouter.of(context);
                          Navigator.pop(context);
                          router.push('/t/${existing.code}');
                        },
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: Text(l10n.templateOpenPage),
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                key: const Key('templateUnpublishButton'),
                style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
                onPressed: _busy ? null : _unpublish,
                icon: const Icon(Icons.delete_outline, size: 18),
                label: Text(l10n.templateUnpublish),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _RoutePreviewBox extends StatelessWidget {
  final ExampleRoute route;

  const _RoutePreviewBox({required this.route});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final entries = <String>[];
    var totalPlaces = 0;
    for (var gi = 0; gi < route.groups.length; gi++) {
      final group = route.groups[gi];
      final groupTitle = group.title ?? l10n.placeDayN(gi + 1);
      for (final place in group.places) {
        totalPlaces++;
        if (entries.length < 6) {
          entries.add('$groupTitle · ${place.name}');
        }
      }
    }
    final remaining = totalPlaces - entries.length;
    return Container(
      key: const Key('templateRoutePreview'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.templatePreviewHeading,
            style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          for (final line in entries)
            Text(
              '• $line',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          if (remaining > 0)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                l10n.templatePreviewMore(remaining),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }
}

class _ShareCodeCard extends StatelessWidget {
  final String code;
  final String link;
  final VoidCallback onCopyCode;
  final VoidCallback onCopyLink;

  const _ShareCodeCard({
    required this.code,
    required this.link,
    required this.onCopyCode,
    required this.onCopyLink,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.templateShareCodeLabel,
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: SelectableText(
                  code,
                  key: const Key('templatePublishedCode'),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.5,
                  ),
                ),
              ),
              IconButton(
                key: const Key('templateCopyCodeButton'),
                tooltip: l10n.templateCopyCode,
                icon: const Icon(Icons.copy),
                onPressed: onCopyCode,
              ),
              IconButton(
                key: const Key('templateCopyLinkButton'),
                tooltip: l10n.routeCopyLink,
                icon: const Icon(Icons.link),
                onPressed: onCopyLink,
              ),
            ],
          ),
          SelectableText(
            link,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
