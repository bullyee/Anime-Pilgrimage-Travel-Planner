import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../models/vlm_poi_extraction.dart';
import 'vlm_image_preprocessor.dart';

const _vlmSystemPrompt = '''
You extract anime pilgrimage location clues from a user-provided screenshot
(anime frame, map screenshot, social post, or photo).
Return ONLY a single JSON object with these fields:
{
  "spotName": string | null,
  "animeTitle": string | null,
  "area": string | null,
  "address": string | null,
  "episode": string | null,
  "spotNote": string | null,
  "lat": number | null,
  "lng": number | null,
  "searchQueries": string[],
  "confidence": "high" | "medium" | "low"
}
Rules:
- Keep original proper nouns (e.g. Japanese place names) when visible.
- Provide 1 to 3 concise map/place searchQueries if a location can be searched.
- Set lat and lng to null unless the exact coordinates are explicitly visible in the image or unequivocally known. Never guess coordinates.
- Set unknown fields to null.
''';

/// Calls the Gemini `generateContent` REST endpoint directly with the user's
/// BYOK API key (passed only via the `x-goog-api-key` header, never in URLs
/// or error messages).
class GeminiVlmService {
  final http.Client _client;
  final bool _ownsClient;
  final String model;
  final Duration timeout;

  GeminiVlmService({
    http.Client? client,
    this.model = 'gemini-2.5-flash',
    this.timeout = const Duration(seconds: 30),
  })  : _client = client ?? http.Client(),
        _ownsClient = client == null;

  /// Preprocesses [imageBytes] and asks Gemini to extract structured POI clues.
  Future<VlmPoiExtraction> parseScreenshot({
    required Uint8List imageBytes,
    required String apiKey,
    String? userHint,
  }) async {
    final trimmedKey = apiKey.trim();
    if (trimmedKey.isEmpty) {
      throw const VlmException(VlmErrorKind.missingApiKey, 'Gemini API key is required.');
    }

    final jpegBytes = await prepareVlmImageAsync(imageBytes);
    final hint = userHint?.trim();
    final prompt = (hint != null && hint.isNotEmpty)
        ? '$_vlmSystemPrompt\nUser hint: $hint'
        : _vlmSystemPrompt;

    final uri = Uri.https(
      'generativelanguage.googleapis.com',
      '/v1beta/models/$model:generateContent',
    );

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': prompt},
            {
              'inline_data': {
                'mime_type': 'image/jpeg',
                'data': base64Encode(jpegBytes),
              },
            },
          ],
        },
      ],
      'generationConfig': {
        'responseMimeType': 'application/json',
        'temperature': 0.1,
        'maxOutputTokens': 1024,
      },
    });

    final http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': trimmedKey,
            },
            body: body,
          )
          .timeout(timeout);
    } on TimeoutException {
      throw const VlmException(VlmErrorKind.networkTimeout, 'VLM request timed out.');
    } catch (_) {
      // Never forward raw HTTP client exceptions that might echo headers/URLs.
      throw const VlmException(VlmErrorKind.networkTimeout, 'Network error while contacting Gemini API.');
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw VlmException(
        VlmErrorKind.invalidApiKey,
        'Gemini API key was rejected.',
        statusCode: response.statusCode,
      );
    }
    if (response.statusCode == 400 && response.body.contains('API_KEY_INVALID')) {
      throw VlmException(
        VlmErrorKind.invalidApiKey,
        'Gemini API key is invalid.',
        statusCode: response.statusCode,
      );
    }
    if (response.statusCode == 429) {
      throw VlmException(
        VlmErrorKind.rateLimited,
        'Gemini API rate limit exceeded.',
        statusCode: response.statusCode,
      );
    }
    if (response.statusCode >= 500) {
      throw VlmException(
        VlmErrorKind.serverError,
        'Gemini API server error.',
        statusCode: response.statusCode,
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw VlmException(
        VlmErrorKind.malformedResponse,
        'Unexpected response status from Gemini API.',
        statusCode: response.statusCode,
      );
    }

    final text = _extractCandidateText(response.body);
    final stripped = _stripMarkdownCodeFence(text);
    final Object? decoded;
    try {
      decoded = jsonDecode(stripped);
    } catch (_) {
      throw const VlmException(VlmErrorKind.malformedResponse, 'Model output was not valid JSON.');
    }
    if (decoded is! Map<String, dynamic>) {
      throw const VlmException(VlmErrorKind.malformedResponse, 'Model output JSON must be an object.');
    }

    return VlmPoiExtraction.fromJson(decoded);
  }

  String _extractCandidateText(String rawBody) {
    final Object? envelope;
    try {
      envelope = jsonDecode(rawBody);
    } catch (_) {
      throw const VlmException(VlmErrorKind.malformedResponse, 'API response was not valid JSON.');
    }
    if (envelope is! Map<String, dynamic>) {
      throw const VlmException(VlmErrorKind.malformedResponse, 'API response envelope must be an object.');
    }
    final candidates = envelope['candidates'];
    if (candidates is! List || candidates.isEmpty) {
      throw const VlmException(VlmErrorKind.malformedResponse, 'API response contained no candidates.');
    }
    final first = candidates.first;
    final content = first is Map<String, dynamic> ? first['content'] : null;
    final parts = content is Map<String, dynamic> ? content['parts'] : null;
    if (parts is! List || parts.isEmpty) {
      throw const VlmException(VlmErrorKind.malformedResponse, 'API response contained no text parts.');
    }

    final buffer = StringBuffer();
    for (final part in parts) {
      if (part is Map<String, dynamic> && part['text'] is String) {
        buffer.write(part['text'] as String);
      }
    }
    final combined = buffer.toString().trim();
    if (combined.isEmpty) {
      throw const VlmException(VlmErrorKind.malformedResponse, 'API response text was empty.');
    }
    return combined;
  }

  String _stripMarkdownCodeFence(String text) {
    final trimmed = text.trim();
    final match = RegExp(r'^```(?:json)?\s*([\s\S]*?)\s*```$', caseSensitive: false).firstMatch(trimmed);
    return match != null ? match.group(1)!.trim() : trimmed;
  }

  void close() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
