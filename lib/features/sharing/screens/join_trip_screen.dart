import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/schedule_logic.dart';
import '../../../shared/theme/app_theme.dart';
import '../../auth/providers/auth_provider.dart';
import '../../trip/providers/trip_providers.dart';
import '../../trip/widgets/trip_card.dart';
import '../controllers/join_trip_controller.dart';
import '../invite_links.dart';
import '../models/trip_invite.dart';
import '../models/trip_member.dart';
import '../providers/group_sharing_providers.dart';
import '../sharing_text.dart';
import '../web_join_help.dart';
import '../widgets/web_join_help.dart';
import '../widgets/member_avatar.dart';

/// How long a joined trip's days and stops may take to come down before the
/// screen says they'll show up in My Trips instead.
const joinedTripWait = Duration(seconds: 20);

/// Joining a trip: enter a code or paste a link, see whose trip it is and
/// what joining means, then join. An invite link opens it at the preview,
/// with [invite] set to the link's token or code.
class JoinTripScreen extends ConsumerStatefulWidget {
  final String? invite;

  const JoinTripScreen({super.key, this.invite});

  @override
  ConsumerState<JoinTripScreen> createState() => _JoinTripScreenState();
}

class _JoinTripScreenState extends ConsumerState<JoinTripScreen> {
  final _code = TextEditingController();

  /// Opened from a link, until "Enter another code".
  late bool _fromLink = widget.invite != null;

  /// The trip just joined, while its days and stops come down.
  String? _joinedTripId;
  bool _slow = false;
  bool _opened = false;
  bool _signingIn = false;
  Timer? _slowTimer;

  JoinTripController get _controller => ref.read(joinTripControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    final invite = widget.invite;
    if (invite != null) {
      // After the first build, which mustn't change a provider.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _controller.updateCode(invite);
      });
    }
  }

  @override
  void didUpdateWidget(covariant JoinTripScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.invite != oldWidget.invite) {
      _slowTimer?.cancel();
      _joinedTripId = null;
      _slow = false;
      _opened = false;
      _fromLink = widget.invite != null;
      final invite = widget.invite;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (invite != null) {
          _controller.updateCode(invite);
        } else {
          _controller.reset();
          _code.clear();
        }
      });
    }
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(joinTripControllerProvider);
    final invite = state.invite;
    final signedIn = ref.watch(currentUserIdProvider) != guestUserId;
    final tripId = _joinedTripId ?? invite?.tripId;
    final localTrip = tripId == null ? null : ref.watch(tripDetailProvider(tripId)).valueOrNull;
    // A shared trip stays on the device after signing out (or when another account
    // used the device), so being here only counts if this signed-in account is
    // actually an active member of it (`myTripRoleProvider != null`).
    final tripHere = signedIn && localTrip != null && localTrip.deletedAt == null && localTrip.sharing == 'group';
    final shouldCheckMember = _joinedTripId == null && tripHere && tripId != null;
    final membersAsync = shouldCheckMember ? ref.watch(tripMembersProvider(tripId)) : null;
    final myRole = shouldCheckMember ? ref.watch(myTripRoleProvider(tripId)) : null;
    final alreadyIn = myRole != null;
    final checkingMembership =
        membersAsync != null && !alreadyIn && membersAsync.isLoading && !membersAsync.hasValue;

    if (_joinedTripId != null && tripHere && !_opened) {
      _opened = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openTrip(_joinedTripId!);
      });
    }

    final entering = !_fromLink && _joinedTripId == null && !state.isJoining && invite == null &&
        state.problem != JoinTripProblem.offline;
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(entering ? l10n.joinTripTitle : l10n.joinTripInviteTitle)),
      body: entering
          ? _entry(context, state)
          : _invite(
              context,
              state,
              signedIn: signedIn,
              tripHere: alreadyIn,
              checkingMembership: checkingMembership,
            ),
    );
  }

  /// Everything but the code screen: the preview, joining, and why an invite
  /// can't be used.
  Widget _invite(
    BuildContext context,
    JoinTripState state, {
    required bool signedIn,
    required bool tripHere,
    required bool checkingMembership,
  }) {
    final invite = state.invite;
    final p = Theme.of(context).trip;
    final l10n = context.l10n;
    final title = invite?.tripTitle ?? l10n.joinTripFallbackTrip;
    final inviter = invite?.inviterName ?? l10n.joinTripFallbackInviter;
    final another = TextButton(onPressed: _another, child: Text(l10n.joinTripEnterAnotherCode));

    if (_joinedTripId != null) {
      if (!_slow) {
        return _StateView.busy(title: l10n.joinTripJoiningTitle(title), text: l10n.joinTripJoiningSubtitle);
      }
      return _StateView(
        icon: Icons.check_circle_outline,
        color: p.tea,
        background: p.teaSoft,
        title: l10n.joinTripJoinedTitle(title),
        text: l10n.joinTripJoinedSlowSubtitle,
        action: FilledButton(onPressed: () => context.go('/trips'), child: Text(l10n.joinTripGoToMyTrips)),
      );
    }
    if (state.isJoining) {
      return _StateView.busy(title: l10n.joinTripJoiningTitle(title), text: l10n.joinTripJoiningSubtitle);
    }
    if (state.isLoading || state.code.isEmpty) {
      return _StateView.busy(title: l10n.joinTripFinding, text: '');
    }
    if (state.problem == JoinTripProblem.offline) {
      return _StateView(
        icon: Icons.cloud_off_outlined,
        color: p.wisteria,
        background: p.wisteriaSoft,
        title: l10n.joinTripOfflineTitle,
        text: l10n.joinTripOfflineBody,
        action: FilledButton(
          onPressed: invite != null && invite.isValid ? _join : () => _controller.fetchPreview(),
          child: Text(l10n.sharingTryAgain),
        ),
      );
    }
    if (invite != null && checkingMembership) {
      return _StateView.busy(title: l10n.joinTripCheckingMembership, text: '');
    }
    if (invite != null && tripHere) {
      return _StateView(
        icon: Icons.check_circle_outline,
        color: p.tea,
        background: p.teaSoft,
        title: l10n.joinTripAlreadyInTitle,
        text: l10n.joinTripAlreadyInBody(title),
        action: FilledButton(onPressed: () => _openTrip(invite.tripId), child: Text(l10n.joinTripOpenTrip)),
      );
    }
    switch (state.problem) {
      case JoinTripProblem.expired:
        return _StateView(
          icon: Icons.timer_off_outlined,
          color: p.vermilion,
          background: p.vermilionSoft,
          title: l10n.joinTripExpiredTitle,
          text: l10n.joinTripExpiredBody(inviter),
          action: another,
        );
      case JoinTripProblem.stopped:
        return _StateView(
          icon: Icons.link_off,
          color: p.vermilion,
          background: p.vermilionSoft,
          title: l10n.joinTripStoppedTitle,
          text: l10n.joinTripStoppedBody(inviter),
          action: another,
        );
      case JoinTripProblem.notFound:
        return _StateView(
          icon: Icons.search_off,
          color: p.vermilion,
          background: p.vermilionSoft,
          title: l10n.joinTripNotFoundTitle,
          text: l10n.joinTripNotFoundBody,
          action: TextButton(onPressed: _another, child: Text(l10n.joinTripEnterCode)),
        );
      case JoinTripProblem.failed:
        final errorDetail = state.errorMessage;
        return _StateView(
          icon: Icons.error_outline,
          color: p.vermilion,
          background: p.vermilionSoft,
          title: invite == null ? l10n.joinTripLoadFailedTitle : l10n.joinTripJoinFailedTitle,
          text: errorDetail != null && errorDetail.isNotEmpty
              ? '${l10n.joinTripLoadErrorBody}\n\n$errorDetail'
              : l10n.joinTripLoadErrorBody,
          action: FilledButton(
            onPressed: invite != null && invite.isValid ? _join : () => _controller.fetchPreview(),
            child: Text(l10n.sharingTryAgain),
          ),
        );
      case JoinTripProblem.offline:
      case null:
        break;
    }
    if (invite == null) return _StateView.busy(title: l10n.joinTripFinding, text: '');
    final browser = ref.watch(webJoinBrowserProvider);
    final help = browser != null && WebJoinHelp.shows(browser, signedIn: signedIn)
        ? WebJoinHelp(browser: browser, token: invite.token, signedIn: signedIn)
        : null;
    if (!signedIn) {
      return _StateView(
        lead: help,
        icon: Icons.account_circle_outlined,
        color: p.wisteria,
        background: p.wisteriaSoft,
        title: l10n.joinTripSignInTitle(title),
        text: l10n.joinTripSignInBody,
        action: FilledButton.icon(
          onPressed: _signingIn ? null : _signIn,
          icon: _signingIn
              ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.login),
          label: Text(_signingIn ? l10n.joinTripSigningIn : l10n.authSignInWithGoogle),
        ),
      );
    }
    return _preview(context, invite, help: help);
  }

  Widget _entry(BuildContext context, JoinTripState state) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final muted = theme.colorScheme.onSurfaceVariant;
    final error = switch (state.problem) {
      JoinTripProblem.notFound => l10n.joinTripCodeNotFoundError,
      JoinTripProblem.failed => l10n.joinTripLookupFailedError,
      _ => null,
    };
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            if (state.isLoading) const LinearProgressIndicator() else const SizedBox(height: 4),
            const SizedBox(height: 12),
            Text(l10n.joinTripEnterCodePrompt, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 20),
            TextField(
              controller: _code,
              autofocus: true,
              autocorrect: false,
              enableSuggestions: false,
              textCapitalization: TextCapitalization.characters,
              maxLength: 6,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[A-HJ-NP-Za-hj-np-z2-9]')),
                const _UpperCase(),
              ],
              style: theme.textTheme.headlineSmall?.copyWith(letterSpacing: 6, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                labelText: l10n.joinTripCodeLabel,
                helperText: l10n.joinTripCodeHelper,
                helperMaxLines: 3,
                errorText: error,
                errorMaxLines: 3,
                counterText: '',
                border: const OutlineInputBorder(),
              ),
              onChanged: (text) => _controller.updateCode(text),
              onSubmitted: (_) => _find(),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: isShortCode(state.code) && !state.isLoading ? _find : null,
              child: Text(l10n.joinTripFindButton),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(l10n.joinTripOrDivider, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: state.isLoading ? null : _paste,
              icon: const Icon(Icons.content_paste),
              label: Text(l10n.joinTripPasteLink),
            ),
            const SizedBox(height: 28),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.qr_code_2, color: muted),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.joinTripQrHint,
                    style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _preview(BuildContext context, TripInvite invite, {Widget? help}) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final muted = theme.colorScheme.onSurfaceVariant;
    final editing = invite.role != TripMemberRole.viewer;
    final start = invite.tripDates == null ? null : DateTime.tryParse(invite.tripDates!);
    final dates = start == null
        ? l10n.sharingNoDatesYet
        : l10n.sharingFromDate(tripDateLine(firstDate: start, lastDate: start, l10n: l10n, locale: context.dateLocale));
    final stops = l10n.sharingStopCount(invite.stopCount);
    final isJoining = ref.watch(joinTripControllerProvider.select((s) => s.isJoining));
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            if (help != null) ...[help, const SizedBox(height: 20)],
            Row(
              children: [
                MemberAvatar(name: invite.inviterName),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        editing
                            ? l10n.joinTripInvitedToEdit(invite.inviterName)
                            : l10n.joinTripInvitedToView(invite.inviterName),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.joinTripWorksUntil(formatSharingMonthDay(invite.expiresAt, l10n)),
                        style: theme.textTheme.bodySmall?.copyWith(color: muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    TripDateBadge(date: start, status: TripStatus.planning),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(invite.tripTitle, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text('$dates · $stops', style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            _Point(
              icon: editing ? Icons.edit_outlined : Icons.visibility_outlined,
              text: editing ? l10n.joinTripPermEdit : l10n.joinTripPermView,
            ),
            _Point(icon: Icons.sync, text: l10n.joinTripPermSync),
            _Point(icon: Icons.lock_outline, text: l10n.joinTripPermPrivate),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: isJoining ? null : _join,
              child: Text(l10n.joinTripJoinButton),
            ),
            const SizedBox(height: 4),
            TextButton(onPressed: _leave, child: Text(l10n.joinTripNotNow)),
          ],
        ),
      ),
    );
  }

  Future<void> _find() async {
    if (!isShortCode(ref.read(joinTripControllerProvider).code)) return;
    await _controller.fetchPreview();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final found = inviteFromText(data?.text ?? '');
    if (!mounted) return;
    if (found == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.joinTripClipboardEmpty)),
      );
      return;
    }
    _code.text = isShortCode(found) ? found : '';
    await _controller.updateCode(found);
  }

  Future<void> _join() async {
    if (ref.read(joinTripControllerProvider).isJoining) return;
    final profile = ref.read(sharingProfileProvider);
    final member = await _controller.joinTrip(
      displayName: profile.name,
      avatarUrl: profile.avatarUrl,
      userEmail: profile.email,
    );
    if (member == null || !mounted) return;
    ref.invalidate(tripMembersProvider(member.tripId));
    setState(() => _joinedTripId = member.tripId);
    _slowTimer = Timer(joinedTripWait, () {
      if (mounted) setState(() => _slow = true);
    });
  }

  /// Signing in keeps this screen, which then shows the invite's Join.
  Future<void> _signIn() async {
    if (_signingIn) return;
    setState(() => _signingIn = true);
    try {
      await ref.read(authControllerProvider.notifier).signInWithGoogle();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.settingsSignInFailed(e.toString()))),
      );
    } finally {
      if (mounted) setState(() => _signingIn = false);
    }
  }

  void _openTrip(String tripId) {
    if (context.canPop()) {
      context.pushReplacement('/trips/$tripId');
    } else {
      context.go('/trips/$tripId');
    }
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/trips');
    }
  }

  void _another() {
    _controller.reset();
    _code.clear();
    setState(() => _fromLink = false);
  }
}

/// One line of what joining means.
class _Point extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Point({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.trip.tea),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

/// A whole-screen state: an icon (or a spinner) in a soft circle, a title, a
/// line of text and what to do next.
class _StateView extends StatelessWidget {
  final IconData? icon;
  final Color? color;
  final Color? background;
  final String title;
  final String text;
  final Widget? action;

  /// Shown above the icon, such as the web's help for Android browsers.
  final Widget? lead;

  const _StateView({
    required IconData this.icon,
    required Color this.color,
    required Color this.background,
    required this.title,
    required this.text,
    this.action,
    this.lead,
  });

  const _StateView.busy({required this.title, required this.text})
      : icon = null,
        color = null,
        background = null,
        action = null,
        lead = null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (lead != null) ...[lead!, const SizedBox(height: 28)],
              if (icon == null)
                const SizedBox(width: 56, height: 56, child: CircularProgressIndicator())
              else
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(color: background, shape: BoxShape.circle),
                  child: Icon(icon, size: 44, color: color),
                ),
              const SizedBox(height: 20),
              Text(title, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
              if (text.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  text,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
              ],
              if (action != null) ...[const SizedBox(height: 24), action!],
            ],
          ),
        ),
      ),
    );
  }
}

class _UpperCase extends TextInputFormatter {
  const _UpperCase();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) =>
      newValue.copyWith(text: newValue.text.toUpperCase());
}
