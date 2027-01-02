import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/features/vlm/services/gemini_api_key_store.dart';
import 'package:trip_planner/features/vlm/services/gemini_api_key_store_io.dart';

void main() {
  test('maskGeminiApiKey hides middle characters and short keys', () {
    expect(maskGeminiApiKey('AIzaSyABCDEF1234'), 'AIza••••1234');
    expect(maskGeminiApiKey('short'), '••••');
    expect(maskGeminiApiKey('12345678'), '••••');
  });

  test('FileGeminiApiKeyStore persists, trims, clears, and handles missing files', () async {
    final dir = await Directory.systemTemp.createTemp('tp_vlm_key_');
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });

    final store = FileGeminiApiKeyStore(directory: () async => dir);
    expect(await store.read(), isNull);

    await store.write('  AIzaSyMyTestKey9999  ');
    expect(await store.read(), 'AIzaSyMyTestKey9999');

    await store.clear();
    expect(await store.read(), isNull);

    // Clearing again when absent is safe.
    await store.clear();
    expect(await store.read(), isNull);

    // Writing blank deletes existing key.
    await store.write('AIzaSyAnotherKey1111');
    await store.write('   ');
    expect(await store.read(), isNull);
  });
}
