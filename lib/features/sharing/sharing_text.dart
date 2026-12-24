import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import 'models/trip_member.dart';

/// How long a sharing change may wait for the server. Offline, Firestore
/// keeps a write queued instead of failing it, so without a limit the
/// screen would wait until the phone is back online.
const sharingTimeout = Duration(seconds: 20);

/// Formats a month and day for sharing UI without throwing if [intl] date
/// symbols for [l10n]'s locale are unavailable in an isolated test.
String formatSharingMonthDay(DateTime date, AppLocalizations? l10n) {
  final locale = l10n?.localeName;
  if (locale != null) {
    try {
      if (DateFormat.localeExists(locale)) {
        return DateFormat.MMMd(locale).format(date);
      }
    } catch (_) {
      // Fall back to default locale formatting if date symbols aren't initialized.
    }
  }
  return DateFormat.MMMd().format(date);
}

/// "Owner", "Can edit" or "Can view".
String roleLabel(TripMemberRole role, {AppLocalizations? l10n}) => switch (role) {
      TripMemberRole.owner => l10n?.sharingRoleOwner ?? 'Owner',
      TripMemberRole.editor => l10n?.sharingRoleCanEdit ?? 'Can edit',
      TripMemberRole.viewer => l10n?.sharingRoleCanView ?? 'Can view',
    };

/// A failed sharing change, in words. [doing] is what failed, such as
/// "create the invite".
String sharingErrorText(Object error, String doing, {AppLocalizations? l10n}) {
  if (error is FirebaseException && error.code == 'unavailable') {
    return l10n?.sharingErrorOffline(doing) ??
        "Couldn't $doing. You seem to be offline, and it needs a connection.";
  }
  if (error is TimeoutException) {
    return l10n?.sharingErrorTimeout(doing) ??
        "Couldn't $doing. The server didn't answer, so check your connection and try again.";
  }
  if (error is FirebaseException && error.code == 'permission-denied') {
    return l10n?.sharingErrorPermissionDenied(doing) ??
        "Couldn't $doing. Your account isn't allowed to do that in this trip.";
  }
  return l10n?.sharingErrorGeneric(doing, error.toString()) ?? "Couldn't $doing: $error";
}
