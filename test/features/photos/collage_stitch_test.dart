import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/features/poi/screens/collage_page.dart' show stitchImagesForTest;

void main() {
  Future<ui.Image> solid(int w, int h) async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(
      Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
      Paint()..color = Colors.red,
    );
    final pic = recorder.endRecording();
    try {
      return await pic.toImage(w, h);
    } finally {
      pic.dispose();
    }
  }

  testWidgets('stitchImagesForTest clamps longest edge to maxSide while preserving small images', (tester) async {
    await tester.runAsync(() async {
      final a = await solid(500, 300);
      final b = await solid(400, 300);
      ui.Image? horiz;
      ui.Image? vert;
      ui.Image? unscaled;
      try {
        // Horizontal raw size: (500 + 400) x 300 = 900 x 300 -> scaled to 600 x 200
        horiz = await stitchImagesForTest(a, b, false, maxSide: 600);
        expect(horiz.width, 600);
        expect(horiz.height, 200);

        // Vertical raw size: cw = 500, aH = 300, bH = 300*500/400 = 375 -> 500 x 675 -> scaled to 444 x 600
        vert = await stitchImagesForTest(a, b, true, maxSide: 600);
        expect(vert.height, 600);
        expect(vert.width, (500 * 600 / 675).round());

        // Within default maxSide (4096): stays 900 x 300 without shrinking or upscaling
        unscaled = await stitchImagesForTest(a, b, false);
        expect(unscaled.width, 900);
        expect(unscaled.height, 300);
      } finally {
        a.dispose();
        b.dispose();
        horiz?.dispose();
        vert?.dispose();
        unscaled?.dispose();
      }
    });
  });
}
