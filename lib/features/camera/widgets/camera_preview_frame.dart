import 'package:flutter/widgets.dart';

/// The camera preview at [aspectRatio], fitted inside the screen, or filling
/// it ([fill]) with the overflow cut off.
///
/// Both ways keep the same widgets and change only the fit. On the web the
/// preview is a `<video>` in a platform view: a different tree would take it
/// out of the page and put it back, and the browser pauses a video taken out,
/// so the preview froze on switching to Fill.
class CameraPreviewFrame extends StatelessWidget {
  final double aspectRatio;
  final bool fill;

  /// The width the preview is laid out at before it's fitted.
  final double width;
  final Widget child;

  const CameraPreviewFrame({
    super.key,
    required this.aspectRatio,
    required this.fill,
    required this.width,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: FittedBox(
        fit: fill ? BoxFit.cover : BoxFit.contain,
        child: SizedBox(
          width: width,
          height: width / aspectRatio,
          child: AspectRatio(aspectRatio: aspectRatio, child: child),
        ),
      ),
    );
  }
}
