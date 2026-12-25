import 'package:flutter/widgets.dart';

/// Constrains a Material chip to a finite [maxWidth] inside horizontal scroll
/// containers (`SingleChildScrollView`, `ListView` with `Axis.horizontal`).
///
/// On Flutter Web (`--wasm` / Skwasm), `_RenderChip._computeSizes` falls back
/// to `rawLabelSize.width` when `constraints.maxWidth` is `double.infinity`;
/// if the CJK fallback font has not settled when dry layout runs, labels can
/// be clipped to a single glyph (e.g. `全部` -> `全`). Giving the chip a
/// finite `maxWidth` avoids the unbounded dry-layout path while keeping chips
/// loosely sized to their label width.
class BoundedChip extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const BoundedChip({
    super.key,
    required this.child,
    this.maxWidth = 360,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    );
  }
}
