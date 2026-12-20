import '../../../core/database/database.dart';
import '../../../l10n/app_localizations.dart';

/// Maximum UTF-16 code-unit length accepted for external frame image links.
const maxFrameUrlLength = 2000;

/// Whether [f] has an image to show: a file on the device, or a link
/// that the thumbnail cache can fetch (a frame on a stop someone else added).
bool frameHasImage(NewReferenceImage f) =>
    (f.localPath?.isNotEmpty ?? false) || (f.remoteUrl?.isNotEmpty ?? false);

/// The frames to shoot with on a stop: the user's own frames of the place
/// first, then the stop's copies that aren't among them, such as frames
/// someone else in the trip added.
List<NewReferenceImage> stopFrames({
  required List<NewReferenceImage> place,
  required List<NewReferenceImage> stop,
}) {
  final own = [for (final f in place) if (frameHasImage(f)) f];
  bool same(NewReferenceImage a, NewReferenceImage b) =>
      ((a.localPath?.isNotEmpty ?? false) && a.localPath == b.localPath) ||
      ((a.remoteUrl?.isNotEmpty ?? false) && a.remoteUrl == b.remoteUrl);
  return [
    ...own,
    for (final f in stop)
      if (frameHasImage(f) && !own.any((o) => same(o, f))) f,
  ];
}

/// Whether [f] lives only as a local file on this device (no `remoteUrl`).
bool isLocalOnlyFrame(NewReferenceImage f) =>
    (f.localPath?.trim().isNotEmpty ?? false) && (f.remoteUrl?.trim().isEmpty ?? true);

/// Validates an external HTTP/HTTPS image URL entered for a reference frame.
({String? url, String? error}) validateFrameImageUrl(String raw, {AppLocalizations? l10n}) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) {
    return (url: null, error: l10n?.frameUrlEmpty ?? 'Enter an image link.');
  }
  if (trimmed.length > maxFrameUrlLength) {
    return (
      url: null,
      error: l10n?.frameUrlTooLong(maxFrameUrlLength) ??
          'Image link must be at most $maxFrameUrlLength characters.',
    );
  }
  if (RegExp(r'\s').hasMatch(trimmed)) {
    return (url: null, error: l10n?.frameUrlHasSpaces ?? 'Image link cannot contain spaces.');
  }
  final uri = Uri.tryParse(trimmed);
  if (uri == null ||
      !(uri.scheme == 'http' || uri.scheme == 'https') ||
      !uri.hasAuthority ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty) {
    return (url: null, error: l10n?.frameUrlInvalid ?? 'Enter a valid http:// or https:// image link.');
  }
  return (url: trimmed, error: null);
}

/// "Ep 3 · 12:34", from what is known of a frame, or null.
String? frameCaption(NewReferenceImage f) {
  final parts = <String>[
    if (f.episode?.trim().isNotEmpty ?? false) 'Ep ${f.episode!.trim()}',
    if (f.timestampS != null) '${f.timestampS! ~/ 60}:${(f.timestampS! % 60).toString().padLeft(2, '0')}',
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}
