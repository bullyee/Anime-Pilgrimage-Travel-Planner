import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Thrown when all configured model mirrors fail to deliver a valid
/// `isnet-anime.onnx` binary matching size and checksum constraints.
class IsnetModelDownloadException implements Exception {
  final String message;
  final List<Object> errors;

  const IsnetModelDownloadException(this.message, [this.errors = const []]);

  @override
  String toString() => errors.isEmpty
      ? 'IsnetModelDownloadException: $message'
      : 'IsnetModelDownloadException: $message (${errors.join('; ')})';
}

/// Manages the on-device copy of the isnet-anime ONNX model.
///
/// The model is ~176 MB — too large to commit (GitHub rejects >100 MB) and
/// wasteful to bundle into every build. Instead we fetch it once, on first use,
/// from configured mirrors / the public rembg release and cache it under the
/// app's support directory after streaming checksum verification. Subsequent
/// runs load it straight from disk; offline users who haven't fetched it yet
/// fall back to the ML Kit engine.
class IsnetModelStore {
  /// Public, stable source for the anime-tuned ISNet weights (rembg release).
  static const String modelUrl =
      'https://github.com/danielgatis/rembg/releases/download/v0.0.0/isnet-anime.onnx';

  /// Official MD5 digest of `isnet-anime.onnx` published by `danielgatis/rembg`
  /// (`dis_anime.py`, 176,069,933 bytes).
  static const String officialModelMd5 = '6f184e756bb3bd901c8849220a83e38e';

  static const String _fileName = 'isnet-anime.onnx';

  /// A complete download is ~176 MB. Anything well below this is a truncated
  /// transfer or an HTML error page masquerading as the file — reject it so we
  /// never hand a corrupt blob to ONNX Runtime.
  static const int defaultMinValidBytes = 100 * 1024 * 1024;

  final List<String> modelUrls;
  final String? expectedMd5;
  final String? expectedSha256;
  final int minValidBytes;
  final Duration requestTimeout;
  final http.Client? _client;
  final Future<Directory> Function() _supportDir;

  IsnetModelStore({
    List<String>? modelUrls,
    String? expectedMd5 = _unsetDigest,
    String? expectedSha256,
    this.minValidBytes = defaultMinValidBytes,
    this.requestTimeout = const Duration(seconds: 45),
    http.Client? client,
    Future<Directory> Function()? supportDir,
  })  : modelUrls = List<String>.unmodifiable(
          modelUrls ?? defaultModelUrls(),
        ),
        expectedMd5 = _resolveExpectedMd5(
          expectedMd5: expectedMd5,
          expectedSha256: expectedSha256,
          explicitUrls: modelUrls,
        ),
        expectedSha256 = _resolveExpectedSha256(expectedSha256),
        _client = client,
        _supportDir = supportDir ?? getApplicationSupportDirectory;

  // Sentinel so callers can distinguish omitted `expectedMd5` from explicit
  // `expectedMd5: null` (e.g., tests or custom SHA-256 builds).
  static const String _unsetDigest = '__UNSET__';

  /// Resolves the ordered list of download URLs, placing any comma-separated
  /// `--dart-define=ISNET_MODEL_URL=...` mirror(s) ahead of [modelUrl].
  static List<String> defaultModelUrls([String envUrls = _envModelUrls]) {
    final urls = <String>[];
    final seen = <String>{};
    for (final part in envUrls.split(',')) {
      final trimmed = part.trim();
      if (trimmed.isNotEmpty && seen.add(trimmed)) {
        urls.add(trimmed);
      }
    }
    if (seen.add(modelUrl)) {
      urls.add(modelUrl);
    }
    return urls;
  }

  static const String _envModelUrls = String.fromEnvironment('ISNET_MODEL_URL');
  static const String _envSha256 =
      String.fromEnvironment('ISNET_MODEL_SHA256');

  static String? _normalizeDigest(String? raw) {
    if (raw == null) return null;
    final cleaned = raw.trim().toLowerCase();
    return cleaned.isEmpty ? null : cleaned;
  }

  static String? _resolveExpectedSha256(String? explicitSha256) {
    final direct = _normalizeDigest(explicitSha256);
    if (direct != null) return direct;
    return _normalizeDigest(_envSha256);
  }

  static String? _resolveExpectedMd5({
    required String? expectedMd5,
    required String? expectedSha256,
    required List<String>? explicitUrls,
  }) {
    if (expectedMd5 != _unsetDigest) {
      return _normalizeDigest(expectedMd5);
    }
    // If a custom mirror build overrides both URL and SHA-256 via dart-define,
    // verify against the supplied SHA-256 rather than pinning upstream MD5.
    final effectiveSha = _resolveExpectedSha256(expectedSha256);
    final hasCustomEnvUrl =
        explicitUrls == null && _envModelUrls.trim().isNotEmpty;
    if (effectiveSha != null && hasCustomEnvUrl) {
      return null;
    }
    return officialModelMd5;
  }

  Future<File> _resolveFile() async {
    final dir = await _supportDir();
    final modelsDir = Directory(p.join(dir.path, 'models'));
    if (!await modelsDir.exists()) {
      await modelsDir.create(recursive: true);
    }
    return File(p.join(modelsDir.path, _fileName));
  }

  /// The cached model file if a valid copy is already on disk, else null.
  Future<File?> existing() async {
    final f = await _resolveFile();
    if (await f.exists() && await f.length() >= minValidBytes) return f;
    return null;
  }

  /// Whether a usable model is already cached (no network).
  Future<bool> isReady() async => (await existing()) != null;

  static int _attemptSeq = 0;
  static final Map<String, _InFlightModelDownload> _inFlight = {};

  static String _nextAttemptTag() {
    _attemptSeq++;
    return '${DateTime.now().microsecondsSinceEpoch}_$_attemptSeq';
  }

  /// Returns the cached model, trying each URL in [modelUrls] in order if
  /// absent. Streams progress via [onProgress] (`received`, `total`) and
  /// computes MD5 / SHA-256 digests on the fly before atomically renaming the
  /// unique `.part` file into place. Concurrent calls targeting the same file
  /// coalesce onto the active download.
  Future<File> ensure({
    void Function(int received, int? total)? onProgress,
  }) async {
    final cached = await existing();
    if (cached != null) return cached;

    if (modelUrls.isEmpty) {
      throw const IsnetModelDownloadException('No model URLs configured');
    }

    final target = await _resolveFile();
    final existingFlight = _inFlight[target.path];
    if (existingFlight != null) {
      if (onProgress != null) {
        existingFlight.listeners.add(onProgress);
        final last = existingFlight.lastProgress;
        if (last != null) {
          try {
            onProgress(last.$1, last.$2);
          } catch (_) {}
        }
      }
      return existingFlight.future;
    }

    final flight = _InFlightModelDownload();
    if (onProgress != null) {
      flight.listeners.add(onProgress);
    }
    _inFlight[target.path] = flight;
    flight.future = _downloadAcrossMirrors(target, flight).whenComplete(() {
      if (identical(_inFlight[target.path], flight)) {
        _inFlight.remove(target.path);
      }
    });
    return flight.future;
  }

  Future<File> _downloadAcrossMirrors(
    File target,
    _InFlightModelDownload flight,
  ) async {
    final tmp = File('${target.path}.${_nextAttemptTag()}.part');
    final client = _client ?? http.Client();
    final errors = <Object>[];

    try {
      for (final rawUrl in modelUrls) {
        final uri = Uri.tryParse(rawUrl);
        if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
          errors.add(FormatException('Invalid model URL: $rawUrl'));
          continue;
        }
        try {
          await _downloadAndVerify(
            client: client,
            uri: uri,
            tmp: tmp,
            onProgress: flight.notify,
          );
          await tmp.rename(target.path);
          return target;
        } catch (err) {
          errors.add(err);
          await _safeDelete(tmp);
        }
      }
      throw IsnetModelDownloadException(
        'All ${modelUrls.length} model mirror(s) failed',
        errors,
      );
    } finally {
      if (_client == null) {
        client.close();
      }
    }
  }

  Future<void> _downloadAndVerify({
    required http.Client client,
    required Uri uri,
    required File tmp,
    required void Function(int received, int? total)? onProgress,
  }) async {
    await _safeDelete(tmp);

    final resp = await client
        .send(http.Request('GET', uri))
        .timeout(requestTimeout);
    if (resp.statusCode != 200) {
      // Drain body cleanly so the HTTP client socket isn't leaked.
      await resp.stream.drain<void>();
      throw HttpException(
        'Model download failed: HTTP ${resp.statusCode}',
        uri: uri,
      );
    }

    final total = resp.contentLength;
    final md5Sink = expectedMd5 != null ? _DigestSink() : null;
    final md5Input =
        md5Sink != null ? md5.startChunkedConversion(md5Sink) : null;
    final shaSink = expectedSha256 != null ? _DigestSink() : null;
    final shaInput =
        shaSink != null ? sha256.startChunkedConversion(shaSink) : null;

    final fileSink = tmp.openWrite();
    var received = 0;
    try {
      await fileSink.addStream(
        resp.stream.timeout(requestTimeout).map((chunk) {
          received += chunk.length;
          md5Input?.add(chunk);
          shaInput?.add(chunk);
          onProgress?.call(received, total);
          return chunk;
        }),
      );
    } finally {
      md5Input?.close();
      shaInput?.close();
      await fileSink.close();
    }

    final size = await tmp.length();
    if (size < minValidBytes) {
      throw IsnetModelDownloadException(
        'Downloaded model from ${uri.host} is only $size bytes '
        '(expected at least $minValidBytes bytes)',
      );
    }

    if (expectedMd5 != null) {
      final actualMd5 = md5Sink!.value?.toString().toLowerCase();
      if (actualMd5 != expectedMd5) {
        throw IsnetModelDownloadException(
          'MD5 mismatch from ${uri.host}: expected $expectedMd5, got $actualMd5',
        );
      }
    }

    if (expectedSha256 != null) {
      final actualSha = shaSink!.value?.toString().toLowerCase();
      if (actualSha != expectedSha256) {
        throw IsnetModelDownloadException(
          'SHA-256 mismatch from ${uri.host}: '
          'expected $expectedSha256, got $actualSha',
        );
      }
    }
  }

  static Future<void> _safeDelete(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Best-effort cleanup of partial artifacts.
    }
  }

  /// Removes the cached model (and any stale `.part` files) to reclaim space or
  /// force a re-fetch.
  Future<void> delete() async {
    final f = await _resolveFile();
    await _safeDelete(f);
    await _safeDelete(File('${f.path}.part'));
    try {
      final parent = f.parent;
      if (await parent.exists()) {
        await for (final entry in parent.list()) {
          if (entry is File &&
              p.basename(entry.path).startsWith('$_fileName.') &&
              entry.path.endsWith('.part')) {
            await _safeDelete(entry);
          }
        }
      }
    } catch (_) {
      // Best-effort cleanup of stale partial files.
    }
  }
}

class _InFlightModelDownload {
  late final Future<File> future;
  final List<void Function(int received, int? total)> listeners = [];
  (int, int?)? lastProgress;

  void notify(int received, int? total) {
    lastProgress = (received, total);
    for (final listener in List.of(listeners)) {
      try {
        listener(received, total);
      } catch (_) {}
    }
  }
}

class _DigestSink implements Sink<Digest> {
  Digest? value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}
