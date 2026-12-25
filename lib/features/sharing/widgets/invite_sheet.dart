import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/database/database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../shared/theme/app_theme.dart';
import '../../auth/providers/auth_provider.dart';
import '../invite_links.dart';
import '../models/trip_invite.dart';
import '../models/trip_member.dart';
import '../providers/group_sharing_providers.dart';
import '../sharing_text.dart';

/// Opens the invite sheet for [trip]: choose what invitees can do, then share
/// the invite as a code, a QR code or a link. With [invite], it opens at that
/// invite.
Future<void> showInviteSheet(BuildContext context, Trip trip, {TripInvite? invite}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => InviteSheet(trip: trip, invite: invite),
  );
}

class InviteSheet extends ConsumerStatefulWidget {
  final Trip trip;
  final TripInvite? invite;

  const InviteSheet({super.key, required this.trip, this.invite});

  @override
  ConsumerState<InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends ConsumerState<InviteSheet> {
  TripMemberRole _role = TripMemberRole.editor;
  late TripInvite? _invite = widget.invite;
  bool _busy = false;
  String? _error;

  /// What was just copied, "code" or "link", so its button shows a tick.
  String? _copied;

  @override
  Widget build(BuildContext context) {
    final signedIn = ref.watch(currentUserIdProvider) != guestUserId;
    final invite = _invite;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: !signedIn
              ? _signIn(context)
              : invite == null
                  ? _choose(context)
                  : _ready(context, invite),
        ),
      ),
    );
  }

  Widget _choose(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.inviteSheetTitle(widget.trip.title), style: theme.textTheme.titleLarge),
        const SizedBox(height: 16),
        Text(l10n.inviteSheetRolePrompt, style: theme.textTheme.titleSmall),
        RadioGroup<TripMemberRole>(
          groupValue: _role,
          onChanged: (role) {
            if (role != null && !_busy) setState(() => _role = role);
          },
          child: Column(
            children: [
              RadioListTile<TripMemberRole>(
                value: TripMemberRole.editor,
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.inviteSheetRoleEdit),
                subtitle: Text(l10n.inviteSheetRoleEditSubtitle),
              ),
              RadioListTile<TripMemberRole>(
                value: TripMemberRole.viewer,
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.inviteSheetRoleViewOnly),
                subtitle: Text(l10n.inviteSheetRoleViewOnlySubtitle),
              ),
            ],
          ),
        ),
        if (widget.trip.sharing != 'group') ...[
          const SizedBox(height: 8),
          _Note(
            icon: Icons.cloud_upload_outlined,
            text: l10n.inviteSheetFirstInviteNote,
          ),
        ],
        ..._errorLine(context),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _busy ? null : _create,
          child: _busy
              ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(l10n.inviteSheetCreateButton),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.inviteSheetExpiryHint,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _ready(BuildContext context, TripInvite invite) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final muted = theme.colorScheme.onSurfaceVariant;
    final link = inviteLink(invite.token);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.inviteSheetTitle(widget.trip.title), style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Chip(
              icon: invite.role == TripMemberRole.viewer ? Icons.visibility_outlined : Icons.edit_outlined,
              text: roleLabel(invite.role, l10n: l10n),
            ),
            _Chip(icon: Icons.schedule, text: l10n.inviteSheetWorksUntil(formatSharingMonthDay(invite.expiresAt, l10n))),
          ],
        ),
        const SizedBox(height: 20),
        Text(l10n.inviteSheetCodeLabel, style: theme.textTheme.labelLarge?.copyWith(color: muted)),
        Row(
          children: [
            Expanded(
              child: SelectableText(
                formatShortCode(invite.shortCode),
                style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 4),
              ),
            ),
            IconButton(
              tooltip: l10n.inviteSheetCopyCodeTooltip,
              icon: Icon(_copied == 'code' ? Icons.check : Icons.copy),
              onPressed: () => _copy('code', invite.shortCode),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Center(
          // Dark on white in either theme, so any camera can read it.
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: QrImageView(
              data: link,
              size: 200,
              padding: EdgeInsets.zero,
              backgroundColor: Colors.white,
              semanticsLabel: l10n.inviteSheetQrSemantics,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.inviteSheetQrHint,
          style: theme.textTheme.bodySmall?.copyWith(color: muted),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Text(
                link.replaceFirst('https://', ''),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ),
            IconButton(
              tooltip: l10n.inviteSheetCopyLinkTooltip,
              icon: Icon(_copied == 'link' ? Icons.check : Icons.link),
              onPressed: () => _copy('link', link),
            ),
          ],
        ),
        ..._errorLine(context),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => _share(invite),
          icon: const Icon(Icons.share),
          label: Text(l10n.inviteSheetShareButton),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: _busy ? null : () => _stop(invite),
          style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
          child: Text(l10n.inviteSheetStopButton),
        ),
      ],
    );
  }

  Widget _signIn(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.inviteSheetSignInTitle, style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(
          l10n.inviteSheetSignInBody,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        ..._errorLine(context),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: _signInNow,
          icon: const Icon(Icons.login),
          label: Text(l10n.authSignInWithGoogle),
        ),
      ],
    );
  }

  List<Widget> _errorLine(BuildContext context) {
    final error = _error;
    if (error == null) return const [];
    final theme = Theme.of(context);
    return [
      const SizedBox(height: 12),
      Text(error, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error)),
    ];
  }

  Future<void> _create() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final service = ref.read(groupSharingServiceProvider);
    final profile = ref.read(sharingProfileProvider);
    try {
      if (widget.trip.ownerId == guestUserId) {
        // Made before signing in: it becomes this account's before it's shared.
        await service.claimGuestTrips(service.currentUserId);
      }
      final invite = await service
          .createInvite(
            tripId: widget.trip.id,
            role: _role,
            inviterName: profile.name,
            inviterAvatarUrl: profile.avatarUrl,
          )
          .timeout(sharingTimeout);
      if (!mounted) return;
      setState(() {
        _invite = invite;
        _busy = false;
      });
    } catch (e) {
      if (!mounted) return;
      final l10n = context.l10n;
      setState(() {
        _busy = false;
        _error = sharingErrorText(e, l10n.sharingActionCreateInvite, l10n: l10n);
      });
    }
  }

  Future<void> _stop(TripInvite invite) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(groupSharingServiceProvider).revokeInvite(invite.token).timeout(sharingTimeout);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      final l10n = context.l10n;
      setState(() {
        _busy = false;
        _error = sharingErrorText(e, l10n.sharingActionStopInvite, l10n: l10n);
      });
    }
  }

  Future<void> _copy(String what, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) setState(() => _copied = what);
  }

  Future<void> _share(TripInvite invite) async {
    final l10n = context.l10n;
    // Where the share sheet points from on an iPad.
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(ShareParams(
      text: inviteShareText(invite, l10n: l10n),
      subject: l10n.inviteSheetShareSubject(widget.trip.title),
      sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
    ));
  }

  /// Signing in keeps this sheet open, which then offers the invite.
  Future<void> _signInNow() async {
    try {
      await ref.read(authControllerProvider.notifier).signInWithGoogle();
    } catch (e) {
      if (mounted) setState(() => _error = context.l10n.settingsSignInFailed(e.toString()));
    }
  }
}

/// A tinted note, like the one about what a first invite sends to the cloud.
class _Note extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Note({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = theme.trip;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: p.wisteriaSoft, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: p.wisteria),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface))),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Chip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = theme.trip;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: p.teaSoft, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: p.tea),
          const SizedBox(width: 6),
          Text(text, style: theme.textTheme.labelLarge?.copyWith(color: p.tea)),
        ],
      ),
    );
  }
}
