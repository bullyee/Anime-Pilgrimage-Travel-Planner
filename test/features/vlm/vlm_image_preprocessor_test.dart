import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:trip_planner/features/vlm/models/vlm_poi_extraction.dart';
import 'package:trip_planner/features/vlm/services/vlm_image_preprocessor.dart';

void main() {
  test('resizes large image to maxEdge while preserving aspect ratio', () {
    final big = img.Image(width: 2560, height: 1280);
    img.fill(big, color: img.ColorRgb8(40, 120, 90));
    final raw = Uint8List.fromList(img.encodePng(big));

    final out = prepareVlmImageBytes(raw, maxEdge: 1280, jpegQuality: 85);
    final decoded = img.decodeJpg(out)!;
    expect(decoded.width, 1280);
    expect(decoded.height, 640);
  });

  test('preserves small image dimensions and strips appended trailer bytes after EOI', () {
    final small = img.Image(width: 320, height: 240);
    img.fill(small, color: img.ColorRgb8(200, 100, 50));
    final cleanJpg = img.encodeJpg(small, quality: 90);
    final secretTrailer = 'MOTION_PHOTO_GPS_SECRET_PAYLOAD'.codeUnits;
    final poisoned = Uint8List.fromList([...cleanJpg, ...secretTrailer]);

    final out = prepareVlmImageBytes(poisoned);
    final decoded = img.decodeJpg(out)!;
    expect(decoded.width, 320);
    expect(decoded.height, 240);
    expect(String.fromCharCodes(out), isNot(contains('MOTION_PHOTO_GPS_SECRET_PAYLOAD')));
  });

  test('rejects empty, corrupt, and oversized inputs with VlmErrorKind.invalidImage', () {
    expect(
      () => prepareVlmImageBytes(Uint8List(0)),
      throwsA(isA<VlmException>().having((e) => e.kind, 'kind', VlmErrorKind.invalidImage)),
    );
    expect(
      () => prepareVlmImageBytes(Uint8List.fromList([1, 2, 3, 4, 5])),
      throwsA(isA<VlmException>().having((e) => e.kind, 'kind', VlmErrorKind.invalidImage)),
    );
    expect(
      () => prepareVlmImageBytes(Uint8List(vlmMaxRawImageBytes + 1)),
      throwsA(isA<VlmException>().having((e) => e.kind, 'kind', VlmErrorKind.invalidImage)),
    );
  });
}
