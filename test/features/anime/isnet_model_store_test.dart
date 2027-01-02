import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:trip_planner/features/anime/services/isnet_model_store.dart';

void main() {
  group('IsnetModelStore', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('isnet_model_store_test_');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('defaultModelUrls parses comma-separated mirrors and keeps fallback', () {
      final urls = IsnetModelStore.defaultModelUrls(
        ' https://cdn.example.com/isnet.onnx , , https://mirror.example.org/isnet.onnx , ${IsnetModelStore.modelUrl} ',
      );
      expect(urls, [
        'https://cdn.example.com/isnet.onnx',
        'https://mirror.example.org/isnet.onnx',
        IsnetModelStore.modelUrl,
      ]);
      expect(IsnetModelStore.defaultModelUrls(''), [IsnetModelStore.modelUrl]);
    });

    test('downloads, streams MD5 + SHA-256 verification, and removes .part', () async {
      final payload = utf8.encode('valid-isnet-onnx-payload-' * 16);
      final expectedMd5 = md5.convert(payload).toString();
      final expectedSha = sha256.convert(payload).toString();
      final progressEvents = <(int, int?)>[];

      final client = MockClient.streaming((request, bodyStream) async {
        expect(request.url.toString(), 'https://mirror-a.example/model.onnx');
        final mid = payload.length ~/ 2;
        return http.StreamedResponse(
          Stream.fromIterable([
            payload.sublist(0, mid),
            payload.sublist(mid),
          ]),
          200,
          contentLength: payload.length,
        );
      });

      final store = IsnetModelStore(
        modelUrls: ['https://mirror-a.example/model.onnx'],
        expectedMd5: expectedMd5,
        expectedSha256: expectedSha,
        minValidBytes: 64,
        client: client,
        supportDir: () async => tempDir,
      );

      expect(await store.isReady(), isFalse);
      final file = await store.ensure(
        onProgress: (r, t) => progressEvents.add((r, t)),
      );

      expect(await file.exists(), isTrue);
      expect(await file.readAsBytes(), payload);
      final modelsDir = Directory(p.join(tempDir.path, 'models'));
      expect(
        modelsDir.listSync().where((e) => e.path.endsWith('.part')).toList(),
        isEmpty,
      );
      expect(await store.isReady(), isTrue);
      expect(progressEvents.last, (payload.length, payload.length));

      // Subsequent ensure() returns cached file without another HTTP request.
      final second = await store.ensure();
      expect(second.path, file.path);

      await store.delete();
      expect(await store.isReady(), isFalse);
    });

    test('falls back across failed HTTP and checksum-corrupt mirrors', () async {
      final goodPayload = utf8.encode('good-model-weights-' * 20);
      final corruptSameSize = List<int>.from(goodPayload);
      corruptSameSize[corruptSameSize.length - 1] ^= 0xFF;

      final goodMd5 = md5.convert(goodPayload).toString();
      final visited = <String>[];

      final client = MockClient((request) async {
        final host = request.url.host;
        visited.add(host);
        if (host == 'mirror1.example') {
          return http.Response('Service Unavailable', 503);
        }
        if (host == 'mirror2.example') {
          return http.Response.bytes(corruptSameSize, 200);
        }
        return http.Response.bytes(goodPayload, 200);
      });

      final store = IsnetModelStore(
        modelUrls: [
          'https://mirror1.example/m.onnx',
          'https://mirror2.example/m.onnx',
          'https://mirror3.example/m.onnx',
        ],
        expectedMd5: goodMd5,
        minValidBytes: 64,
        client: client,
        supportDir: () async => tempDir,
      );

      final file = await store.ensure();
      expect(visited, [
        'mirror1.example',
        'mirror2.example',
        'mirror3.example',
      ]);
      expect(await file.readAsBytes(), goodPayload);
      final modelsDir = Directory(p.join(tempDir.path, 'models'));
      expect(
        modelsDir.listSync().where((e) => e.path.endsWith('.part')).toList(),
        isEmpty,
      );
    });

    test('cleans up stale .part files left by interrupted downloads on ensure()', () async {
      final modelsDir = Directory(p.join(tempDir.path, 'models'))..createSync();
      final legacyTagPart = File(p.join(modelsDir.path, 'isnet-anime.onnx.1234_1.part'))
        ..writeAsStringSync('half-written');
      final singlePart = File(p.join(modelsDir.path, 'isnet-anime.onnx.part'))
        ..writeAsStringSync('half-written');

      final payload = utf8.encode('clean-model-weights-' * 20);
      final store = IsnetModelStore(
        modelUrls: ['https://mirror.example/model.onnx'],
        expectedMd5: md5.convert(payload).toString(),
        minValidBytes: 64,
        client: MockClient((_) async => http.Response.bytes(payload, 200)),
        supportDir: () async => tempDir,
      );

      final file = await store.ensure();
      expect(await file.readAsBytes(), payload);
      expect(await legacyTagPart.exists(), isFalse);
      expect(await singlePart.exists(), isFalse);
      expect(
        modelsDir.listSync().where((e) => e.path.endsWith('.part')).toList(),
        isEmpty,
      );
    });

    test('rejects HTML/truncated or wrong-SHA256 payloads and cleans .part', () async {
      final body = utf8.encode('fake-html-or-wrong-binary-' * 10);
      final client = MockClient((_) async => http.Response.bytes(body, 200));

      final store = IsnetModelStore(
        modelUrls: ['https://bad.example/m.onnx'],
        expectedMd5: md5.convert(body).toString(),
        expectedSha256:
            '0000000000000000000000000000000000000000000000000000000000000000',
        minValidBytes: 32,
        client: client,
        supportDir: () async => tempDir,
      );

      await expectLater(
        store.ensure(),
        throwsA(isA<IsnetModelDownloadException>()),
      );
      expect(await store.isReady(), isFalse);
      final modelsDir = Directory(p.join(tempDir.path, 'models'));
      final leftovers = modelsDir
          .listSync()
          .where((e) => e.path.endsWith('.part'))
          .toList();
      expect(leftovers, isEmpty);
    });

    test('coalesces concurrent ensure() calls onto a single HTTP download', () async {
      final payload = utf8.encode('concurrent-model-weights-' * 20);
      final expectedMd5 = md5.convert(payload).toString();
      var requestCount = 0;
      final chunkGate = Completer<void>();

      final client = MockClient.streaming((request, bodyStream) async {
        requestCount++;
        final mid = payload.length ~/ 2;
        return http.StreamedResponse(
          () async* {
            yield payload.sublist(0, mid);
            await chunkGate.future;
            yield payload.sublist(mid);
          }(),
          200,
          contentLength: payload.length,
        );
      });

      final storeA = IsnetModelStore(
        modelUrls: ['https://mirror.example/model.onnx'],
        expectedMd5: expectedMd5,
        minValidBytes: 64,
        client: client,
        supportDir: () async => tempDir,
      );
      final storeB = IsnetModelStore(
        modelUrls: ['https://mirror.example/model.onnx'],
        expectedMd5: expectedMd5,
        minValidBytes: 64,
        client: client,
        supportDir: () async => tempDir,
      );

      final progressA = <(int, int?)>[];
      final progressB = <(int, int?)>[];
      final fA = storeA.ensure(onProgress: (r, t) => progressA.add((r, t)));
      final fB = storeB.ensure(onProgress: (r, t) => progressB.add((r, t)));

      await Future<void>.delayed(const Duration(milliseconds: 20));
      chunkGate.complete();

      final files = await Future.wait([fA, fB]);
      expect(requestCount, 1);
      expect(files[0].path, files[1].path);
      expect(await files[0].readAsBytes(), payload);
      expect(progressA.last, (payload.length, payload.length));
      expect(progressB.last, (payload.length, payload.length));

      final modelsDir = Directory(p.join(tempDir.path, 'models'));
      final leftovers = modelsDir
          .listSync()
          .where((e) => e.path.endsWith('.part'))
          .toList();
      expect(leftovers, isEmpty);
    });

    test('ignores undersized cached file on disk in existing()', () async {
      final modelsDir = Directory(p.join(tempDir.path, 'models'))..createSync();
      final corruptCached = File(p.join(modelsDir.path, 'isnet-anime.onnx'));
      corruptCached.writeAsStringSync('<html>502 Bad Gateway</html>');

      final store = IsnetModelStore(
        minValidBytes: 1024,
        supportDir: () async => tempDir,
      );

      expect(await store.existing(), isNull);
      expect(await store.isReady(), isFalse);
    });
  });
}
