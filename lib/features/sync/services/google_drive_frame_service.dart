import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data' show BytesBuilder;

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:uuid/uuid.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/archive_isolate.dart';
import '../../../core/utils/platform_media.dart';
import '../../library/models/frames.dart';
import 'drive_cleanup_journal.dart';
import 'drive_upload_quality.dart';
import 'online_frame_matcher.dart';

/// Thrown when a Google Drive upload or permission operation fails.
class GoogleDriveUploadException implements Exception {
  final String message;
  final int? statusCode;

  const GoogleDriveUploadException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Thrown when Google Drive needs the user again: the access token expired
/// and could not be refreshed without showing Google's sign-in, which only
/// works while the app is on screen.
class DriveAuthRequiredException implements Exception {
  final Object? cause;

  const DriveAuthRequiredException([this.cause]);

  @override
  String toString() => 'Google Drive needs you to sign in again${cause == null ? '' : ' ($cause)'}.';
}

/// Result of uploading a reference image to the user's Google Drive (`drive.file`).
class GoogleDriveUploadedFile {
  final String fileId;
  final String downloadUrl;

  const GoogleDriveUploadedFile({
    required this.fileId,
    required this.downloadUrl,
  });
}

/// Outcome of syncing a trip's local-only frames through Google Drive.
class DriveSyncSummary {
  final int uploaded;
  final int reused;
  final int updatedStops;
  final int skippedMissing;

  /// Frames that took the link of the same image already online at Anitabi
  /// instead of being uploaded.
  final int linkedOnline;

  const DriveSyncSummary({
    required this.uploaded,
    required this.reused,
    required this.updatedStops,
    required this.skippedMissing,
    this.linkedOnline = 0,
  });
}

/// A file or folder the app created in the user's Drive, as listed by
/// [GoogleDriveFrameService.listAppFiles].
@immutable
class DriveAppFile {
  final String id;
  final String name;
  final bool isFolder;

  /// The `tripId` / `frameId` / `photoId` app properties the app set, if any.
  final String? tripId;
  final String? frameId;
  final String? photoId;

  const DriveAppFile({
    required this.id,
    required this.name,
    required this.isFolder,
    this.tripId,
    this.frameId,
    this.photoId,
  });

  /// The top folder ([GoogleDriveFrameService.appFolderName]).
  bool get isAppFolder => isFolder && tripId == null && name == GoogleDriveFrameService.appFolderName;
}

/// How a delete went.
enum DriveDeleteOutcome {
  deleted,

  /// Already gone (deleted by hand, or never visible to this app).
  notFound,

  /// Drive refused: not this user's file.
  forbidden,
}

/// Quality choice for user pilgrimage photos shared to Google Drive.
enum TripPhotoUploadQuality {
  /// Keeps original resolution and pixels while stripping privacy-sensitive
  /// metadata (EXIF GPS/camera tags, XMP, IPTC, comments). Default.
  original,

  /// Opt-in smaller upload: bakes orientation upright, downscales longest edge
  /// to 2048 px, strips all EXIF, and encodes as JPEG 85.
  downscaled,
}

typedef DriveTokenFetcher = Future<String> Function({bool interactive});
typedef DriveImageCompressor = Future<Uint8List> Function(Uint8List rawBytes);
typedef DriveFileReader = Future<Uint8List?> Function(String path);
typedef DriveSleep = Future<void> Function(Duration delay);

/// Uploads local-only anime reference frames to the signed-in user's own Google
/// Drive using the non-sensitive `drive.file` scope, grants link-read access so
/// trip collaborators can cache them, and writes back `remoteUrl` without using
/// Firebase Storage or Blaze billing.
///
/// A trip's frames go into a folder of their own inside [appFolderName],
/// shared once as "anyone with the link can view"; files created in it
/// inherit that, so a frame needs one request (the upload) instead of two.
/// Frames uploaded before that (directly in [appFolderName], each shared on
/// its own) keep working as they are.
class GoogleDriveFrameService {
  static const appFolderName = 'Trip Planner Shared Frames';
  /// How many frames [syncTripLocalFrames] works on at once.
  static const uploadConcurrency = 3;

  static const _driveApi = 'https://www.googleapis.com/drive/v3';
  static const _driveUploadApi = 'https://www.googleapis.com/upload/drive/v3';
  static const _folderMime = 'application/vnd.google-apps.folder';
  static const _uuid = Uuid();

  final http.Client _client;
  final DriveTokenFetcher _getToken;
  final DriveImageCompressor _compress;
  final DriveImageCompressor? _customTripPhotoCompressor;
  final Future<TripPhotoUploadQuality> Function()? _tripPhotoQuality;
  final DriveFileReader _readFile;
  final DriveSleep _sleep;
  final FrameHasher _hashFrames;

  /// Remembers what this user uploads, so it can be removed again
  /// (`DriveFrameCleanup`).
  final DriveCleanupJournal? _journal;

  /// Waits between attempts when a Google endpoint drops the connection or
  /// answers 429/5xx; one retry per entry. (Google only: never applied to
  /// Anitabi.)
  final List<Duration> retryDelays;

  final Duration Function(int bytes) _uploadTimeout;

  /// How long one upload of [bytes] may take before it is aborted and tried
  /// again: 30 s, plus the time to send it at 128 kbit/s (a weak mobile
  /// connection). An original frame of a few MB gets minutes, not 30 s.
  static Duration uploadTimeoutFor(int bytes) => Duration(seconds: 30 + bytes ~/ 16000);

  /// A token without showing anything gives up after this long, so a
  /// background upload can't hang on it.
  final Duration silentTokenTimeout;

  String? _cachedToken;
  Future<String>? _refreshingToken;

  /// Folder lookups in flight or done, shared by concurrent uploads so a
  /// folder is looked up (or created) once.
  Future<String>? _rootFolder;
  final _tripFolders = <String, Future<String>>{};

  GoogleDriveFrameService({
    http.Client? client,
    required DriveTokenFetcher getToken,
    DriveImageCompressor? compress,
    DriveImageCompressor? compressTripPhoto,
    Future<TripPhotoUploadQuality> Function()? tripPhotoQuality,
    DriveFileReader? readFile,
    DriveSleep? sleep,
    FrameHasher? hashFrames,
    DriveCleanupJournal? journal,
    Future<DriveUploadQuality> Function()? uploadQuality,
    Duration Function(int bytes)? uploadTimeout,
    this.silentTokenTimeout = const Duration(seconds: 30),
    this.retryDelays = const [Duration(seconds: 2), Duration(seconds: 6), Duration(seconds: 15)],
  })  : _client = client ?? http.Client(),
        _getToken = getToken,
        _compress = compress ?? _compressAt(uploadQuality),
        _customTripPhotoCompressor = compressTripPhoto,
        _tripPhotoQuality = tripPhotoQuality,
        _uploadTimeout = uploadTimeout ?? uploadTimeoutFor,
        _readFile = readFile ?? _defaultReadFile,
        _sleep = sleep ?? Future<void>.delayed,
        _hashFrames = hashFrames ?? FrameHash.computeAll,
        _journal = journal;

  /// Canonical direct-download URL stored on synced `NewReferenceImages.remoteUrl`.
  static String downloadUrlForFileId(String fileId) =>
      'https://drive.google.com/uc?export=download&id=$fileId';

  /// Compresses with the quality the user chose when the upload runs.
  static DriveImageCompressor _compressAt(Future<DriveUploadQuality> Function()? uploadQuality) =>
      (rawBytes) async => compressForDriveUpload(
            rawBytes,
            quality: uploadQuality == null ? DriveUploadQuality.original : await uploadQuality(),
          );

  /// What goes to Drive for a frame: the file itself when its longest edge
  /// is at most [quality]'s `maxEdge` (no second round of JPEG loss, and a
  /// PNG stays lossless); otherwise a copy scaled down to that size as a JPEG
  /// at its `jpegQuality`. Either way its metadata goes (EXIF with GPS and
  /// camera, XMP, comments), since the Drive file is visible to anyone with
  /// the link and a frame can be the user's own photo; only the orientation
  /// is kept, or baked in when scaling. Undecodable bytes go as they are.
  static Future<Uint8List> compressForDriveUpload(
    Uint8List rawBytes, {
    DriveUploadQuality quality = DriveUploadQuality.original,
  }) {
    final maxEdge = quality.maxEdge;
    final jpegQuality = quality.jpegQuality;
    if (kIsWeb) {
      return Future.value(_encodeDriveJpeg(rawBytes, maxEdge, jpegQuality));
    }
    return Isolate.run(() => _encodeDriveJpeg(rawBytes, maxEdge, jpegQuality));
  }

  static Uint8List _encodeDriveJpeg(Uint8List rawBytes, int maxUploadDimension, int jpegQuality) {
    // The header is enough to know whether the file can go as it is.
    final info = _imageInfo(rawBytes);
    if (info != null && math.max(info.$1, info.$2) <= maxUploadDimension) return _stripFrameMetadata(rawBytes);
    final decoded = img.decodeImage(rawBytes);
    if (decoded == null) {
      return rawBytes;
    }
    final longest = decoded.width > decoded.height ? decoded.width : decoded.height;
    if (longest <= maxUploadDimension) return _stripFrameMetadata(rawBytes);
    // `copyResize` and `encodeJpg` carry the EXIF over, GPS included, so
    // bake the orientation into the pixels and drop the rest.
    final upright = img.bakeOrientation(decoded);
    final resized = upright.width >= upright.height
        ? img.copyResize(upright, width: maxUploadDimension, interpolation: img.Interpolation.average)
        : img.copyResize(upright, height: maxUploadDimension, interpolation: img.Interpolation.average);
    resized.exif = img.ExifData();
    resized.textData = null;
    return Uint8List.fromList(img.encodeJpg(resized, quality: jpegQuality));
  }

  /// A frame that goes up at its own size, without its metadata: JPEG, PNG
  /// and WebP lose it without re-encoding (orientation kept). Other formats,
  /// such as GIF, carry no EXIF and go as they are, and so do bytes that
  /// can't be decoded.
  static Uint8List _stripFrameMetadata(Uint8List rawBytes) {
    final isJpeg = rawBytes.length >= 4 && rawBytes[0] == 0xFF && rawBytes[1] == 0xD8;
    if (!isJpeg && !_isPng(rawBytes) && !_isWebp(rawBytes)) return rawBytes;
    try {
      return _stripTripPhotoMetadataLossless(rawBytes);
    } on FormatException {
      return rawBytes;
    }
  }

  /// Max edge and JPEG quality for opt-in downscaled user pilgrimage photos.
  static const int tripPhotoMaxDimension = 2048;
  static const int tripPhotoJpegQuality = 85;

  /// Prepares a user photo for Google Drive according to [quality]:
  /// - [TripPhotoUploadQuality.original] (default): keeps original resolution
  ///   and pixels while losslessly stripping privacy-sensitive metadata (EXIF
  ///   GPS/camera tags, XMP, IPTC, comments; preserving only Orientation 2..8).
  /// - [TripPhotoUploadQuality.downscaled]: bakes EXIF orientation upright,
  ///   downscales longest edge to at most [maxDimension], clears EXIF, and
  ///   encodes as JPEG at [jpegQuality].
  ///
  /// Throws [FormatException] on undecodable bytes.
  static Future<Uint8List> prepareTripPhotoForDrive(
    Uint8List rawBytes, {
    TripPhotoUploadQuality quality = TripPhotoUploadQuality.original,
    int maxDimension = tripPhotoMaxDimension,
    int jpegQuality = tripPhotoJpegQuality,
  }) {
    if (quality == TripPhotoUploadQuality.downscaled) {
      return compressTripPhotoForDrive(
        rawBytes,
        maxDimension: maxDimension,
        jpegQuality: jpegQuality,
      );
    }
    if (kIsWeb) {
      return Future.sync(() => _stripTripPhotoMetadataLossless(rawBytes));
    }
    return Isolate.run(() => _stripTripPhotoMetadataLossless(rawBytes));
  }

  /// Prepares an opt-in downscaled user photo for Google Drive: decodes, bakes
  /// EXIF orientation upright, downscales longest edge to at most [maxDimension],
  /// strips all EXIF, and encodes as JPEG at [jpegQuality].
  /// Throws [FormatException] on undecodable bytes.
  static Future<Uint8List> compressTripPhotoForDrive(
    Uint8List rawBytes, {
    int maxDimension = tripPhotoMaxDimension,
    int jpegQuality = tripPhotoJpegQuality,
  }) {
    if (kIsWeb) {
      return Future.sync(() => _encodeTripPhotoJpeg(rawBytes, maxDimension, jpegQuality));
    }
    return Isolate.run(() => _encodeTripPhotoJpeg(rawBytes, maxDimension, jpegQuality));
  }

  static Uint8List _stripTripPhotoMetadataLossless(Uint8List rawBytes) {
    if (rawBytes.length >= 4 && rawBytes[0] == 0xFF && rawBytes[1] == 0xD8) {
      final stripped = _stripJpegMetadataLossless(rawBytes);
      if (stripped != null) return stripped;
    } else if (_isPng(rawBytes)) {
      final stripped = _stripPngMetadataLossless(rawBytes);
      if (stripped != null) return stripped;
    } else if (_isWebp(rawBytes)) {
      final stripped = _stripWebpMetadataLossless(rawBytes);
      if (stripped != null) return stripped;
    }

    img.Image? decoded;
    try {
      decoded = img.decodeImage(rawBytes);
    } catch (_) {
      throw const FormatException('Unable to decode image bytes');
    }
    if (decoded == null) {
      throw const FormatException('Unable to decode image bytes');
    }
    final baked = img.bakeOrientation(decoded);
    baked.exif = img.ExifData();
    baked.textData = null;
    if (baked.hasAlpha) {
      return Uint8List.fromList(img.encodePng(baked));
    }
    return Uint8List.fromList(img.encodeJpg(baked, quality: 95));
  }

  static int? _parseTiffOrientation(Uint8List raw) {
    var tiff = raw;
    if (tiff.length >= 6 &&
        tiff[0] == 0x45 &&
        tiff[1] == 0x78 &&
        tiff[2] == 0x69 &&
        tiff[3] == 0x66 &&
        tiff[4] == 0x00 &&
        tiff[5] == 0x00) {
      tiff = Uint8List.sublistView(tiff, 6);
    }
    if (tiff.length < 8) return null;

    final bool le;
    if (tiff[0] == 0x49 && tiff[1] == 0x49 && tiff[2] == 0x2A && tiff[3] == 0x00) {
      le = true;
    } else if (tiff[0] == 0x4D && tiff[1] == 0x4D && tiff[2] == 0x00 && tiff[3] == 0x2A) {
      le = false;
    } else {
      return null;
    }

    int u16(int o) => le ? (tiff[o] | (tiff[o + 1] << 8)) : ((tiff[o] << 8) | tiff[o + 1]);
    int u32(int o) => le
        ? (tiff[o] | (tiff[o + 1] << 8) | (tiff[o + 2] << 16) | (tiff[o + 3] << 24))
        : ((tiff[o] << 24) | (tiff[o + 1] << 16) | (tiff[o + 2] << 8) | tiff[o + 3]);

    final ifd0 = u32(4);
    if (ifd0 < 8 || ifd0 + 2 > tiff.length) return null;
    final count = u16(ifd0);
    for (var i = 0; i < count; i++) {
      final entry = ifd0 + 2 + i * 12;
      if (entry + 12 > tiff.length) break;
      final tag = u16(entry);
      if (tag != 0x0112) continue;
      final type = u16(entry + 2);
      final valueCount = u32(entry + 4);
      if (type != 3 || valueCount < 1) return null;
      final value = u16(entry + 8);
      return (value >= 2 && value <= 8) ? value : null;
    }
    return null;
  }

  /// Minimal 26-byte little-endian TIFF block carrying only IFD0 Orientation (2..8).
  static Uint8List _minimalOrientationTiff(int orientation) => Uint8List.fromList([
        0x49, 0x49, 0x2A, 0x00, 0x08, 0x00, 0x00, 0x00, // TIFF LE header, IFD0 offset 8
        0x01, 0x00, // 1 entry
        0x12, 0x01, // tag 0x0112 (Orientation)
        0x03, 0x00, // type 3 (SHORT)
        0x01, 0x00, 0x00, 0x00, // count = 1
        orientation & 0xFF, 0x00, 0x00, 0x00, // value
        0x00, 0x00, 0x00, 0x00, // next IFD offset = 0
      ]);

  /// Minimal 36-byte JPEG APP1 Exif segment carrying only IFD0 Orientation (2..8).
  static Uint8List _minimalOrientationApp1(int orientation) => Uint8List.fromList([
        0xFF, 0xE1, // APP1
        0x00, 0x22, // segment length = 34
        0x45, 0x78, 0x69, 0x66, 0x00, 0x00, // "Exif\0\0"
        ..._minimalOrientationTiff(orientation),
      ]);

  static final List<int> _crc32Table = List<int>.generate(256, (n) {
    var c = n;
    for (var k = 0; k < 8; k++) {
      c = (c & 1) != 0 ? (0xEDB88320 ^ (c >>> 1)) : (c >>> 1);
    }
    return c;
  });

  static int _crc32(List<int> data) {
    var crc = 0xFFFFFFFF;
    for (final b in data) {
      crc = _crc32Table[(crc ^ b) & 0xFF] ^ (crc >>> 8);
    }
    return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF;
  }

  static Uint8List _minimalOrientationPngExifChunk(int orientation) {
    final tiff = _minimalOrientationTiff(orientation);
    final typeAndData = <int>[0x65, 0x58, 0x49, 0x66, ...tiff]; // 'eXIf' + 26-byte TIFF
    final crc = _crc32(typeAndData);
    return Uint8List.fromList([
      0x00, 0x00, 0x00, tiff.length,
      ...typeAndData,
      (crc >> 24) & 0xFF,
      (crc >> 16) & 0xFF,
      (crc >> 8) & 0xFF,
      crc & 0xFF,
    ]);
  }

  static Uint8List _minimalOrientationWebpExifChunk(int orientation) {
    final tiff = _minimalOrientationTiff(orientation); // 26 bytes (even)
    return Uint8List.fromList([
      0x45, 0x58, 0x49, 0x46, // 'EXIF'
      tiff.length & 0xFF,
      (tiff.length >> 8) & 0xFF,
      (tiff.length >> 16) & 0xFF,
      (tiff.length >> 24) & 0xFF,
      ...tiff,
    ]);
  }

  static int? _readJpegOrientation(Uint8List bytes) {
    if (bytes.length < 4 || bytes[0] != 0xFF || bytes[1] != 0xD8) return null;
    var pos = 2;
    while (pos < bytes.length) {
      if (bytes[pos] != 0xFF) return null;
      while (pos < bytes.length && bytes[pos] == 0xFF) {
        pos++;
      }
      if (pos >= bytes.length) return null;
      final marker = bytes[pos++];
      if (marker == 0x00) return null;
      if (marker == 0xDA || marker == 0xD9) return null;
      if ((marker >= 0xD0 && marker <= 0xD7) || marker == 0x01) continue;
      if (pos + 2 > bytes.length) return null;
      final segLen = (bytes[pos] << 8) | bytes[pos + 1];
      if (segLen < 2 || pos + segLen > bytes.length) return null;
      if (marker == 0xE1 && segLen >= 8) {
        final payload = Uint8List.sublistView(bytes, pos + 2, pos + segLen);
        if (payload[0] == 0x45 &&
            payload[1] == 0x78 &&
            payload[2] == 0x69 &&
            payload[3] == 0x66 &&
            payload[4] == 0x00 &&
            payload[5] == 0x00) {
          final parsed = _parseTiffOrientation(payload);
          if (parsed != null) return parsed;
        }
      }
      pos += segLen;
    }
    return null;
  }

  static bool _startsWithBytes(Uint8List bytes, int offset, List<int> prefix) {
    if (offset + prefix.length > bytes.length) return false;
    for (var i = 0; i < prefix.length; i++) {
      if (bytes[offset + i] != prefix[i]) return false;
    }
    return true;
  }

  static Uint8List? _stripJpegMetadataLossless(Uint8List bytes) {
    if (bytes.length < 4 || bytes[0] != 0xFF || bytes[1] != 0xD8) return null;
    final validOrientation = _readJpegOrientation(bytes);
    final out = BytesBuilder(copy: false)..add(const [0xFF, 0xD8]);
    var pos = 2;
    var orientationPending = validOrientation != null;
    var hasSof = false;

    void emitOrientationIfPending() {
      if (!orientationPending || validOrientation == null) return;
      orientationPending = false;
      out.add(_minimalOrientationApp1(validOrientation));
    }

    while (pos < bytes.length) {
      if (bytes[pos] != 0xFF) return null;
      while (pos < bytes.length && bytes[pos] == 0xFF) {
        pos++;
      }
      if (pos >= bytes.length) return null;
      final marker = bytes[pos++];
      if (marker == 0x00 || marker == 0xD9) return null;

      if ((marker >= 0xD0 && marker <= 0xD7) || marker == 0x01) {
        out.add([0xFF, marker]);
        continue;
      }

      if (pos + 2 > bytes.length) return null;
      final segLen = (bytes[pos] << 8) | bytes[pos + 1];
      if (segLen < 2 || pos + segLen > bytes.length) return null;

      if (marker == 0xDA) {
        if (!hasSof) return null;
        emitOrientationIfPending();
        out.add([0xFF, marker]);
        out.add(bytes.sublist(pos, pos + segLen));
        pos += segLen;

        final scanStart = pos;
        var foundMarkerPos = -1;
        var foundMarker = 0;
        while (pos < bytes.length) {
          if (bytes[pos] != 0xFF) {
            pos++;
            continue;
          }
          final ffStart = pos;
          while (pos < bytes.length && bytes[pos] == 0xFF) {
            pos++;
          }
          if (pos >= bytes.length) return null;
          final m = bytes[pos++];
          if (m == 0x00 || (m >= 0xD0 && m <= 0xD7)) {
            continue;
          }
          foundMarkerPos = ffStart;
          foundMarker = m;
          break;
        }
        if (foundMarkerPos < 0) return null;
        out.add(bytes.sublist(scanStart, foundMarkerPos));
        if (foundMarker == 0xD9) {
          out.add(const [0xFF, 0xD9]);
          return out.takeBytes();
        }
        pos = foundMarkerPos;
        continue;
      }

      if (marker == 0xFE) {
        pos += segLen;
        continue;
      }

      if (marker >= 0xE0 && marker <= 0xEF) {
        final payloadStart = pos + 2;
        final payloadLen = segLen - 2;
        if (marker == 0xE0 &&
            payloadLen >= 14 &&
            _startsWithBytes(bytes, payloadStart, const [0x4A, 0x46, 0x49, 0x46, 0x00])) {
          if (bytes[payloadStart + 12] != 0 || bytes[payloadStart + 13] != 0) {
            // Strip embedded JFIF RGB thumbnail while preserving JFIF header.
            out.add(const [0xFF, 0xE0, 0x00, 0x10]);
            out.add(bytes.sublist(payloadStart, payloadStart + 12));
            out.add(const [0x00, 0x00]);
          } else {
            out.add(const [0xFF, 0xE0]);
            out.add(bytes.sublist(pos, pos + segLen));
          }
          emitOrientationIfPending();
        } else if (marker == 0xE2 &&
            payloadLen >= 12 &&
            _startsWithBytes(bytes, payloadStart, const [0x49, 0x43, 0x43, 0x5F, 0x50, 0x52, 0x4F, 0x46, 0x49, 0x4C, 0x45, 0x00])) {
          emitOrientationIfPending();
          out.add(const [0xFF, 0xE2]);
          out.add(bytes.sublist(pos, pos + segLen));
        } else if (marker == 0xEE &&
            payloadLen >= 6 &&
            _startsWithBytes(bytes, payloadStart, const [0x41, 0x64, 0x6F, 0x62, 0x65, 0x00])) {
          emitOrientationIfPending();
          out.add(const [0xFF, 0xEE]);
          out.add(bytes.sublist(pos, pos + segLen));
        }
        pos += segLen;
        continue;
      }

      if (marker >= 0xC0 && marker <= 0xCF && marker != 0xC4 && marker != 0xC8 && marker != 0xCC) {
        hasSof = true;
      }
      emitOrientationIfPending();
      out.add([0xFF, marker]);
      out.add(bytes.sublist(pos, pos + segLen));
      pos += segLen;
    }
    return null;
  }

  static bool _isPng(Uint8List b) =>
      b.length >= 8 && b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47;

  static const _allowedPngChunks = {
    'IHDR',
    'PLTE',
    'IDAT',
    'IEND',
    'tRNS',
    'cHRM',
    'gAMA',
    'iCCP',
    'sBIT',
    'sRGB',
    'bKGD',
    'hIST',
    'pHYs',
    'acTL',
    'fcTL',
    'fdAT',
    'cICP',
    'mDCv',
    'cLLI',
  };

  static Uint8List? _stripPngMetadataLossless(Uint8List bytes) {
    const sig = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
    if (bytes.length < 8) return null;
    for (var i = 0; i < 8; i++) {
      if (bytes[i] != sig[i]) return null;
    }

    var pos = 8;
    var hasIhdr = false;
    var hasIdat = false;
    var hasIend = false;
    int? orientation;
    while (pos + 12 <= bytes.length) {
      final chunkLen = (bytes[pos] << 24) | (bytes[pos + 1] << 16) | (bytes[pos + 2] << 8) | bytes[pos + 3];
      if (chunkLen < 0 || chunkLen > 0x7FFFFFFF || pos + 12 + chunkLen > bytes.length) return null;
      final type = String.fromCharCodes(bytes.sublist(pos + 4, pos + 8));
      if (type == 'IHDR') {
        hasIhdr = true;
      } else if (type == 'IDAT') {
        hasIdat = true;
      } else if (type == 'eXIf' && orientation == null) {
        orientation = _parseTiffOrientation(Uint8List.sublistView(bytes, pos + 8, pos + 8 + chunkLen));
      }
      pos += 12 + chunkLen;
      if (type == 'IEND') {
        hasIend = true;
        break;
      }
    }
    if (!hasIhdr || !hasIdat || !hasIend) return null;

    final out = BytesBuilder(copy: false)..add(sig);
    pos = 8;
    while (pos + 12 <= bytes.length) {
      final chunkLen = (bytes[pos] << 24) | (bytes[pos + 1] << 16) | (bytes[pos + 2] << 8) | bytes[pos + 3];
      final type = String.fromCharCodes(bytes.sublist(pos + 4, pos + 8));
      final totalLen = 12 + chunkLen;
      if (_allowedPngChunks.contains(type)) {
        out.add(bytes.sublist(pos, pos + totalLen));
        if (type == 'IHDR' && orientation != null) {
          out.add(_minimalOrientationPngExifChunk(orientation));
        }
      }
      pos += totalLen;
      if (type == 'IEND') {
        return out.takeBytes();
      }
    }
    return null;
  }

  static bool _isWebp(Uint8List b) =>
      b.length >= 12 &&
      b[0] == 0x52 &&
      b[1] == 0x49 &&
      b[2] == 0x46 &&
      b[3] == 0x46 &&
      b[8] == 0x57 &&
      b[9] == 0x45 &&
      b[10] == 0x42 &&
      b[11] == 0x50;

  static const _allowedWebpChunks = {'VP8X', 'VP8 ', 'VP8L', 'ALPH', 'ANIM', 'ANMF', 'ICCP'};

  static Uint8List? _stripWebpMetadataLossless(Uint8List bytes) {
    if (!_isWebp(bytes)) return null;
    final riffSize = bytes[4] | (bytes[5] << 8) | (bytes[6] << 16) | (bytes[7] << 24);
    if (riffSize < 4 || 8 + riffSize > bytes.length) return null;
    final end = 8 + riffSize;

    var pos = 12;
    var hasVp8x = false;
    var hasImageChunk = false;
    int? orientation;
    while (pos + 8 <= end) {
      final fourCc = String.fromCharCodes(bytes.sublist(pos, pos + 4));
      final chunkSize =
          bytes[pos + 4] | (bytes[pos + 5] << 8) | (bytes[pos + 6] << 16) | (bytes[pos + 7] << 24);
      if (chunkSize < 0) return null;
      final payloadStart = pos + 8;
      final payloadEnd = payloadStart + chunkSize;
      if (payloadEnd > end) return null;
      if (fourCc == 'VP8X') hasVp8x = true;
      if (fourCc == 'VP8 ' || fourCc == 'VP8L' || fourCc == 'ANMF') hasImageChunk = true;
      if (fourCc == 'EXIF' && orientation == null) {
        orientation = _parseTiffOrientation(Uint8List.sublistView(bytes, payloadStart, payloadEnd));
      }
      final paddedEnd = payloadEnd + (chunkSize & 1);
      pos = paddedEnd <= end ? paddedEnd : end;
    }
    if (pos != end || !hasImageChunk) return null;
    if (orientation != null && !hasVp8x) return null;

    final out = BytesBuilder(copy: false)..add(bytes.sublist(0, 12));
    pos = 12;
    while (pos + 8 <= end) {
      final fourCc = String.fromCharCodes(bytes.sublist(pos, pos + 4));
      final chunkSize =
          bytes[pos + 4] | (bytes[pos + 5] << 8) | (bytes[pos + 6] << 16) | (bytes[pos + 7] << 24);
      final payloadStart = pos + 8;
      final payloadEnd = payloadStart + chunkSize;
      final needsPad = (chunkSize & 1) == 1;
      final paddedEnd = payloadEnd + (needsPad ? 1 : 0);

      if (_allowedWebpChunks.contains(fourCc)) {
        final copyEnd = paddedEnd <= end ? paddedEnd : payloadEnd;
        final chunk = Uint8List.fromList(bytes.sublist(pos, copyEnd));
        if (fourCc == 'VP8X' && chunkSize >= 10) {
          chunk[8] &= ~0x04; // Clear XMP bit.
          if (orientation != null) {
            chunk[8] |= 0x08; // Keep EXIF bit for minimal orientation chunk.
          } else {
            chunk[8] &= ~0x08;
          }
        }
        out.add(chunk);
        if (needsPad && paddedEnd > end) {
          out.add(const [0x00]);
        }
      }
      pos = paddedEnd <= end ? paddedEnd : end;
    }
    if (orientation != null && hasVp8x) {
      out.add(_minimalOrientationWebpExifChunk(orientation));
    }
    final result = out.takeBytes();
    final newRiffSize = result.length - 8;
    result[4] = newRiffSize & 0xFF;
    result[5] = (newRiffSize >> 8) & 0xFF;
    result[6] = (newRiffSize >> 16) & 0xFF;
    result[7] = (newRiffSize >> 24) & 0xFF;
    return result;
  }

  static Uint8List _encodeTripPhotoJpeg(Uint8List rawBytes, int maxDimension, int jpegQuality) {
    img.Image? decoded;
    try {
      decoded = img.decodeImage(rawBytes);
    } catch (_) {
      throw const FormatException('Unable to decode image bytes');
    }
    if (decoded == null) {
      throw const FormatException('Unable to decode image bytes');
    }
    final baked = img.bakeOrientation(decoded);
    final longest = math.max(baked.width, baked.height);
    final prepared = longest <= maxDimension
        ? baked
        : baked.width >= baked.height
            ? img.copyResize(baked, width: maxDimension, interpolation: img.Interpolation.linear)
            : img.copyResize(baked, height: maxDimension, interpolation: img.Interpolation.linear);
    // Strip all EXIF metadata (including GPS coordinates and camera info) before public link upload.
    prepared.exif = img.ExifData();
    return Uint8List.fromList(img.encodeJpg(prepared, quality: jpegQuality));
  }

  /// Width and height from an image's header, without decoding it.
  static (int, int)? _imageInfo(Uint8List bytes) {
    try {
      final info = img.findDecoderForData(bytes)?.startDecode(bytes);
      if (info == null || info.width <= 0 || info.height <= 0) return null;
      return (info.width, info.height);
    } catch (_) {
      return null;
    }
  }

  /// The MIME type and file extension of an image file, from its first bytes.
  /// Frames that go up as they are keep their own format.
  static (String, String) uploadType(Uint8List b) {
    if (b.length >= 8 && b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47) return ('image/png', 'png');
    if (b.length >= 12 && b[0] == 0x52 && b[1] == 0x49 && b[2] == 0x46 && b[3] == 0x46 &&
        b[8] == 0x57 && b[9] == 0x45 && b[10] == 0x42 && b[11] == 0x50) {
      return ('image/webp', 'webp');
    }
    if (b.length >= 6 && b[0] == 0x47 && b[1] == 0x49 && b[2] == 0x46) return ('image/gif', 'gif');
    return ('image/jpeg', 'jpg');
  }

  static Future<Uint8List?> _defaultReadFile(String path) async {
    try {
      if (kIsWeb || isRemoteOrMemoryUri(path)) {
        return await readMediaBytes(path);
      }
      final f = File(path);
      if (!await f.exists()) return null;
      return await f.readAsBytes();
    } catch (_) {
      return null;
    }
  }

  /// Counts local-only frames on [tripId]'s live stops (including place frames not
  /// yet copied with a URL) that have not been synced with a `remoteUrl` yet.
  Future<int> countTripLocalFrames(AppDatabase db, String tripId) async {
    final plan = await _buildSyncPlan(db, tripId, hashSynced: false);
    return plan.pendingCount;
  }

  /// Gets a Drive access token now, showing Google's consent if needed. Call
  /// it while the app is on screen before queueing a background upload, so
  /// the upload itself never has to prompt.
  Future<void> prepareToken() => _ensureToken(interactive: true);

  /// Uploads [rawBytes] to the user's Google Drive, readable by anyone with
  /// the link so trip collaborators can download it, and returns the
  /// resulting file metadata.
  ///
  /// With a [tripId] the file goes into the trip's link-shared folder (named
  /// after [tripTitle]) and inherits its sharing; it is shared on its own only
  /// if Drive doesn't report that. Without one it goes into [appFolderName]
  /// and is shared on its own.
  Future<GoogleDriveUploadedFile> uploadImageBytes({
    required Uint8List rawBytes,
    required String frameId,
    String? tripId,
    String? tripTitle,
    String? stopId,
    bool interactive = true,
    BackupCancel? cancel,
  }) async {
    final jpegBytes = await _compress(rawBytes);
    final String token;
    if (interactive) {
      token = await _ensureToken(interactive: true);
    } else {
      try {
        token = await _ensureToken(interactive: false);
      } catch (e) {
        throw DriveAuthRequiredException(e);
      }
    }
    return _runWithAuthRetry(token, (activeToken) async {
      final folderId = tripId == null
          ? await _ensureFolderId(activeToken, cancel: cancel)
          : await _ensureTripFolderId(activeToken, tripId, tripTitle, cancel: cancel);
      final (fileId: fileId, linkShared: linkShared) = await _multipartUpload(
        cancel: cancel,
        token: activeToken,
        folderId: folderId,
        fileName: 'frame_$frameId.${uploadType(jpegBytes).$2}',
        bytes: jpegBytes,
        appProperties: {
          'tripId': ?tripId,
          'stopId': ?stopId,
          'frameId': frameId,
        },
      );
      if (!linkShared) {
        try {
          await _grantAnyoneReaderPermission(activeToken, fileId, cancel: cancel);
        } catch (e) {
          // Avoid leaving private unshareable orphan files in Drive on permission failure.
          await _deleteDriveFileQuietly(activeToken, fileId);
          rethrow;
        }
      }
      return GoogleDriveUploadedFile(
        fileId: fileId,
        downloadUrl: downloadUrlForFileId(fileId),
      );
    });
  }

  /// Uploads a user pilgrimage photo to [tripId]'s shared Google Drive folder,
  /// tagged with `tripId` and `photoId` in `appProperties` for cleanup tracking.
  Future<GoogleDriveUploadedFile> uploadTripPhotoBytes({
    required Uint8List rawBytes,
    required String photoId,
    required String tripId,
    String? tripTitle,
    String? stopId,
    TripPhotoUploadQuality? quality,
    bool interactive = true,
    BackupCancel? cancel,
  }) async {
    final Uint8List prepared;
    if (_customTripPhotoCompressor != null) {
      prepared = await _customTripPhotoCompressor(rawBytes);
    } else {
      final effectiveQuality =
          quality ?? (await _tripPhotoQuality?.call()) ?? TripPhotoUploadQuality.original;
      prepared = await prepareTripPhotoForDrive(rawBytes, quality: effectiveQuality);
    }
    final token = await _tokenFor(interactive: interactive);
    return _runWithAuthRetry(token, (activeToken) async {
      final folderId = await _ensureTripFolderId(activeToken, tripId, tripTitle, cancel: cancel);
      final (fileId: fileId, linkShared: linkShared) = await _multipartUpload(
        cancel: cancel,
        token: activeToken,
        folderId: folderId,
        fileName: 'photo_$photoId.${uploadType(prepared).$2}',
        bytes: prepared,
        appProperties: {
          'tripId': tripId,
          'photoId': photoId,
          'stopId': ?stopId,
        },
      );
      if (!linkShared) {
        try {
          await _grantAnyoneReaderPermission(activeToken, fileId, cancel: cancel);
        } catch (_) {
          final deleted = await _deleteDriveFileQuietly(activeToken, fileId);
          if (!deleted) {
            await _journal?.recordPhotoFile(fileId, tripId);
          }
          rethrow;
        }
      }
      return GoogleDriveUploadedFile(
        fileId: fileId,
        downloadUrl: downloadUrlForFileId(fileId),
      );
    });
  }

  /// Reads [localPath], uploads compressed JPEG bytes to Google Drive, and attaches
  /// a synced `remoteUrl` row on [stopId] while marking the stop dirty.
  Future<NewReferenceImage> uploadNewStopFrame(
    AppDatabase db, {
    required String tripId,
    required String stopId,
    required String localPath,
    String? episode,
    bool interactive = true,
  }) async {
    final initialStop = await (db.select(db.stops)
          ..where((s) => s.id.equals(stopId) & s.tripId.equals(tripId) & s.deletedAt.isNull()))
        .getSingleOrNull();
    if (initialStop == null) {
      throw StateError('Stop not found or deleted: $stopId');
    }

    final bytes = await _readFile(localPath);
    if (bytes == null || bytes.isEmpty) {
      throw const GoogleDriveUploadException('Could not read the selected image file.');
    }
    final frameId = _uuid.v4();
    final uploaded = await uploadImageBytes(
      rawBytes: bytes,
      frameId: frameId,
      tripId: tripId,
      tripTitle: await _tripTitle(db, tripId),
      stopId: stopId,
      interactive: interactive,
    );

    final now = DateTime.now();
    try {
      await db.transaction(() async {
        final stop = await (db.select(db.stops)
              ..where((s) => s.id.equals(stopId) & s.tripId.equals(tripId) & s.deletedAt.isNull()))
            .getSingleOrNull();
        if (stop == null) {
          throw StateError('Stop not found or deleted: $stopId');
        }
        await db.into(db.newReferenceImages).insert(
              NewReferenceImagesCompanion.insert(
                id: frameId,
                placeKey: const Value(null),
                stopId: Value(stopId),
                localPath: Value(localPath),
                remoteUrl: Value(uploaded.downloadUrl),
                episode: Value(episode),
                source: const Value('Google Drive'),
                sourceUrl: Value(uploaded.downloadUrl),
              ),
            );
        await (db.update(db.stops)..where((s) => s.id.equals(stopId) & s.tripId.equals(tripId))).write(
          StopsCompanion(
            updatedAt: Value(now),
            syncStatus: const Value(1),
          ),
        );
      });
    } catch (_) {
      final tok = _cachedToken;
      if (tok != null) {
        await _deleteDriveFileQuietly(tok, uploaded.fileId);
      }
      rethrow;
    }
    await _journal?.recordFile(uploaded.fileId, tripId);
    return (await (db.select(db.newReferenceImages)..where((r) => r.id.equals(frameId))).getSingle());
  }

  /// Uploads all local-only frames on [tripId]'s live stops to the current user's
  /// Google Drive, writes back `remoteUrl`, and marks affected stops dirty so
  /// collaborators receive them on Firestore sync.
  ///
  /// When a local frame originates from a library place (`stopId == null`), the
  /// personal library row is left untouched and only a stop-scoped copy receives
  /// the link. Frames backed by identical image bytes upload once and reuse
  /// the link within the trip. A frame that is the same image as one already
  /// online at Anitabi ([OnlineFrameMatcher]) takes that link, with Anitabi's
  /// attribution, and isn't uploaded.
  ///
  /// Works on [uploadConcurrency] frames at a time. Each frame commits as soon
  /// as its link is known; on cancel or on the first error no new frame is
  /// started, the ones in flight finish and commit, and then it throws, so
  /// already-uploaded Drive files are never orphaned. A file uploaded for a
  /// stop deleted meanwhile, and used by no other frame, is deleted again.
  ///
  /// With [interactive] false (a background run, token fetched beforehand with
  /// [prepareToken]) it never shows Google's sign-in: an expired token that
  /// can't be refreshed silently throws [DriveAuthRequiredException].
  Future<DriveSyncSummary> syncTripLocalFrames(
    AppDatabase db, {
    required String tripId,
    BackupProgress? onProgress,
    BackupCancel? cancel,
    bool interactive = true,
  }) async {
    final plan = await _buildSyncPlan(db, tripId);
    if (plan.pendingCount == 0) {
      return const DriveSyncSummary(uploaded: 0, reused: 0, updatedStops: 0, skippedMissing: 0);
    }

    // Request Drive OAuth consent upfront before starting progress work.
    if (interactive) {
      await _ensureToken(interactive: true);
    } else {
      try {
        await _ensureToken(interactive: false);
      } catch (e) {
        throw DriveAuthRequiredException(e);
      }
    }

    final tripTitle = await _tripTitle(db, tripId);
    final matcher = await OnlineFrameMatcher.forStops(db, plan.stops, readFile: _readFile, hashAll: _hashFrames);

    var reused = 0;
    var linkedOnline = 0;
    var skippedMissing = 0;
    var done = 0;
    final touchedStopIds = <String>{};

    /// Links some frame was committed with, and Drive files uploaded in this
    /// run (link → file ID): a file whose link nobody committed is deleted.
    final committedUrls = <String>{};
    final uploadedFiles = <String, String>{};

    /// Links found online in this run → the Anitabi frame they belong to.
    final onlineSources = <String, OnlineFrameCandidate>{};

    /// The link for each image content and each file, known or on its way,
    /// so concurrent frames with the same image wait for one upload.
    final byHash = <String, Future<String>>{
      for (final e in plan.existingUrlByHash.entries) e.key: Future.value(e.value),
    };
    final byPath = <String, Future<_Resolved?>>{
      for (final e in plan.existingUrlByPath.entries) e.key: Future.value(_Resolved(e.value, _How.reused)),
    };

    _How howOf(String url) => onlineSources.containsKey(url) ? _How.online : _How.reused;

    Future<_Resolved?> resolve(_DriveFrameTask task) async {
      final bytes = await _readFile(task.frame.localPath!);
      if (bytes == null || bytes.isEmpty) return null;
      final hash = md5.convert(bytes).toString();
      final known = byHash[hash];
      if (known != null) {
        final url = await known;
        return _Resolved(url, howOf(url));
      }
      final completer = Completer<String>();
      completer.future.ignore();
      byHash[hash] = completer.future;
      try {
        final match = await matcher.match(bytes, stop: task.stop, animeLabelId: task.frame.animeLabelId);
        final _Resolved resolved;
        if (match != null) {
          onlineSources[match.url] = match.candidate;
          resolved = _Resolved(match.url, _How.online);
        } else {
          if (cancel?.isCancelled ?? false) throw const BackupCancelled();
          final res = await uploadImageBytes(
            rawBytes: bytes,
            frameId: task.frame.id,
            tripId: tripId,
            tripTitle: tripTitle,
            stopId: task.stop.id,
            interactive: interactive,
            cancel: cancel,
          );
          uploadedFiles[res.downloadUrl] = res.fileId;
          resolved = _Resolved(res.downloadUrl, _How.uploaded);
        }
        completer.complete(resolved.url);
        return resolved;
      } catch (e, st) {
        completer.completeError(e, st);
        rethrow;
      }
    }

    Future<bool> stopIsLive(String stopId) async =>
        await (db.select(db.stops)..where((s) => s.id.equals(stopId) & s.tripId.equals(tripId) & s.deletedAt.isNull()))
            .getSingleOrNull() !=
        null;

    Future<void> runTask(_DriveFrameTask task) async {
      if (!await stopIsLive(task.stop.id)) return;
      final localPath = task.frame.localPath!;
      final _Resolved? resolved;
      final pending = byPath[localPath];
      if (pending != null) {
        final r = await pending;
        // Another frame did the work for this file.
        resolved = r == null ? null : _Resolved(r.url, howOf(r.url));
      } else {
        final mine = resolve(task);
        byPath[localPath] = mine;
        resolved = await mine;
      }
      if (resolved == null) {
        skippedMissing++;
        return;
      }

      final remoteUrl = resolved.url;
      final online = onlineSources[remoteUrl]?.frame;
      final now = DateTime.now();
      final committed = await db.transaction(() async {
        if (!await stopIsLive(task.stop.id)) return false;

        if (task.frame.stopId != null) {
          // Stop-owned frame: targeted update preserves localPath and metadata.
          // A link from Anitabi brings Anitabi's attribution (CC BY-NC-SA)
          // when the frame doesn't say where it's from.
          final takeAttribution =
              online != null && (task.frame.source?.trim().isEmpty ?? true) && (task.frame.sourceUrl?.trim().isEmpty ?? true);
          await (db.update(db.newReferenceImages)..where((r) => r.id.equals(task.frame.id))).write(
            NewReferenceImagesCompanion(
              remoteUrl: Value(remoteUrl),
              source: takeAttribution ? Value(online.source ?? 'Anitabi') : const Value.absent(),
              sourceUrl: takeAttribution ? Value(online.sourceUrl) : const Value.absent(),
            ),
          );
        } else {
          // Place-owned frame: leave the personal library row untouched; insert
          // a URL-backed copy scoped strictly to this trip stop.
          final stopRows = await (db.select(db.newReferenceImages)
                ..where((r) => r.stopId.equals(task.stop.id)))
              .get();
          final alreadyOnStop = stopRows.any(
            (r) => r.remoteUrl == remoteUrl || (r.localPath == localPath && localPath.isNotEmpty),
          );
          if (!alreadyOnStop) {
            await db.into(db.newReferenceImages).insert(
                  NewReferenceImagesCompanion.insert(
                    id: _uuid.v4(),
                    placeKey: const Value(null),
                    stopId: Value(task.stop.id),
                    localPath: Value(localPath),
                    remoteUrl: Value(remoteUrl),
                    animeLabelId: Value(task.frame.animeLabelId),
                    episode: Value(task.frame.episode),
                    timestampS: Value(task.frame.timestampS),
                    source: Value(task.frame.source ?? online?.source ?? (online != null ? 'Anitabi' : 'Google Drive')),
                    sourceUrl: Value(task.frame.sourceUrl ?? online?.sourceUrl ?? remoteUrl),
                    lat: Value(task.frame.lat),
                    lng: Value(task.frame.lng),
                    note: Value(task.frame.note),
                    heading: Value(task.frame.heading),
                  ),
                );
          }
        }

        await (db.update(db.stops)..where((s) => s.id.equals(task.stop.id) & s.tripId.equals(tripId))).write(
          StopsCompanion(
            updatedAt: Value(now),
            syncStatus: const Value(1),
          ),
        );
        return true;
      });
      if (!committed) return;

      committedUrls.add(remoteUrl);
      final uploadedFileId = uploadedFiles[remoteUrl];
      if (uploadedFileId != null) await _journal?.recordFile(uploadedFileId, tripId);
      touchedStopIds.add(task.stop.id);
      switch (resolved.how) {
        case _How.online:
          linkedOnline++;
        case _How.reused:
          reused++;
        case _How.uploaded:
          break; // counted from uploadedFiles at the end
      }
    }

    onProgress?.call(0, plan.pendingCount);

    var next = 0;
    Object? failure;
    StackTrace? failureStack;
    bool cancelled() => cancel?.isCancelled ?? false;

    Future<void> worker() async {
      while (failure == null && !cancelled() && next < plan.tasks.length) {
        final task = plan.tasks[next++];
        try {
          await runTask(task);
        } catch (e, st) {
          failure ??= e;
          failureStack ??= st;
          return;
        }
        done++;
        onProgress?.call(done, plan.pendingCount);
      }
    }

    try {
      await Future.wait([
        for (var i = 0; i < math.min(uploadConcurrency, plan.tasks.length); i++) worker(),
      ]);
    } finally {
      // Uploaded for a stop deleted meanwhile (or a commit that failed), and
      // used by no other frame.
      final tok = _cachedToken;
      for (final e in uploadedFiles.entries) {
        if (!committedUrls.contains(e.key) && tok != null) await _deleteDriveFileQuietly(tok, e.value);
      }
    }

    if (failure != null) Error.throwWithStackTrace(failure!, failureStack!);
    if (cancelled() && next < plan.tasks.length) throw const BackupCancelled();

    return DriveSyncSummary(
      uploaded: uploadedFiles.keys.where(committedUrls.contains).length,
      reused: reused,
      updatedStops: touchedStopIds.length,
      skippedMissing: skippedMissing,
      linkedOnline: linkedOnline,
    );
  }

  Future<String?> _tripTitle(AppDatabase db, String tripId) async =>
      (await (db.select(db.trips)..where((t) => t.id.equals(tripId))).getSingleOrNull())?.title;

  /// [hashSynced] reads every already-synced file to find identical bytes;
  /// counting doesn't need that.
  Future<_TripDriveSyncPlan> _buildSyncPlan(AppDatabase db, String tripId, {bool hashSynced = true}) async {
    final liveStops = await (db.select(db.stops)
          ..where((s) => s.tripId.equals(tripId) & s.deletedAt.isNull()))
        .get();
    if (liveStops.isEmpty) {
      return const _TripDriveSyncPlan(stops: [], tasks: [], existingUrlByPath: {}, existingUrlByHash: {});
    }

    final stopIds = {for (final s in liveStops) s.id};
    final placeKeys = {for (final s in liveStops) s.placeKey};

    final stopFrames = await (db.select(db.newReferenceImages)..where((r) => r.stopId.isIn(stopIds))).get();
    final placeFrames = await (db.select(db.newReferenceImages)..where((r) => r.placeKey.isIn(placeKeys))).get();

    final existingUrlByPath = <String, String>{};
    final existingUrlByHash = <String, String>{};
    final hashedPaths = <String>{};
    for (final f in stopFrames) {
      final path = f.localPath;
      final url = f.remoteUrl;
      if (path != null && path.isNotEmpty && url != null && url.isNotEmpty) {
        existingUrlByPath.putIfAbsent(path, () => url);
        if (hashSynced && hashedPaths.add(path)) {
          final bytes = await _readFile(path);
          if (bytes != null && bytes.isNotEmpty) {
            final hash = md5.convert(bytes).toString();
            existingUrlByHash.putIfAbsent(hash, () => url);
          }
        }
      }
    }

    final framesByStop = <String, List<NewReferenceImage>>{};
    final syncedPathsByStop = <String, Set<String>>{};
    for (final f in stopFrames) {
      final sid = f.stopId;
      if (sid == null) continue;
      if (isLocalOnlyFrame(f)) {
        framesByStop.putIfAbsent(sid, () => []).add(f);
      } else if (f.localPath != null && f.localPath!.isNotEmpty && (f.remoteUrl?.isNotEmpty ?? false)) {
        syncedPathsByStop.putIfAbsent(sid, () => {}).add(f.localPath!);
      }
    }

    final placeFramesByKey = <String, List<NewReferenceImage>>{};
    for (final f in placeFrames) {
      if (f.placeKey != null && isLocalOnlyFrame(f)) {
        placeFramesByKey.putIfAbsent(f.placeKey!, () => []).add(f);
      }
    }

    final tasks = <_DriveFrameTask>[];
    for (final stop in liveStops) {
      final seenLocalPaths = <String>{...?syncedPathsByStop[stop.id]};
      for (final f in [...?framesByStop[stop.id], ...?placeFramesByKey[stop.placeKey]]) {
        final path = f.localPath!;
        if (f.stopId == null && seenLocalPaths.contains(path)) continue;
        seenLocalPaths.add(path);
        tasks.add(_DriveFrameTask(stop: stop, frame: f));
      }
    }

    return _TripDriveSyncPlan(
      stops: liveStops,
      tasks: tasks,
      existingUrlByPath: existingUrlByPath,
      existingUrlByHash: existingUrlByHash,
    );
  }

  /// The files and folders the app created in this user's Drive, trashed ones
  /// included (a trashed file stays readable by link until it is deleted),
  /// optionally only those for [tripId]. With `drive.file` Drive lists only
  /// files this app created or opened; anything else that shows up is skipped
  /// unless it carries the app's own markers (a frame ID or trip ID app
  /// property, or the top folder's name).
  Future<List<DriveAppFile>> listAppFiles({String? tripId, bool interactive = false, BackupCancel? cancel}) async {
    final token = await _tokenFor(interactive: interactive);
    return _runWithAuthRetry(token, (activeToken) async {
      final out = <DriveAppFile>[];
      String? pageToken;
      do {
        final uri = Uri.parse('$_driveApi/files').replace(
          queryParameters: {
            if (tripId != null) 'q': "appProperties has { key='tripId' and value='${_quote(tripId)}' }",
            'fields': 'nextPageToken,files(id,name,mimeType,appProperties)',
            'spaces': 'drive',
            'pageSize': '1000',
            'pageToken': ?pageToken,
          },
        );
        final res = await _sendWithRetry(
          () => _client.get(uri, headers: {'Authorization': 'Bearer $activeToken'}).timeout(const Duration(seconds: 20)),
          cancel: cancel,
        );
        _throwIfError(res, 'Failed to list the frames on Google Drive');
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        for (final raw in (json['files'] as List?) ?? const []) {
          if (raw is! Map) continue;
          final id = raw['id'] as String?;
          if (id == null || id.isEmpty) continue;
          final props = raw['appProperties'] is Map ? raw['appProperties'] as Map : const {};
          final file = DriveAppFile(
            id: id,
            name: raw['name'] as String? ?? '',
            isFolder: raw['mimeType'] == _folderMime,
            tripId: props['tripId'] as String?,
            frameId: props['frameId'] as String?,
            photoId: props['photoId'] as String?,
          );
          if (file.frameId != null ||
              file.photoId != null ||
              (file.isFolder && (file.tripId != null || file.isAppFolder))) {
            out.add(file);
          }
        }
        pageToken = json['nextPageToken'] as String?;
      } while (pageToken != null && pageToken.isNotEmpty);
      return out;
    });
  }

  /// Whether [fileId]'s link is gone for everyone: Drive answers 404 (or
  /// 410) to an anonymous request for it. Only the first byte is asked for.
  /// Anything else, such as the image, a quota page, or no network, counts
  /// as still there.
  Future<bool> isPublicLinkGone(String fileId) async {
    try {
      final req = http.Request('GET', Uri.parse(downloadUrlForFileId(fileId)))..headers['Range'] = 'bytes=0-0';
      final res = await _client.send(req).timeout(const Duration(seconds: 15));
      unawaited(res.stream.listen(null).cancel());
      return res.statusCode == 404 || res.statusCode == 410;
    } catch (_) {
      return false;
    }
  }

  /// Permanently deletes [fileId] (a folder with everything of this user's
  /// in it). Not trashed: Drive keeps a trashed file readable by everyone it
  /// was shared with until it is deleted for good.
  Future<DriveDeleteOutcome> deleteDriveFile(String fileId, {bool interactive = false, BackupCancel? cancel}) async {
    final token = await _tokenFor(interactive: interactive);
    return _runWithAuthRetry(token, (activeToken) async {
      final res = await _sendWithRetry(
        () => _client
            .delete(Uri.parse('$_driveApi/files/$fileId'), headers: {'Authorization': 'Bearer $activeToken'})
            .timeout(const Duration(seconds: 15)),
        cancel: cancel,
      );
      if (res.statusCode == 404) return DriveDeleteOutcome.notFound;
      if (res.statusCode == 403 && !_isRateLimit(res)) return DriveDeleteOutcome.forbidden;
      _throwIfError(res, 'Failed to delete a frame from Google Drive');
      return DriveDeleteOutcome.deleted;
    });
  }

  /// A 403 that means "slow down" rather than "not allowed".
  static bool _isRateLimit(http.Response res) =>
      res.body.contains('rateLimitExceeded') || res.body.contains('userRateLimitExceeded');

  /// A token for a call; without [interactive], one that never shows
  /// Google's sign-in (else [DriveAuthRequiredException]).
  Future<String> _tokenFor({required bool interactive}) async {
    if (interactive) return _ensureToken(interactive: true);
    try {
      return await _ensureToken(interactive: false);
    } on DriveAuthRequiredException {
      rethrow;
    } catch (e) {
      throw DriveAuthRequiredException(e);
    }
  }

  Future<String> _ensureToken({required bool interactive}) async {
    final refreshing = _refreshingToken;
    if (refreshing != null) return refreshing;
    final token = _cachedToken ?? await _fetchToken(interactive: interactive);
    _cachedToken = token;
    return token;
  }

  Future<String> _fetchToken({required bool interactive}) =>
      interactive ? _getToken(interactive: true) : _getToken(interactive: false).timeout(silentTokenTimeout);

  /// A new token after [staleToken] got a 401, fetched once for all the
  /// uploads in flight: whoever comes second gets the same one.
  Future<String> _refreshAfter401(String staleToken) {
    final current = _cachedToken;
    if (current != null && current != staleToken) return Future.value(current);
    return _refreshingToken ??= () async {
      try {
        _cachedToken = null;
        // Possibly another account now: look its folders up again.
        _rootFolder = null;
        _tripFolders.clear();
        final String refreshed;
        try {
          refreshed = await _fetchToken(interactive: false);
        } catch (refreshError) {
          throw DriveAuthRequiredException(refreshError);
        }
        _cachedToken = refreshed;
        return refreshed;
      } finally {
        _refreshingToken = null;
      }
    }();
  }

  Future<T> _runWithAuthRetry<T>(String initialToken, Future<T> Function(String token) op) async {
    try {
      return await op(initialToken);
    } on GoogleDriveUploadException catch (e) {
      if (e.statusCode != 401) rethrow;
      final refreshed = await _refreshAfter401(initialToken);
      try {
        return await op(refreshed);
      } on GoogleDriveUploadException catch (again) {
        if (again.statusCode == 401) {
          _cachedToken = null;
          throw DriveAuthRequiredException(again);
        }
        rethrow;
      }
    }
  }

  static bool _isRetryableStatus(int code) => code == 429 || code == 500 || code == 502 || code == 503 || code == 504;

  static bool _isNetworkError(Object e) => e is IOException || e is http.ClientException || e is TimeoutException;

  /// Sends a request to a Google endpoint, retrying after [retryDelays] when
  /// the connection drops (e.g. "Software caused connection abort" as the
  /// phone sleeps) or Google answers 429/5xx.
  Future<http.Response> _sendWithRetry(Future<http.Response> Function() send, {BackupCancel? cancel}) async {
    for (var attempt = 0;; attempt++) {
      final canRetry = attempt < retryDelays.length;
      try {
        final res = await send();
        if (!canRetry || !_isRetryableStatus(res.statusCode)) return res;
        debugPrint('[GoogleDriveFrameService] HTTP ${res.statusCode}; retrying');
      } catch (e) {
        if (cancel?.isCancelled ?? false) throw const BackupCancelled();
        if (!canRetry || !_isNetworkError(e)) rethrow;
        debugPrint('[GoogleDriveFrameService] $e; retrying');
      }
      if (cancel?.isCancelled ?? false) throw const BackupCancelled();
      await _sleep(retryDelays[attempt]);
      if (cancel?.isCancelled ?? false) throw const BackupCancelled();
    }
  }

  /// The app's top folder, [appFolderName] (looked up or created once).
  Future<String> _ensureFolderId(String token, {BackupCancel? cancel}) {
    final known = _rootFolder;
    if (known != null) return known;
    final lookup = _findOrCreateRootFolder(token, cancel: cancel);
    _rootFolder = lookup;
    lookup.then((_) {}, onError: (Object _) {
      if (identical(_rootFolder, lookup)) _rootFolder = null;
    });
    return lookup;
  }

  /// [tripId]'s folder inside the app's folder, shared "anyone with the link
  /// can view" (looked up or created once).
  Future<String> _ensureTripFolderId(String token, String tripId, String? tripTitle, {BackupCancel? cancel}) {
    final known = _tripFolders[tripId];
    if (known != null) return known;
    final lookup = _findOrCreateTripFolder(token, tripId, tripTitle, cancel: cancel);
    _tripFolders[tripId] = lookup;
    lookup.then((_) {}, onError: (Object _) {
      if (identical(_tripFolders[tripId], lookup)) _tripFolders.remove(tripId);
    });
    return lookup;
  }

  Future<String> _findOrCreateRootFolder(String token, {BackupCancel? cancel}) async {
    const query = "name = '$appFolderName' and mimeType = '$_folderMime' and trashed = false";
    final found = await _findFolder(token, query, cancel: cancel);
    if (found != null) return found.id;
    return _createFolder(token, {'name': appFolderName, 'mimeType': _folderMime}, cancel: cancel);
  }

  /// Found by its `tripId` app property, so renaming the trip (or the folder)
  /// doesn't matter. `drive.file` lets the app see and share the folders and
  /// files it created, on any of the user's devices.
  Future<String> _findOrCreateTripFolder(String token, String tripId, String? tripTitle, {BackupCancel? cancel}) async {
    final rootId = await _ensureFolderId(token, cancel: cancel);
    final query = "'${_quote(rootId)}' in parents and mimeType = '$_folderMime' and "
        "appProperties has { key='tripId' and value='${_quote(tripId)}' } and trashed = false";
    final found = await _findFolder(token, query, cancel: cancel);
    if (found != null) {
      // Created by an earlier run whose sharing step failed, or unshared by
      // hand: share it (again).
      if (!found.linkShared) await _grantAnyoneReaderPermission(token, found.id, cancel: cancel);
      await _journal?.recordFolder(found.id, tripId);
      return found.id;
    }
    final title = tripTitle?.trim() ?? '';
    final name = title.isEmpty || title == appFolderName ? 'Trip $tripId' : title;
    final folderId = await _createFolder(
      token,
      {
        'name': name,
        'mimeType': _folderMime,
        'parents': [rootId],
        'appProperties': {'tripId': tripId},
      },
      cancel: cancel,
    );
    try {
      await _grantAnyoneReaderPermission(token, folderId, cancel: cancel);
    } catch (_) {
      // An unshared trip folder would make every upload into it unreadable.
      await _deleteDriveFileQuietly(token, folderId);
      rethrow;
    }
    await _journal?.recordFolder(folderId, tripId);
    return folderId;
  }

  /// Escapes [value] for a single-quoted string in a Drive search query.
  static String _quote(String value) => value.replaceAll(r'\', r'\\').replaceAll("'", r"\'");

  Future<({String id, bool linkShared})?> _findFolder(String token, String query, {BackupCancel? cancel}) async {
    final searchUri = Uri.parse('$_driveApi/files').replace(
      queryParameters: {
        'q': query,
        'fields': 'files(id,permissions(type,role))',
        'spaces': 'drive',
        'pageSize': '1',
      },
    );
    final searchRes = await _sendWithRetry(
      () => _client.get(searchUri, headers: {'Authorization': 'Bearer $token'}).timeout(const Duration(seconds: 15)),
      cancel: cancel,
    );
    _throwIfError(searchRes, 'Failed to look up Google Drive folder');
    final searchJson = jsonDecode(searchRes.body) as Map<String, dynamic>;
    final files = (searchJson['files'] as List?) ?? const [];
    if (files.isEmpty) return null;
    final file = files.first as Map;
    final id = file['id'] as String?;
    if (id == null || id.isEmpty) return null;
    return (id: id, linkShared: _anyoneCanRead(file['permissions']));
  }

  Future<String> _createFolder(String token, Map<String, Object> metadata, {BackupCancel? cancel}) async {
    final createRes = await _sendWithRetry(
      () => _client
          .post(
            Uri.parse('$_driveApi/files?fields=id'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json; charset=UTF-8',
            },
            body: jsonEncode(metadata),
          )
          .timeout(const Duration(seconds: 15)),
      cancel: cancel,
    );
    _throwIfError(createRes, 'Failed to create Google Drive folder');
    final createJson = jsonDecode(createRes.body) as Map<String, dynamic>;
    final folderId = createJson['id'] as String?;
    if (folderId == null || folderId.isEmpty) {
      throw const GoogleDriveUploadException('Google Drive returned an empty folder ID.');
    }
    return folderId;
  }

  /// Whether a Drive `permissions` list lets anyone with the link read.
  static bool _anyoneCanRead(Object? permissions) =>
      permissions is List &&
      permissions.any(
        (p) => p is Map && p['type'] == 'anyone' && const {'reader', 'commenter', 'writer'}.contains(p['role']),
      );

  /// Uploads [bytes] as a new file in [folderId]. [linkShared] tells whether
  /// Drive reports the file readable by anyone with the link already
  /// (inherited from the folder); if not, the caller shares it on its own.
  Future<({String fileId, bool linkShared})> _multipartUpload({
    BackupCancel? cancel,
    required String token,
    required String folderId,
    required String fileName,
    required Uint8List bytes,
    required Map<String, String> appProperties,
  }) async {
    final boundary = 'trip_planner_${_uuid.v4().replaceAll('-', '')}';
    final metaJson = jsonEncode({
      'name': fileName,
      'parents': [folderId],
      'appProperties': appProperties,
    });

    final builder = BytesBuilder(copy: false)
      ..add(utf8.encode('--$boundary\r\nContent-Type: application/json; charset=UTF-8\r\n\r\n'))
      ..add(utf8.encode(metaJson))
      ..add(utf8.encode('\r\n--$boundary\r\nContent-Type: ${uploadType(bytes).$1}\r\n\r\n'))
      ..add(bytes)
      ..add(utf8.encode('\r\n--$boundary--\r\n'));
    final payload = builder.takeBytes();

    final limit = _uploadTimeout(payload.length);
    final res = await _sendWithRetry(
      () async {
        // Cancel, or running out of time, aborts the request itself: it
        // doesn't keep sending in the background next to its retry.
        final abort = Completer<void>();
        void stop() {
          if (!abort.isCompleted) abort.complete();
        }

        cancel?.onCancel(stop);
        final timer = Timer(limit, stop);
        try {
          final req = http.AbortableRequest(
            'POST',
            Uri.parse('$_driveUploadApi/files?uploadType=multipart&fields=id,permissions(type,role)'),
            abortTrigger: abort.future,
          )
            ..headers['Authorization'] = 'Bearer $token'
            ..headers['Content-Type'] = 'multipart/related; boundary=$boundary'
            ..bodyBytes = payload;
          final streamed = await _client.send(req).timeout(limit + const Duration(seconds: 5));
          return await http.Response.fromStream(streamed).timeout(const Duration(seconds: 30));
        } finally {
          timer.cancel();
          stop();
        }
      },
      cancel: cancel,
    );
    _throwIfError(res, 'Failed to upload frame image to Google Drive');
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final id = body['id'] as String?;
    if (id == null || id.isEmpty) {
      throw const GoogleDriveUploadException('Google Drive upload returned no file ID.');
    }
    return (fileId: id, linkShared: _anyoneCanRead(body['permissions']));
  }

  Future<void> _grantAnyoneReaderPermission(String token, String fileId, {BackupCancel? cancel}) async {
    final res = await _sendWithRetry(
      () => _client
          .post(
            Uri.parse('$_driveApi/files/$fileId/permissions'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json; charset=UTF-8',
            },
            body: jsonEncode({'role': 'reader', 'type': 'anyone'}),
          )
          .timeout(const Duration(seconds: 15)),
      cancel: cancel,
    );
    _throwIfError(res, 'Failed to create a shareable link in Google Drive');
  }

  Future<bool> _deleteDriveFileQuietly(String token, String fileId) async {
    try {
      final res = await _client
          .delete(
            Uri.parse('$_driveApi/files/$fileId'),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(const Duration(seconds: 10));
      return (res.statusCode >= 200 && res.statusCode < 300) || res.statusCode == 404;
    } catch (_) {
      return false;
    }
  }

  void _throwIfError(http.Response res, String action) {
    if (res.statusCode >= 200 && res.statusCode < 300) return;
    throw GoogleDriveUploadException('$action (HTTP ${res.statusCode}).', statusCode: res.statusCode);
  }
}

class _TripDriveSyncPlan {
  final List<Stop> stops;
  final List<_DriveFrameTask> tasks;
  final Map<String, String> existingUrlByPath;
  final Map<String, String> existingUrlByHash;

  const _TripDriveSyncPlan({
    required this.stops,
    required this.tasks,
    required this.existingUrlByPath,
    required this.existingUrlByHash,
  });

  int get pendingCount => tasks.length;
}

class _DriveFrameTask {
  final Stop stop;
  final NewReferenceImage frame;

  const _DriveFrameTask({
    required this.stop,
    required this.frame,
  });
}

enum _How { uploaded, reused, online }

/// The link a frame gets, and how it came by it.
class _Resolved {
  final String url;
  final _How how;

  const _Resolved(this.url, this.how);
}
