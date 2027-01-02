import 'dart:isolate';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import '../models/vlm_poi_extraction.dart';

/// Maximum accepted raw input size (25 MB) before decoding.
const int vlmMaxRawImageBytes = 25 * 1024 * 1024;

/// Decodes, bakes EXIF orientation, downscales to [maxEdge] when larger, and
/// re-encodes as clean JPEG bytes so EXIF/GPS metadata and appended trailers
/// (e.g. Motion Photo MP4 bytes after EOI) are never uploaded to the VLM API.
Uint8List prepareVlmImageBytes(
  Uint8List rawBytes, {
  int maxEdge = 1280,
  int jpegQuality = 85,
}) {
  if (rawBytes.isEmpty) {
    throw const VlmException(VlmErrorKind.invalidImage, 'Image data is empty.');
  }
  if (rawBytes.length > vlmMaxRawImageBytes) {
    throw const VlmException(VlmErrorKind.invalidImage, 'Image exceeds the 25 MB limit.');
  }

  img.Image? decoded;
  try {
    decoded = img.decodeImage(rawBytes);
  } catch (_) {
    decoded = null;
  }
  if (decoded == null) {
    throw const VlmException(VlmErrorKind.invalidImage, 'Could not decode image bytes.');
  }

  var oriented = img.bakeOrientation(decoded);
  final longest = math.max(oriented.width, oriented.height);
  if (longest > maxEdge) {
    if (oriented.width >= oriented.height) {
      oriented = img.copyResize(oriented, width: maxEdge, interpolation: img.Interpolation.average);
    } else {
      oriented = img.copyResize(oriented, height: maxEdge, interpolation: img.Interpolation.average);
    }
  }

  // `image` carries EXIF (including GPS) across `bakeOrientation`/`copyResize`
  // into `encodeJpg`, so clear all metadata explicitly before encoding.
  oriented.exif = img.ExifData();
  oriented.iccProfile = null;
  oriented.textData = null;
  return Uint8List.fromList(img.encodeJpg(oriented, quality: jpegQuality));
}

/// Runs [prepareVlmImageBytes] off the UI isolate on native platforms, and
/// directly on Web (`Isolate.run` throws `UnsupportedError` on Web `--wasm`).
Future<Uint8List> prepareVlmImageAsync(
  Uint8List rawBytes, {
  int maxEdge = 1280,
  int jpegQuality = 85,
}) {
  if (kIsWeb) {
    return Future<Uint8List>.value(
      prepareVlmImageBytes(rawBytes, maxEdge: maxEdge, jpegQuality: jpegQuality),
    );
  }
  return Isolate.run(() => prepareVlmImageBytes(rawBytes, maxEdge: maxEdge, jpegQuality: jpegQuality));
}
