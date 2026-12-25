import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;
import 'package:trip_planner/features/vlm/models/vlm_poi_extraction.dart';
import 'package:trip_planner/features/vlm/services/gemini_vlm_service.dart';

Uint8List _samplePng() {
  final image = img.Image(width: 16, height: 16);
  img.fill(image, color: img.ColorRgb8(10, 20, 30));
  return Uint8List.fromList(img.encodePng(image));
}

String _geminiEnvelope(String text) => jsonEncode({
      'candidates': [
        {
          'content': {
            'parts': [
              {'text': text},
            ],
          },
        },
      ],
    });

void main() {
  const secretKey = 'AIzaSyTEST_SECRET_KEY_1234567890';

  test('throws missingApiKey without making HTTP requests when key is blank', () async {
    var called = false;
    final service = GeminiVlmService(
      client: MockClient((_) async {
        called = true;
        return http.Response('{}', 200);
      }),
    );

    await expectLater(
      service.parseScreenshot(imageBytes: _samplePng(), apiKey: '   '),
      throwsA(isA<VlmException>().having((e) => e.kind, 'kind', VlmErrorKind.missingApiKey)),
    );
    expect(called, isFalse);
  });

  test('sends API key only in x-goog-api-key header (not URL) and parses fenced JSON', () async {
    late http.Request captured;
    final service = GeminiVlmService(
      client: MockClient((req) async {
        captured = req;
        return http.Response(
          _geminiEnvelope('''```json
{"spotName":"宇治橋","animeTitle":"響け！ユーフォニアム","area":"宇治市","lat":34.8921,"lng":135.8075,"confidence":"high","searchQueries":["宇治橋"]}
```'''),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );

    final result = await service.parseScreenshot(
      imageBytes: _samplePng(),
      apiKey: '  $secretKey  ',
      userHint: 'Kyoto trip',
    );

    expect(captured.url.toString(), isNot(contains(secretKey)));
    expect(captured.headers['x-goog-api-key'], secretKey);
    expect(captured.body, contains('Kyoto trip'));
    expect(result.spotName, '宇治橋');
    expect(result.animeTitle, '響け！ユーフォニアム');
    expect(result.hasCoordinates, isTrue);
    expect(result.confidence, VlmConfidence.high);
  });

  test('maps HTTP error codes cleanly and never leaks the API key', () async {
    final cases = <(int, String, VlmErrorKind)>[
      (401, '{"error":"unauthorized $secretKey"}', VlmErrorKind.invalidApiKey),
      (403, '{"error":"forbidden $secretKey"}', VlmErrorKind.invalidApiKey),
      (400, '{"error":{"details":[{"reason":"API_KEY_INVALID"}]}}', VlmErrorKind.invalidApiKey),
      (429, '{"error":"quota"}', VlmErrorKind.rateLimited),
      (503, '{"error":"unavailable"}', VlmErrorKind.serverError),
      (200, _geminiEnvelope('not json at all'), VlmErrorKind.malformedResponse),
      (200, '{"candidates":[]}', VlmErrorKind.malformedResponse),
    ];

    for (final (status, body, expected) in cases) {
      final service = GeminiVlmService(
        client: MockClient((_) async => http.Response(body, status)),
      );
      try {
        await service.parseScreenshot(imageBytes: _samplePng(), apiKey: secretKey);
        fail('Expected VlmException($expected) for HTTP $status');
      } on VlmException catch (e) {
        expect(e.kind, expected, reason: 'HTTP $status body=$body');
        expect(e.toString(), isNot(contains(secretKey)));
      }
    }
  });

  test('maps timeouts and client exceptions to networkTimeout without leaking secrets', () async {
    final timeoutService = GeminiVlmService(
      timeout: const Duration(milliseconds: 20),
      client: MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        return http.Response('{}', 200);
      }),
    );
    await expectLater(
      timeoutService.parseScreenshot(imageBytes: _samplePng(), apiKey: secretKey),
      throwsA(
        isA<VlmException>()
            .having((e) => e.kind, 'kind', VlmErrorKind.networkTimeout)
            .having((e) => e.toString(), 'str', isNot(contains(secretKey))),
      ),
    );

    final boomService = GeminiVlmService(
      client: MockClient((_) async => throw Exception('failed with key $secretKey')),
    );
    await expectLater(
      boomService.parseScreenshot(imageBytes: _samplePng(), apiKey: secretKey),
      throwsA(
        isA<VlmException>()
            .having((e) => e.kind, 'kind', VlmErrorKind.networkTimeout)
            .having((e) => e.toString(), 'str', isNot(contains(secretKey))),
      ),
    );
  });
}
