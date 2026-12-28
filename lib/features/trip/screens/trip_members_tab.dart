import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/database/database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../shared/theme/app_theme.dart';
import '../../auth/providers/auth_provider.dart';
import '../../sharing/invite_links.dart';
import '../../sharing/models/trip_invite.dart';
import '../../sharing/models/trip_member.dart';
import '../../sharing/providers/group_sharing_providers.dart';
import '../../sharing/sharing_text.dart';
import '../../sharing/widgets/invite_sheet.dart';
import '../../sharing/widgets/member_avatar.dart';
import '../../sync/providers/frame_transfer_providers.dart';
import '../../sync/services/frame_transfer_queue.dart';
import '../../sync/widgets/drive_cleanup_flow.dart';
import '../../sync/widgets/frame_transfer_widgets.dart';
import '../widgets/trip_frames_pack_flow.dart';
import '../../sharing/widgets/signed_out_trip_notice.dart';

/// Who the trip is shared with. Before it's shared: what sharing sends and
/// what stays private, and a button to invite people. Once it is: who's in
/// it and what each can do, the invites still open, and, for the owner,
/// changing that or stopping sharing.
class TripMembersTab extends ConsumerWidget {
  final Trip trip;

  const TripMembersTab({super.key, required this.trip});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(myTripRoleProvider(trip.id));
    if (trip.sharing != 'group') return _NotShared(trip: trip, canInvite: role == TripMemberRole.owner);
    // Who's in it lives in Firestore, which only a signed-in member can read.
    if (ref.watch(signedOutProvider)) return const _SignedOut();
    return ref.watch(tripMembersProvider(trip.id)).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(context.l10n.tripMembersLoadFailed('$e'), textAlign: TextAlign.center),
            ),
          ),
          data: (members) => _Shared(trip: trip, members: members, role: role),
        );
  }
}

class _SignedOut extends ConsumerWidget {
  const _SignedOut();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.group_outlined, size: 40, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(l10n.tripMembersSignedOut, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => signInForSharedTrip(context, ref), child: Text(l10n.settingsSignInButton)),
          ],
        ),
      ),
    );
  }
}

class _NotShared extends StatelessWidget {
  final Trip trip;
  final bool canInvite;

  const _NotShared({required this.trip, required this.canInvite});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = theme.trip;
    final l10n = context.l10n;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(color: p.wisteriaSoft, shape: BoxShape.circle),
                child: Icon(Icons.group_outlined, size: 44, color: p.wisteria),
              ),
              const SizedBox(height: 16),
              Text(l10n.tripMembersPlanTogether, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(
                l10n.tripMembersPlanTogetherBody,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              if (canInvite) ...[
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => showInviteSheet(context, trip),
                  icon: const Icon(Icons.person_add_alt_1_outlined),
                  label: Text(l10n.tripMembersInvitePeople),
                ),
              ],
              const SizedBox(height: 28),
              const _WhatIsShared(),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the others see once the trip is shared, and what stays private.
class _WhatIsShared extends StatelessWidget {
  const _WhatIsShared();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = theme.trip;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _Items(
              icon: Icons.group_outlined,
              color: p.tea,
              title: l10n.tripMembersSharedWithTrip,
              items: [
                l10n.tripMembersSharedDaysStops,
                l10n.tripMembersSharedTimes,
                l10n.tripMembersSharedTripNotes,
                l10n.tripMembersSharedSpotFacts,
                l10n.tripMembersSharedPhotos,
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _Items(
              icon: Icons.lock_outline,
              color: p.wisteria,
              title: l10n.tripMembersOnlyYou,
              items: [l10n.tripMembersPrivateLibrary, l10n.tripMembersPrivateNotes, l10n.tripMembersPrivatePhotos],
            ),
          ),
        ],
      ),
    );
  }
}

class _Items extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final List<String> items;

  const _Items({required this.icon, required this.color, required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Flexible(child: Text(title, style: theme.textTheme.titleSmall?.copyWith(color: color))),
          ],
        ),
        const SizedBox(height: 8),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(item, style: theme.textTheme.bodyMedium),
          ),
      ],
    );
  }
}

class _Shared extends ConsumerWidget {
  final Trip trip;
  final List<TripMember> members;
  final TripMemberRole? role;

  const _Shared({required this.trip, required this.members, required this.role});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = theme.trip;
    final l10n = context.l10n;
    final me = ref.watch(currentUserIdProvider);
    final owner = role == TripMemberRole.owner;
    final canInvite = owner || role == TripMemberRole.editor;
    final sorted = [...members]..sort((a, b) {
        final byOwner = (a.role == TripMemberRole.owner ? 0 : 1).compareTo(b.role == TripMemberRole.owner ? 0 : 1);
        return byOwner != 0 ? byOwner : a.joinedAt.compareTo(b.joinedAt);
      });
    final others = [for (final m in sorted) if (m.userId != me) m];

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.tripMembersPeopleCount(members.length),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (canInvite)
                  FilledButton.tonalIcon(
                    onPressed: () => showInviteSheet(context, trip),
                    icon: const Icon(Icons.person_add_alt_1_outlined),
                    label: Text(l10n.tripMembersInvite),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            for (final member in sorted)
              _MemberTile(trip: trip, member: member, isMe: member.userId == me, canChange: owner),
            if (canInvite) _Invites(trip: trip),
            if (role != null) ...[
              const SizedBox(height: 16),
              _LocalFramesCard(trip: trip, canEdit: owner || role == TripMemberRole.editor),
            ],
            if (owner) ...[
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => _stopSharing(context, ref, others),
                icon: const Icon(Icons.cloud_off_outlined),
                label: Text(l10n.tripMembersStopSharing),
                style: OutlinedButton.styleFrom(foregroundColor: p.vermilion, side: BorderSide(color: p.vermilion)),
              ),
              const SizedBox(height: 8),
              Text(
                _keepCopyNote(l10n, others, now: false),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ] else if (role != null) ...[
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => leaveTrip(context, ref, trip),
                icon: const Icon(Icons.logout),
                label: Text(l10n.tripMembersLeaveTrip),
                style: OutlinedButton.styleFrom(foregroundColor: p.vermilion, side: BorderSide(color: p.vermilion)),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.tripMembersLeaveNote,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _stopSharing(BuildContext context, WidgetRef ref, List<TripMember> others) async {
    final l10n = context.l10n;
    final ok = await _confirm(
      context,
      title: l10n.tripMembersStopSharingTitle(trip.title),
      text: _keepCopyNote(l10n, others, now: true),
      action: l10n.tripMembersStopSharing,
    );
    if (!ok || !context.mounted) return;
    final service = ref.read(groupSharingServiceProvider);
    final invites = ref.read(tripInvitesProvider(trip.id)).valueOrNull ?? const <TripInvite>[];
    await _run(context, l10n.tripMembersFailStopSharing, () async {
      // Once the trip is private they could only fail.
      for (final invite in invites) {
        await service.revokeInvite(invite.token);
      }
      await service.unshareTrip(trip.id);
    });
  }
}

class _LocalFramesCard extends ConsumerWidget {
  final Trip trip;
  final bool canEdit;

  const _LocalFramesCard({required this.trip, required this.canEdit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final muted = theme.colorScheme.onSurfaceVariant;
    final transfers = ref.watch(frameTransferQueueProvider);
    final jobs = transfers.jobsForTrip(trip.id);
    final notices = [for (final n in transfers.notices) if (n.tripId == trip.id) n];
    final uploading = transfers.jobFor(trip.id, TransferKind.driveUpload) != null;
    final downloading = transfers.jobFor(trip.id, TransferKind.download) != null;
    final toUpload = canEdit ? (ref.watch(pendingDriveUploadCountProvider(trip.id)).valueOrNull ?? 0) : 0;
    final toDownload = ref.watch(pendingFrameDownloadCountProvider(trip.id)).valueOrNull ?? 0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.photo_library_outlined, size: 18, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 8),
              Expanded(child: Text(l10n.tripMembersGalleryFrames, style: theme.textTheme.titleSmall)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            canEdit ? l10n.tripMembersGalleryFramesEditor : l10n.tripMembersGalleryFramesViewer,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
          const SizedBox(height: 12),
          // Transfers run in the background; this is where they show.
          for (final job in jobs) TransferJobStrip(job: job, queued: job.id != transfers.current?.id),
          for (final notice in notices)
            TransferNoticeTile(
              notice: notice,
              onResume: canEdit && notice.kind == TransferKind.driveUpload
                  ? () => syncTripLocalFramesViaDrive(context, ref, trip, confirm: false)
                  : null,
            ),
          if (canEdit) ...[
            if (toUpload > 0 && !uploading) ...[
              Text(
                l10n.tripMembersFramesNotOnDrive(toUpload),
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
              const SizedBox(height: 6),
            ],
            FilledButton.tonalIcon(
              onPressed: uploading ? null : () => syncTripLocalFramesViaDrive(context, ref, trip),
              icon: const Icon(Icons.cloud_upload_outlined, size: 18),
              label: Text(l10n.framesPackSyncTitle),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => confirmAndRemoveTripFrames(context, ref, trip),
                icon: const Icon(Icons.cloud_off_outlined, size: 18),
                label: Text(l10n.tripMembersRemoveFromDrive),
              ),
            ),
            const SizedBox(height: 4),
          ],
          if (!kIsWeb) ...[
            OutlinedButton.icon(
              onPressed: downloading ? null : () => downloadTripFramesForOffline(context, ref, trip),
              icon: const Icon(Icons.cloud_download_outlined, size: 18),
              label: Text(
                toDownload > 0 && !downloading
                    ? l10n.tripMembersDownloadCount(toDownload)
                    : l10n.tripMembersDownloadFrames,
              ),
            ),
            const SizedBox(height: 8),
          ],
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => shareTripLocalFrames(context, ref, trip),
                icon: const Icon(Icons.ios_share_outlined, size: 18),
                label: Text(l10n.framesPackShareLocal),
              ),
              OutlinedButton.icon(
                onPressed: () => importTripLocalFrames(context, ref, trip),
                icon: const Icon(Icons.file_download_outlined, size: 18),
                label: Text(l10n.tripMembersImportFrames),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Takes the user out of a trip someone else owns, after asking. Their copy
/// stays on the phone as a private trip, so the page stays open on it.
Future<void> leaveTrip(BuildContext context, WidgetRef ref, Trip trip) async {
  final l10n = context.l10n;
  final ok = await _confirm(
    context,
    title: l10n.tripMembersLeaveTitle(trip.title),
    text: l10n.tripMembersLeaveBody,
    action: l10n.tripMembersLeave,
  );
  if (!ok || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final left = await _run(context, l10n.tripMembersFailLeave, () => ref.read(groupSharingServiceProvider).leaveTrip(trip.id));
  if (left) messenger.showSnackBar(SnackBar(content: Text(l10n.tripMembersLeft(trip.title))));
}

/// "Aki and Ren keep their own copy of the trip, as it is then. It just stops
/// syncing." [now] for the confirmation, "as it is now".
String _keepCopyNote(AppLocalizations l10n, List<TripMember> others, {required bool now}) {
  if (others.isEmpty) return l10n.tripMembersNobodyJoined;
  final names = others.map((m) => m.displayName).toList();
  final who = names.length == 1
      ? names.single
      : l10n.tripMembersNameList(names.sublist(0, names.length - 1).join(l10n.tripMembersNameSeparator), names.last);
  return now ? l10n.tripMembersKeepCopyNow(names.length, who) : l10n.tripMembersKeepCopyThen(names.length, who);
}

/// "Owner", "Can edit" or "Can view".
String _roleLabel(AppLocalizations l10n, TripMemberRole role) => switch (role) {
      TripMemberRole.owner => l10n.tripMembersRoleOwner,
      TripMemberRole.editor => l10n.tripMembersRoleEditor,
      TripMemberRole.viewer => l10n.tripMembersRoleViewer,
    };

enum _MemberAction { viewOnly, edit, owner, remove }

class _MemberTile extends ConsumerWidget {
  final Trip trip;
  final TripMember member;
  final bool isMe;

  /// Whether the user is the owner, who can change what the others can do.
  final bool canChange;

  const _MemberTile({required this.trip, required this.member, required this.isMe, required this.canChange});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = member.displayName;
    final l10n = context.l10n;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: MemberAvatar(name: name, avatarUrl: member.avatarUrl),
      title: Text(isMe ? l10n.tripMembersYou : name),
      subtitle: Text(_roleLabel(l10n, member.role)),
      trailing: canChange && !isMe && member.role != TripMemberRole.owner
          ? PopupMenuButton<_MemberAction>(
              tooltip: l10n.tripMembersChangeRole(name),
              onSelected: (action) => _act(context, ref, action),
              itemBuilder: (_) => [
                if (member.role == TripMemberRole.editor)
                  PopupMenuItem(value: _MemberAction.viewOnly, child: Text(l10n.tripMembersMakeViewOnly))
                else
                  PopupMenuItem(value: _MemberAction.edit, child: Text(l10n.tripMembersAllowEditing)),
                PopupMenuItem(value: _MemberAction.owner, child: Text(l10n.tripMembersMakeOwner)),
                PopupMenuItem(value: _MemberAction.remove, child: Text(l10n.tripMembersRemoveFromTrip)),
              ],
            )
          : null,
    );
  }

  Future<void> _act(BuildContext context, WidgetRef ref, _MemberAction action) async {
    final service = ref.read(groupSharingServiceProvider);
    final name = member.displayName;
    final l10n = context.l10n;
    switch (action) {
      case _MemberAction.viewOnly:
        await _run(context, l10n.tripMembersFailChangeRole(name),
            () => service.updateMemberRole(trip.id, member.userId, TripMemberRole.viewer));
      case _MemberAction.edit:
        await _run(context, l10n.tripMembersFailChangeRole(name),
            () => service.updateMemberRole(trip.id, member.userId, TripMemberRole.editor));
      case _MemberAction.owner:
        final ok = await _confirm(
          context,
          title: l10n.tripMembersMakeOwnerTitle(name),
          text: l10n.tripMembersMakeOwnerBody(name),
          action: l10n.tripMembersMakeOwner,
        );
        if (ok && context.mounted) {
          await _run(context, l10n.tripMembersFailMakeOwner(name), () => service.transferOwnership(trip.id, member.userId));
        }
      case _MemberAction.remove:
        final ok = await _confirm(
          context,
          title: l10n.tripMembersRemoveTitle(name),
          text: l10n.tripMembersRemoveBody(name),
          action: l10n.commonRemove,
        );
        if (ok && context.mounted) {
          await _run(context, l10n.tripMembersFailRemove(name), () => service.removeMember(trip.id, member.userId));
        }
    }
  }
}

/// The invites the user made that can still be used, each with its code and
/// a way to stop it. Tapping one shows its QR code and link again.
class _Invites extends ConsumerWidget {
  final Trip trip;

  const _Invites({required this.trip});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final muted = theme.colorScheme.onSurfaceVariant;
    return ref.watch(tripInvitesProvider(trip.id)).when(
          loading: () => const SizedBox.shrink(),
          error: (e, _) => Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(l10n.tripMembersInvitesLoadFailed, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
          ),
          data: (invites) {
            if (invites.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Text(l10n.tripMembersInvites, style: theme.textTheme.titleSmall),
                for (final invite in invites)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.qr_code_2, color: muted),
                    title: Text(
                      formatShortCode(invite.shortCode),
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 2),
                    ),
                    subtitle: Text(
                      l10n.tripMembersInviteUntil(
                        _roleLabel(l10n, invite.role),
                        DateFormat.MMMd(context.dateLocale).format(invite.expiresAt),
                      ),
                    ),
                    trailing: TextButton(
                      onPressed: () => _run(
                        context,
                        l10n.tripMembersFailStopInvite,
                        () => ref.read(groupSharingServiceProvider).revokeInvite(invite.token),
                      ),
                      child: Text(l10n.tripMembersStopInvite),
                    ),
                    onTap: () => showInviteSheet(context, trip, invite: invite),
                  ),
              ],
            );
          },
        );
  }
}

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String text,
  required String action,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(text),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(context.l10n.commonCancel)),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(action)),
      ],
    ),
  );
  return ok == true;
}

/// Runs a sharing change, and says so when it fails. The members and
/// invites lists update by themselves. Returns whether it went through.
/// [failed] is what failed, such as "Couldn't stop sharing".
Future<bool> _run(BuildContext context, String failed, Future<void> Function() change) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  try {
    await change().timeout(sharingTimeout);
    return true;
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(_errorText(l10n, e, failed))));
    return false;
  }
}

/// A failed sharing change, in words: [sharingErrorText] in the UI language.
String _errorText(AppLocalizations l10n, Object error, String failed) {
  if (error is FirebaseException && error.code == 'unavailable') return l10n.tripMembersErrorOffline(failed);
  if (error is TimeoutException) return l10n.tripMembersErrorTimeout(failed);
  if (error is FirebaseException && error.code == 'permission-denied') return l10n.tripMembersErrorDenied(failed);
  return l10n.tripMembersErrorOther(failed, '$error');
}
