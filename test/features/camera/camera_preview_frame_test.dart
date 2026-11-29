import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/features/camera/widgets/camera_preview_frame.dart';

/// Stands in for the camera preview: counts how often it is made, the way the
/// web's `<video>` platform view would be taken out and put back.
class _Preview extends StatefulWidget {
  final List<String> log;

  const _Preview(this.log);

  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  @override
  void initState() {
    super.initState();
    widget.log.add('made');
  }

  @override
  void dispose() {
    widget.log.add('gone');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const ColoredBox(color: Colors.green, key: Key('preview'));
}

void main() {
  testWidgets('switching between Native and Fill keeps the same preview', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final log = <String>[];
    var fill = false;
    late StateSetter set;
    await tester.pumpWidget(MaterialApp(
      home: StatefulBuilder(builder: (context, setState) {
        set = setState;
        return CameraPreviewFrame(aspectRatio: 3 / 4, fill: fill, width: 400, child: _Preview(log));
      }),
    ));
    // Native: the 3:4 preview fits the 400 × 800 screen, 400 × 533.
    expect(tester.getRect(find.byKey(const Key('preview'))).width, closeTo(400, 0.5));
    expect(tester.getRect(find.byKey(const Key('preview'))).height, closeTo(533.3, 0.5));

    set(() => fill = true);
    await tester.pump();
    // Fill: scaled up to the screen's height, the sides cut off.
    expect(tester.getRect(find.byKey(const Key('preview'))).height, closeTo(800, 0.5));
    expect(tester.getRect(find.byKey(const Key('preview'))).width, closeTo(600, 0.5));

    set(() => fill = false);
    await tester.pump();
    expect(log, ['made'], reason: 'the preview is never taken out, so a web <video> keeps playing');
  });
}
