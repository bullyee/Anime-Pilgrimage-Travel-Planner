import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/database/database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/database_provider.dart';
import '../../../shared/map/app_map.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/up_button.dart';
import '../../auth/providers/auth_provider.dart';
import '../../library/widgets/place_page_parts.dart' show FrameImage;
import '../../routes/models/example_route.dart';
import '../../routes/services/example_route_service.dart';
import '../../routes/widgets/web_route_app_banner.dart';
import '../../trip/models/trip_places_view.dart' show dayPalette;
import '../../trip/providers/trip_providers.dart';
import '../models/published_template.dart';
import '../providers/template_providers.dart';

NewReferenceImage _templateFrame(String key, RouteFrame f) =>
    NewReferenceImage(id: 'tpl:$key', remoteUrl: f.image, episode: f.episode, note: f.shot?.note, createdAt: DateTime(2026));

/// Detail screen for a user-published template (`/t/<CODE>`).
class TemplateDetailScreen extends ConsumerStatefulWidget {
  final String code;

  const TemplateDetailScreen({super.key, required this.code});

  @override
  ConsumerState<TemplateDetailScreen> createState() => _TemplateDetailScreenState();
}

class _TemplateDetailScreenState extends ConsumerState<TemplateDetailScreen> {
  bool _copying = false;
  bool _unpublishing = false;
  String? _picked;
  final _placeKeys = <String, GlobalKey>{};

  GlobalKey _placeKey(String id) => _placeKeys.putIfAbsent(id, GlobalKey.new);

  void _pick(String id) {
    setState(() => _picked = id);
    final place = _placeKeys[id]?.currentContext;
    if (place != null) {
      Scrollable.ensureVisible(
        place,
        alignment: 0.1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _copy(PublishedTemplate tpl) async {
    setState(() => _copying = true);
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final user = ref.read(authStateChangesProvider).valueOrNull;
    try {
      final trip = await copyExampleRoute(
        db: ref.read(databaseProvider),
        repo: ref.read(tripRepositoryProvider),
        route: tpl.route,
        ownerId: ref.read(currentUserIdProvider),
      );
      if (user != null) {
        try {
          await ref.read(templateRepositoryProvider).incrementCopyCount(tpl.code);
          ref.invalidate(publishedTemplatesProvider);
          ref.invalidate(publishedTemplateProvider(tpl.code));
        } catch (_) {
          // Local trip copy already succeeded; keep going even if counter update fails.
        }
      }
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(l10n.routeCopied)));
      context.go('/trips/${trip.id}');
    } catch (e) {
      if (mounted) setState(() => _copying = false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.routeCopyFailed('$e'))));
    }
  }

  Future<void> _copyLink() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final link = templateShareLink(widget.code);
    try {
      await Clipboard.setData(ClipboardData(text: link));
    } catch (_) {
      if (mounted) messenger.showSnackBar(SnackBar(content: SelectableText(link)));
      return;
    }
    if (mounted) messenger.showSnackBar(SnackBar(content: Text(l10n.routeLinkCopied)));
  }

  Future<void> _unpublish(PublishedTemplate tpl) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.templateUnpublishConfirmTitle),
        content: Text(l10n.templateUnpublishConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l10n.commonCancel)),
          FilledButton(
            key: const Key('templateUnpublishConfirm'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.templateUnpublish),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _unpublishing = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(templateRepositoryProvider).unpublishTemplate(code: tpl.code);
      ref.invalidate(publishedTemplatesProvider);
      ref.invalidate(myPublishedTemplatesProvider);
      ref.invalidate(publishedTemplateProvider(tpl.code));
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(l10n.templateUnpublishedSnackbar)));
      context.go('/t?tab=community');
    } catch (e) {
      if (!mounted) return;
      setState(() => _unpublishing = false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.templateUnpublishFailed('$e'))));
    }
  }

  Future<void> _report(PublishedTemplate tpl) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final user = ref.read(authStateChangesProvider).valueOrNull;
    if (user == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.templateReportSignIn)));
      return;
    }

    final sent = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ReportTemplateDialog(
        onSubmit: (reason, note) => ref.read(templateRepositoryProvider).reportTemplate(
              code: tpl.code,
              reporterId: user.uid,
              reason: reason,
              note: note,
            ),
      ),
    );
    if (sent == true && mounted) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.templateReportSent)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tplAsync = ref.watch(publishedTemplateProvider(widget.code));
    final tpl = tplAsync.valueOrNull;
    final user = ref.watch(authStateChangesProvider).valueOrNull;
    final isAuthor = tpl != null && user != null && tpl.authorId == user.uid;

    return Scaffold(
      appBar: AppBar(
        leading: UpButton.ifAlone(context, fallback: '/t?tab=community'),
        title: Text(tpl?.title ?? l10n.routesTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            key: const Key('templateCopyLink'),
            tooltip: l10n.routeCopyLink,
            icon: const Icon(Icons.link),
            onPressed: _copyLink,
          ),
          if (tpl != null && isAuthor)
            IconButton(
              key: const Key('templateUnpublishAction'),
              tooltip: l10n.templateUnpublish,
              icon: _unpublishing
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.delete_outline),
              onPressed: _unpublishing ? null : () => _unpublish(tpl),
            ),
          if (tpl != null && !isAuthor)
            IconButton(
              key: const Key('templateReportAction'),
              tooltip: l10n.templateReport,
              icon: const Icon(Icons.flag_outlined),
              onPressed: () => _report(tpl),
            ),
        ],
      ),
      body: tplAsync.when(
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
                  onPressed: () => ref.invalidate(publishedTemplateProvider(widget.code)),
                  child: Text(l10n.routesRetry),
                ),
              ],
            ),
          ),
        ),
        data: (loaded) {
          if (loaded == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.routeNotFound, textAlign: TextAlign.center),
              ),
            );
          }
          return _body(context, loaded);
        },
      ),
      bottomNavigationBar: tpl == null
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: FilledButton.icon(
                key: const Key('templateCopy'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: _copying ? null : () => _copy(tpl),
                icon: _copying
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.content_copy_outlined),
                label: Text(_copying ? l10n.routeCopying : l10n.routeCopy),
              ),
            ),
    );
  }

  Widget _body(BuildContext context, PublishedTemplate tpl) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final palette = dayPalette(theme);
    final route = tpl.route;
    final groups = route.groups.where((g) => g.places.isNotEmpty).toList();
    final line = [
      if (tpl.anime.isNotEmpty) tpl.anime.join('、'),
      if (tpl.area != null && tpl.area!.isNotEmpty) tpl.area!,
    ].join(' · ');
    final pins = [
      for (var gi = 0; gi < groups.length; gi++)
        for (var pi = 0; pi < groups[gi].places.length; pi++)
          MapPin(
            id: 'g$gi-p$pi',
            point: LatLng(groups[gi].places[pi].lat, groups[gi].places[pi].lng),
            name: groups[gi].places[pi].name,
            color: palette[gi % palette.length],
            label: '${pi + 1}',
            selected: _picked == 'g$gi-p$pi',
          ),
    ];

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: SingleChildScrollView(
          key: const Key('templateDetail'),
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              WebRouteAppBanner(routeId: tpl.code),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (tpl.hidden)
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          l10n.templateHiddenNotice,
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onErrorContainer),
                        ),
                      ),
                    Text(tpl.title, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                    if (line.isNotEmpty)
                      Text(line,
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 4),
                    Text(
                      '${l10n.templateAuthorBy(tpl.authorName)} · ${tpl.code}',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${l10n.routeCounts(tpl.placeCount, tpl.frameCount)} · ${l10n.templateCopyCount(tpl.copyCount)}',
                      style: theme.textTheme.bodySmall,
                    ),
                    if (route.groups.any((g) => g.places.any((p) => p.frames.any((f) => f.image == null))))
                      Text(
                        l10n.routeSpotsNotCopied,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    if (tpl.description case final d?) ...[
                      const SizedBox(height: 10),
                      Text(d, style: theme.textTheme.bodyMedium),
                    ],
                  ],
                ),
              ),
              if (pins.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      height: 240,
                      child: AppMap(
                        key: const Key('templateMap'),
                        pins: pins,
                        fitKey: tpl.code,
                        onPinTap: (pin) => _pick(pin.id),
                      ),
                    ),
                  ),
                ),
              for (var gi = 0; gi < groups.length; gi++) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(color: palette[gi % palette.length], shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          groups[gi].title ?? l10n.placeDayN(gi + 1),
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        l10n.routePlaceCount(groups[gi].places.length),
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                for (var pi = 0; pi < groups[gi].places.length; pi++)
                  KeyedSubtree(
                    key: _placeKey('g$gi-p$pi'),
                    child: _TemplatePlaceTile(
                      keyId: 'g$gi-p$pi',
                      index: pi + 1,
                      place: groups[gi].places[pi],
                      color: palette[gi % palette.length],
                      picked: _picked == 'g$gi-p$pi',
                    ),
                  ),
              ],
              if (route.credits.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  child: Text(
                    [
                      for (final c in route.credits)
                        l10n.routeCredit(c.license == null ? c.name : '${c.name} (${c.license})'),
                    ].join('\n'),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportTemplateDialog extends StatefulWidget {
  final Future<void> Function(TemplateReportReason reason, String note) onSubmit;

  const _ReportTemplateDialog({required this.onSubmit});

  @override
  State<_ReportTemplateDialog> createState() => _ReportTemplateDialogState();
}

class _ReportTemplateDialogState extends State<_ReportTemplateDialog> {
  TemplateReportReason _selectedReason = TemplateReportReason.spam;
  final _noteController = TextEditingController();
  bool _submitting = false;
  String? _errorText;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  String _reasonLabel(AppLocalizations l10n, TemplateReportReason reason) => switch (reason) {
        TemplateReportReason.spam => l10n.templateReportReasonSpam,
        TemplateReportReason.inaccurate => l10n.templateReportReasonInaccurate,
        TemplateReportReason.copyright => l10n.templateReportReasonCopyright,
        TemplateReportReason.inappropriate => l10n.templateReportReasonInappropriate,
        TemplateReportReason.other => l10n.templateReportReasonOther,
      };

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _errorText = null;
    });
    try {
      await widget.onSubmit(_selectedReason, _noteController.text);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorText = context.l10n.templateReportFailed('$e');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.templateReportTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RadioGroup<TemplateReportReason>(
              groupValue: _selectedReason,
              onChanged: (value) {
                if (_submitting || value == null) return;
                setState(() => _selectedReason = value);
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final reason in TemplateReportReason.values)
                    RadioListTile<TemplateReportReason>(
                      value: reason,
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(_reasonLabel(l10n, reason)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('templateReportNoteInput'),
              controller: _noteController,
              enabled: !_submitting,
              maxLength: maxTemplateReportNoteLength,
              maxLines: 3,
              minLines: 2,
              decoration: InputDecoration(
                labelText: l10n.templateReportNoteLabel,
                border: const OutlineInputBorder(),
                counterText: '',
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 8),
              Text(_errorText!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.pop(context, false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          key: const Key('templateReportSubmit'),
          onPressed: _submitting ? null : _submit,
          child: Text(l10n.templateReportSubmit),
        ),
      ],
    );
  }
}

class _TemplatePlaceTile extends StatelessWidget {
  final String keyId;
  final int index;
  final RoutePlace place;
  final Color color;
  final bool picked;

  const _TemplatePlaceTile({
    required this.keyId,
    required this.index,
    required this.place,
    required this.color,
    this.picked = false,
  });

  static const _thumbWidth = 176.0;
  static const _thumbHeight = 99.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = theme.trip;
    final frames = [...place.pictured, ...place.frames.where((f) => f.image == null)];
    final captionStyle = theme.textTheme.bodySmall;
    final stripHeight = _thumbHeight +
        4 +
        MediaQuery.textScalerOf(context).scale(captionStyle?.fontSize ?? 12) * (captionStyle?.height ?? 1.4) +
        2;
    final scroll = ScrollConfiguration.of(context);

    return AnimatedContainer(
      key: ValueKey('templatePlace:$keyId'),
      duration: const Duration(milliseconds: 200),
      color: picked ? theme.colorScheme.secondaryContainer.withValues(alpha: 0.5) : Colors.transparent,
      padding: const EdgeInsets.fromLTRB(16, 6, 0, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 11,
                  backgroundColor: color,
                  child: Text('$index', style: theme.textTheme.labelSmall?.copyWith(color: Colors.white)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(place.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      if (place.about case final a?)
                        Text(a, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (frames.isNotEmpty) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: stripHeight,
              child: ScrollConfiguration(
                behavior: scroll.copyWith(dragDevices: {...scroll.dragDevices, PointerDeviceKind.mouse}),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(right: 16),
                  itemCount: frames.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final f = frames[i];
                    final caption = [
                      ?f.shot?.note,
                      if (f.episode != null) context.l10n.routeEpisode(f.episode!),
                    ].join(' · ');
                    return SizedBox(
                      width: _thumbWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox(
                              width: _thumbWidth,
                              height: _thumbHeight,
                              child: f.image == null
                                  ? ColoredBox(
                                      color: p.wisteriaSoft,
                                      child: Center(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.photo_camera_outlined, color: p.wisteria, size: 20),
                                            Text(
                                              context.l10n.routeNoPicture,
                                              style: theme.textTheme.labelSmall?.copyWith(color: p.wisteria),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  : FrameImage(frame: _templateFrame('$keyId-$i', f), cacheWidth: 400),
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (caption.isNotEmpty)
                            Text(caption, maxLines: 1, overflow: TextOverflow.ellipsis, style: captionStyle),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
