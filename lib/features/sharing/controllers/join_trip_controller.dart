import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/trip_invite.dart';
import '../models/trip_member.dart';
import '../providers/group_sharing_providers.dart';
import '../services/group_sharing_service.dart';

/// Why an invite can't be used, or couldn't be looked up or joined.
enum JoinTripProblem { notFound, expired, stopped, offline, failed }

class JoinTripState {
  final String code;
  final TripInvite? invite;
  final bool isLoading;
  final bool isJoining;
  final bool isJoined;
  final String? joinedTripId;
  final String? errorMessage;
  final JoinTripProblem? problem;

  const JoinTripState({
    this.code = '',
    this.invite,
    this.isLoading = false,
    this.isJoining = false,
    this.isJoined = false,
    this.joinedTripId,
    this.errorMessage,
    this.problem,
  });

  JoinTripState copyWith({
    String? code,
    TripInvite? invite,
    bool clearInvite = false,
    bool? isLoading,
    bool? isJoining,
    bool? isJoined,
    String? joinedTripId,
    String? errorMessage,
    JoinTripProblem? problem,
    bool clearError = false,
  }) {
    return JoinTripState(
      code: code ?? this.code,
      invite: clearInvite ? null : (invite ?? this.invite),
      isLoading: isLoading ?? this.isLoading,
      isJoining: isJoining ?? this.isJoining,
      isJoined: isJoined ?? this.isJoined,
      joinedTripId: joinedTripId ?? this.joinedTripId,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      problem: clearError ? null : (problem ?? this.problem),
    );
  }
}

class JoinTripController extends StateNotifier<JoinTripState> {
  final GroupSharingService Function() _readSharingService;

  JoinTripController({
    GroupSharingService? sharingService,
    GroupSharingService Function()? readSharingService,
  })  : assert(
          sharingService != null || readSharingService != null,
          'Provide either sharingService or readSharingService.',
        ),
        _readSharingService = readSharingService ?? (() => sharingService!),
        super(const JoinTripState());

  GroupSharingService get _sharingService => _readSharingService();

  /// Update input code (strips whitespace, capitalizes 6-char alphanumeric short codes
  /// while preserving case for full UUID tokens).
  /// If code reaches 6 characters or is a token format, automatically fetch preview.
  Future<void> updateCode(String rawCode) async {
    final trimmed = rawCode.trim();
    final sanitized =
        (!trimmed.contains('-') && trimmed.length <= 6) ? trimmed.toUpperCase() : trimmed;
    if (sanitized == state.code) return;

    state = state.copyWith(code: sanitized, clearInvite: true, clearError: true);

    if (sanitized.isEmpty) {
      return;
    }

    // Automatically check when 6 characters (short code) or longer (full token)
    if (sanitized.length == 6 || sanitized.length > 20) {
      await fetchPreview(sanitized);
    }
  }

  /// Manually or automatically fetch preview for token or code.
  Future<void> fetchPreview([String? tokenOrCode]) async {
    final target = (tokenOrCode ?? state.code).trim();
    if (target.isEmpty) return;

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final invite = await _sharingService.getInvitePreview(target);
      if (!mounted) return;
      if (state.code != target) return;
      if (invite == null) {
        state = state.copyWith(
          isLoading: false,
          clearInvite: true,
          errorMessage: 'Invite not found or invalid code.',
          problem: JoinTripProblem.notFound,
        );
      } else if (!invite.isValid) {
        state = state.copyWith(
          isLoading: false,
          invite: invite,
          errorMessage: invite.isRevoked ? 'This invite has been revoked.' : 'This invite has expired.',
          problem: invite.isRevoked ? JoinTripProblem.stopped : JoinTripProblem.expired,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          invite: invite,
          clearError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;
      if (state.code != target) return;
      state = state.copyWith(
        isLoading: false,
        clearInvite: true,
        errorMessage: 'Failed to load invite: ${e.toString()}',
        problem: _problemOf(e),
      );
    }
  }

  /// Execute join with the currently loaded invite preview.
  Future<TripMember?> joinTrip({
    String? displayName,
    String? avatarUrl,
    String? userEmail,
  }) async {
    if (state.isJoining) return null;
    final invite = state.invite;
    final tokenOrCode = invite?.token ?? state.code;
    if (tokenOrCode.isEmpty) {
      state = state.copyWith(errorMessage: 'No valid invite selected.');
      return null;
    }

    state = state.copyWith(isJoining: true, clearError: true);
    try {
      final member = await _sharingService.joinTripWithInvite(
        tokenOrCode,
        displayName: displayName,
        avatarUrl: avatarUrl,
        userEmail: userEmail,
      );
      if (!mounted) return member;

      state = state.copyWith(
        isJoining: false,
        isJoined: true,
        joinedTripId: member.tripId,
        clearError: true,
      );
      return member;
    } catch (e) {
      if (!mounted) return null;
      var problem = _problemOf(e);
      if (problem == JoinTripProblem.failed) {
        // It may have been stopped, or run out, since the preview.
        final fresh = await _sharingService.getInvitePreview(tokenOrCode).catchError((_) => null);
        if (!mounted) return null;
        if (fresh != null && !fresh.isValid) {
          problem = fresh.isRevoked ? JoinTripProblem.stopped : JoinTripProblem.expired;
        }
      }
      state = state.copyWith(
        isJoining: false,
        errorMessage: 'Failed to join trip: ${e.toString()}',
        problem: problem,
      );
      return null;
    }
  }

  /// Firestore reports `unavailable` when it can't reach the server.
  static JoinTripProblem _problemOf(Object error) =>
      error is FirebaseException && error.code == 'unavailable' ? JoinTripProblem.offline : JoinTripProblem.failed;

  /// Reset all state back to initial.
  void reset() {
    state = const JoinTripState();
  }
}

/// Provider for JoinTripController.
///
/// Reads [groupSharingServiceProvider] on demand rather than watching it so
/// signing in while on the join screen (which rebuilds
/// [groupSharingServiceProvider] with the authenticated UID) preserves the
/// loaded invite preview instead of resetting the controller to an empty
/// state, while still using the fresh authenticated service when joining.
final joinTripControllerProvider =
    StateNotifierProvider.autoDispose<JoinTripController, JoinTripState>((ref) {
  return JoinTripController(
    readSharingService: () => ref.read(groupSharingServiceProvider),
  );
});
