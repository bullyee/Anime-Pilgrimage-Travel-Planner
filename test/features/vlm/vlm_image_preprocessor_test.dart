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

  test('strips EXIF GPS coordinates and camera metadata for both resized and small JPEGs', () {
    Uint8List makeGpsJpeg(int width, int height) {
      final image = img.Image(width: width, height: height);
      img.fill(image, color: img.ColorRgb8(60, 140, 200));
      image.exif.imageIfd['Make'] = 'TestCam';
      image.exif.gpsIfd.gpsLatitude = 34.8921;
      image.exif.gpsIfd.gpsLatitudeRef = 'N';
      image.exif.gpsIfd.gpsLongitude = 135.8075;
      image.exif.gpsIfd.gpsLongitudeRef = 'E';
      final encoded = Uint8List.fromList(img.encodeJpg(image, quality: 90));
      // Sanity check the input actually carries EXIF GPS tags.
      final inputExif = img.decodeJpgExif(encoded)!;
      expect(inputExif.imageIfd['Make'].toString(), 'TestCam');
      expect(inputExif.gpsIfd.isEmpty, isFalse);
      return encoded;
    }

    bool hasApp1Exif(Uint8List bytes) {
      for (var i = 0; i + 7 < bytes.length; i++) {
        if (bytes[i] == 0xFF &&
            bytes[i + 1] == 0xE1 &&
            bytes[i + 4] == 0x45 && // E
            bytes[i + 5] == 0x78 && // x
            bytes[i + 6] == 0x69 && // i
            bytes[i + 7] == 0x66) { // f
          return true;
        }
      }
      return false;
    }

    for (final (w, h, expectW) in [(400, 300, 400), (1600, 1200, 1280)]) {
      final out = prepareVlmImageBytes(makeGpsJpeg(w, h), maxEdge: 1280, jpegQuality: 85);
      final decoded = img.decodeJpg(out)!;
      final outExif = img.decodeJpgExif(out);
      expect(decoded.width, expectW);
      expect(outExif == null || outExif.imageIfd['Make'] == null, isTrue);
      expect(outExif == null || outExif.gpsIfd.isEmpty, isTrue);
      expect(hasApp1Exif(out), isFalse);
      expect(String.fromCharCodes(out), isNot(contains('TestCam')));
    }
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
