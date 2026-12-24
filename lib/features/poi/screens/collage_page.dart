import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/platform_media.dart';
import '../../anime/screens/cutout_editor_screen.dart';
import '../services/background_photo_save.dart';
import '../services/edit_recipe.dart';
import '../services/full_res_render.dart';

/// 拼貼 / Compose — "edit page v2". Stacks cutout characters (and a translucent
/// reference overlay) onto the edited photo, each layer freely
/// dragged / scaled / rotated, then flattens to a `user_photo` in the
/// background ([BackgroundPhotoSaves]).
///
/// Geometry is stored normalized over the base image (centerN 0..1, widthN as a
/// fraction of base width) so the on-screen preview and the full-res composite
/// use the same transform regardless of resolution.
class CollagePage extends ConsumerStatefulWidget {
  /// Downscaled edited photo for the canvas preview.
  final Uint8List basePreview;

  /// The photo being edited and the editor's edits, rendered at full
  /// resolution for the final composite.
  final String sourcePath;
  final EditRecipe recipe;

  final String referencePath;

  /// Place whose photos the result joins; null saves only to the phone's
  /// gallery. The result always goes to the gallery as well.
  final String? placeKey;

  /// The trip the result is filed under, the place photo it derives from,
  /// and when the photo was taken, as the editor passes them on.
  final String? tripId;
  final String? derivedFromId;
  final DateTime? takenAt;

  /// The untouched photo, when it was just taken with the Anime Camera: it
  /// isn't in the gallery yet, so it's saved there next to the result.
  final String? originalCapturePath;

  /// Return to the Adjust page (back arrow). Layers persist — the parent keeps
  /// this page alive in an IndexedStack.
  final VoidCallback onBack;

  const CollagePage({
    super.key,
    required this.basePreview,
    required this.sourcePath,
    required this.recipe,
    required this.referencePath,
    this.placeKey,
    this.tripId,
    this.derivedFromId,
    this.takenAt,
    this.originalCapturePath,
    required this.onBack,
  });

  @override
  ConsumerState<CollagePage> createState() => _CollagePageState();
}

class _CollageLayer {
  final ui.Image image;
  Offset centerN; // normalized center over the base image
  double widthN; // displayed width as a fraction of base width
  double rotation; // radians
  double opacity;
  _CollageLayer({
    required this.image,
    this.centerN = const Offset(0.5, 0.5),
    this.widthN = 0.5,
    this.rotation = 0,
    this.opacity = 1,
  });

  _CollageLayer copy() => _CollageLayer(
        image: image,
        centerN: centerN,
        widthN: widthN,
        rotation: rotation,
        opacity: opacity,
      );
}

class _CollagePageState extends ConsumerState<CollagePage> {
  final List<_CollageLayer> _layers = [];
  int? _selected;
  Size _baseSize = const Size(1, 1);

  bool _compare = false;
  bool _compareVertical = false; // false = side-by-side, true = stacked
  bool _busy = false;

  // Additive undo/redo: each committed op snapshots the layer list. Image refs
  // are shared across snapshots (and tracked in [_allImages] for disposal), so
  // delete is undoable without losing the bitmap.
  final List<List<_CollageLayer>> _history = [[]];
  int _histIndex = 0;
  final Set<ui.Image> _allImages = {};

  bool get _canUndo => _histIndex > 0;
  bool get _canRedo => _histIndex < _history.length - 1;

  // Gesture start snapshot for the selected layer.
  Offset _startCenterN = Offset.zero;
  double _startWidthN = 0;
  double _startRotation = 0;
  Offset _startFocal = Offset.zero;

  @override
  void initState() {
    super.initState();
    _readBaseSize();
  }

  @override
  void didUpdateWidget(CollagePage old) {
    super.didUpdateWidget(old);
    // Adjust edits changed the base while Compose stayed alive (IndexedStack) —
    // re-read its aspect so the preview + layer mapping stay correct.
    if (!identical(old.basePreview, widget.basePreview)) {
      _readBaseSize();
    }
  }

  @override
  void dispose() {
    for (final im in _allImages) {
      im.dispose();
    }
    super.dispose();
  }

  // ---- undo / redo --------------------------------------------------------

  /// Snapshot the current layer list onto the history (truncating any redo
  /// branch). Call after every committed op: add, delete, transform-end,
  /// opacity-end, adjust.
  void _pushHistory() {
    if (_histIndex < _history.length - 1) {
      _history.removeRange(_histIndex + 1, _history.length);
    }
    _history.add(_layers.map((l) => l.copy()).toList());
    _histIndex = _history.length - 1;
  }

  void _restore(int index) {
    _histIndex = index;
    _layers
      ..clear()
      ..addAll(_history[index].map((l) => l.copy()));
    if (_layers.isEmpty) {
      _selected = null;
    } else if (_selected != null) {
      _selected = _selected!.clamp(0, _layers.length - 1);
    }
  }

  void _undo() {
    if (_canUndo) setState(() => _restore(_histIndex - 1));
  }

  void _redo() {
    if (_canRedo) setState(() => _restore(_histIndex + 1));
  }

  Future<void> _readBaseSize() async {
    final codec = await ui.instantiateImageCodec(widget.basePreview);
    final frame = await codec.getNextFrame();
    if (!mounted) return;
    setState(() => _baseSize =
        Size(frame.image.width.toDouble(), frame.image.height.toDouble()));
    frame.image.dispose();
  }

  // ---- adding layers ------------------------------------------------------

  Future<void> _addCutout(CutoutEngine? _) async {
    if (_busy) return;
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.collageCutoutWebUnsupported),
        ),
      );
      return;
    }
    final bytes = await Navigator.of(context).push<Uint8List>(
      MaterialPageRoute(
        builder: (_) => CutoutEditorScreen(sourcePath: widget.referencePath),
      ),
    );
    if (!mounted || bytes == null) return;
    final image = await decodeUiImage(bytes);
    if (!mounted) {
      image.dispose();
      return;
    }
    setState(() {
      _allImages.add(image);
      _layers.add(_CollageLayer(image: image, widthN: 0.5));
      _selected = _layers.length - 1;
      _pushHistory();
    });
  }

  Future<void> _addDirectOverlay() async {
    if (_busy) return;
    final bytes = await readMediaBytes(widget.referencePath);
    final image = await decodeUiImage(bytes);
    if (!mounted) {
      image.dispose();
      return;
    }
    // Bake the translucent reference: full-cover, semi-transparent layer.
    setState(() {
      _allImages.add(image);
      _layers.add(_CollageLayer(image: image, widthN: 1.0, opacity: 0.4));
      _selected = _layers.length - 1;
      _pushHistory();
    });
  }

  void _deleteSelected() {
    final i = _selected;
    if (i == null) return;
    setState(() {
      _layers.removeAt(i); // image kept alive in history / _allImages
      _selected = _layers.isEmpty ? null : i.clamp(0, _layers.length - 1);
      _pushHistory();
    });
  }

  void _setOpacity(double v) {
    final i = _selected;
    if (i == null) return;
    setState(() => _layers[i].opacity = v);
  }

  // ---- composite + save ---------------------------------------------------

  /// Flattens the layers onto the edited photo and saves the result through
  /// [BackgroundPhotoSaves], closing the editor at once instead of keeping
  /// the user waiting on the full-resolution render.
  void _save() {
    if (_busy) return;
    _busy = true;
    // Snapshot everything the render needs: it runs when its turn in the
    // save queue comes, and this page — with the layer bitmaps — is
    // disposed as soon as the editor closes.
    final layers = [
      for (final l in _layers)
        _LayerSnapshot(
          l.image.clone(),
          l.centerN,
          l.widthN,
          l.rotation,
          l.opacity,
        ),
    ];
    final sourcePath = widget.sourcePath;
    final recipe = widget.recipe;
    final compare = _compare;
    final vertical = _compareVertical;
    final referencePath = widget.referencePath;
    ref.read(backgroundPhotoSavesProvider.notifier).save(
          placeKey: widget.placeKey,
          tripId: widget.tripId,
          kind: compare ? 'comparison' : 'composite',
          derivedFromId: widget.derivedFromId,
          takenAt: widget.takenAt,
          toGallery: true,
          originalToGallery: widget.originalCapturePath != null,
          originalPath: widget.originalCapturePath,
          render: () => _renderCollage(
            renderEditedImage(sourcePath, recipe),
            layers,
            compare: compare,
            vertical: vertical,
            referencePath: referencePath,
          ),
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.photoEditSavingBackground)),
    );
    Navigator.of(context).pop();
  }

  // ---- build --------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.collageBackToAdjust,
          onPressed: _busy ? null : widget.onBack,
        ),
        title: Text(l10n.photoEditCompose, style: const TextStyle(fontSize: 16)),
        actions: [
          IconButton(
            icon: const Icon(Icons.undo),
            tooltip: l10n.photoEditUndo,
            onPressed: _canUndo && !_busy ? _undo : null,
          ),
          IconButton(
            icon: const Icon(Icons.redo),
            tooltip: l10n.photoEditRedo,
            onPressed: _canRedo && !_busy ? _redo : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: TextButton(
              // Save is always available — with no layers it just saves the
              // adjusted photo (Compose is the single save point).
              onPressed: _busy ? null : _save,
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.primary,
                disabledForegroundColor: Colors.white38,
              ),
              child: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : Text(l10n.photoEditSave),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: _buildCanvas()),
            if (_compare) _buildCompareBar(theme, l10n),
            _buildLayerStrip(theme, l10n),
            _buildToolRow(theme, l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildCanvas() {
    if (_compare) {
      // Each side re-fits to its own half (the composed view has its own
      // LayoutBuilder), so the current image shrinks to fit rather than getting
      // cropped to half. Side-by-side or stacked per _compareVertical.
      final composed = Expanded(child: _composedView());
      final reference = Expanded(
        child: Center(
          child: PlatformImage(widget.referencePath, fit: BoxFit.contain),
        ),
      );
      if (_compareVertical) {
        return Column(children: [
          composed,
          Container(height: 2, color: Colors.white24),
          reference,
        ]);
      }
      return Row(children: [
        composed,
        Container(width: 2, color: Colors.white24),
        reference,
      ]);
    }
    return _composedView();
  }

  Widget _composedView() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cw = constraints.maxWidth, ch = constraints.maxHeight;
        final scale = (_baseSize.width <= 0 || _baseSize.height <= 0)
            ? 1.0
            : (cw / _baseSize.width).clamp(0.0, ch / _baseSize.height);
        final dispW = _baseSize.width * scale;
        final dispH = _baseSize.height * scale;
        final rect =
            Rect.fromLTWH((cw - dispW) / 2, (ch - dispH) / 2, dispW, dispH);

        return Stack(
          children: [
            Positioned.fromRect(
              rect: rect,
              child: Image.memory(widget.basePreview, fit: BoxFit.fill),
            ),
            for (var i = 0; i < _layers.length; i++) _layerWidget(i, rect),
            // One gesture surface drives the selected layer.
            Positioned.fill(
              child: GestureDetector(
                onScaleStart: _selected == null
                    ? null
                    : (d) {
                        final l = _layers[_selected!];
                        _startCenterN = l.centerN;
                        _startWidthN = l.widthN;
                        _startRotation = l.rotation;
                        _startFocal = d.focalPoint;
                      },
                onScaleUpdate: _selected == null
                    ? null
                    : (d) => setState(() {
                          final l = _layers[_selected!];
                          final dpx = d.focalPoint - _startFocal;
                          l.centerN = Offset(
                            (_startCenterN.dx + dpx.dx / dispW).clamp(0.0, 1.0),
                            (_startCenterN.dy + dpx.dy / dispH).clamp(0.0, 1.0),
                          );
                          l.widthN = (_startWidthN * d.scale).clamp(0.05, 3.0);
                          l.rotation = _startRotation + d.rotation;
                        }),
                onScaleEnd: _selected == null ? null : (_) => _pushHistory(),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _layerWidget(int i, Rect baseRect) {
    final l = _layers[i];
    final cx = baseRect.left + l.centerN.dx * baseRect.width;
    final cy = baseRect.top + l.centerN.dy * baseRect.height;
    final w = l.widthN * baseRect.width;
    final h = w * (l.image.height / l.image.width);
    return Positioned(
      left: cx - w / 2,
      top: cy - h / 2,
      width: w,
      height: h,
      child: IgnorePointer(
        child: Transform.rotate(
          angle: l.rotation,
          child: Opacity(
            opacity: l.opacity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: _selected == i
                    ? Border.all(color: Colors.amber, width: 2)
                    : null,
              ),
              child: RawImage(image: l.image, fit: BoxFit.fill),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLayerStrip(ThemeData theme, AppLocalizations l10n) {
    if (_layers.isEmpty) return const SizedBox.shrink();
    final sel = _selected;
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 56,
            child: Row(
              children: [
                Expanded(
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _layers.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (context, i) => GestureDetector(
                      onTap: () => setState(() => _selected = i),
                      child: Container(
                        width: 56,
                        decoration: BoxDecoration(
                          color: Colors.white10,
                          border: Border.all(
                            color: _selected == i
                                ? Colors.amber
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: RawImage(image: _layers[i].image, fit: BoxFit.contain),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.white),
                  tooltip: l10n.collageDeleteLayer,
                  onPressed: sel == null ? null : _deleteSelected,
                ),
              ],
            ),
          ),
          if (sel != null)
            Row(
              children: [
                const Icon(Icons.opacity, size: 16, color: Colors.white54),
                Expanded(
                  child: Slider(
                    min: 0.1,
                    max: 1,
                    value: _layers[sel].opacity.clamp(0.1, 1),
                    onChanged: _setOpacity,
                    onChangeEnd: (_) => _pushHistory(),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildCompareBar(ThemeData theme, AppLocalizations l10n) {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(l10n.collageCompareLayout,
              style: const TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(width: 12),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              foregroundColor: Colors.white70,
              selectedForegroundColor: Colors.white,
              selectedBackgroundColor: theme.colorScheme.primary,
              side: const BorderSide(color: Colors.white24),
              visualDensity: VisualDensity.compact,
            ),
            segments: [
              ButtonSegment(
                  value: false,
                  icon: const Icon(Icons.vertical_split),
                  tooltip: l10n.collageSideBySide),
              ButtonSegment(
                  value: true,
                  icon: const Icon(Icons.horizontal_split),
                  tooltip: l10n.collageStacked),
            ],
            selected: {_compareVertical},
            onSelectionChanged: (s) =>
                setState(() => _compareVertical = s.first),
          ),
        ],
      ),
    );
  }

  Widget _buildToolRow(ThemeData theme, AppLocalizations l10n) {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _tool(Icons.compare_arrows, l10n.collageCompare,
              selected: _compare,
              onTap: () => setState(() => _compare = !_compare)),
          _tool(Icons.auto_fix_high, l10n.collageCutout, onTap: () => _addCutout(null)),
          _tool(Icons.layers, l10n.collageOverlay, onTap: _addDirectOverlay),
        ],
      ),
    );
  }

  Widget _tool(IconData icon, String label,
      {bool selected = false, required VoidCallback onTap}) {
    final fg = selected ? Theme.of(context).colorScheme.primary : Colors.white70;
    return InkWell(
      onTap: _busy ? null : onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 84,
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: fg, size: 24),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: fg, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

/// One layer as it was when Save was tapped, with its own handle on the
/// bitmap so the render can outlive the Compose page.
class _LayerSnapshot {
  final ui.Image image;
  final Offset centerN;
  final double widthN;
  final double rotation;
  final double opacity;

  const _LayerSnapshot(
    this.image,
    this.centerN,
    this.widthN,
    this.rotation,
    this.opacity,
  );
}

/// Flattens [layers] onto [base] at full resolution — and, with [compare],
/// stitches the result next to the reference — and returns it as JPEG.
/// Disposes the layer snapshots when done. Runs after the Compose page has
/// closed, so it uses nothing from it.
Future<Uint8List> _renderCollage(
  Future<ui.Image> base,
  List<_LayerSnapshot> layers, {
  required bool compare,
  required bool vertical,
  required String referencePath,
}) async {
  try {
    final baseImage = await base;
    final w = baseImage.width, h = baseImage.height;

    final recorder = ui.PictureRecorder();
    final canvas =
        Canvas(recorder, Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()));
    canvas.drawImage(baseImage, Offset.zero, Paint());
    for (final l in layers) {
      final cx = l.centerN.dx * w;
      final cy = l.centerN.dy * h;
      final targetW = l.widthN * w;
      final s = targetW / l.image.width;
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(l.rotation);
      canvas.scale(s);
      canvas.drawImage(
        l.image,
        Offset(-l.image.width / 2, -l.image.height / 2),
        Paint()..color = Color.fromRGBO(0, 0, 0, l.opacity),
      );
      canvas.restore();
    }
    final picture = recorder.endRecording();
    final composed = await picture.toImage(w, h);
    baseImage.dispose();
    picture.dispose();

    // With Compare on, save the side-by-side (composed | reference) in the
    // chosen orientation; otherwise just the composed image.
    var finalImage = composed;
    if (compare) {
      ui.Image? refImage;
      try {
        refImage = await decodeUiImage(await readMediaBytes(referencePath));
        finalImage = await _stitch(composed, refImage, vertical);
      } finally {
        refImage?.dispose();
        composed.dispose();
      }
    }

    // Straight to JPEG from the raw pixels, off the UI thread: no PNG
    // encode + decode round trip.
    final RgbaImage pixels;
    try {
      pixels = await rgbaOf(finalImage);
    } finally {
      finalImage.dispose();
    }
    return encodeJpeg(pixels, quality: 92);
  } finally {
    for (final l in layers) {
      l.image.dispose();
    }
  }
}

/// Stitch [a] and [b] together — side by side, or stacked when [vertical] —
/// at a common height / width, preserving each image's aspect ratio, scaled
/// down so the longest edge never exceeds [maxSide].
@visibleForTesting
Future<ui.Image> stitchImagesForTest(
  ui.Image a,
  ui.Image b,
  bool vertical, {
  double maxSide = 4096,
}) =>
    _stitch(a, b, vertical, maxSide: maxSide);

Future<ui.Image> _stitch(
  ui.Image a,
  ui.Image b,
  bool vertical, {
  double maxSide = 4096,
}) async {
  final aw = a.width.toDouble(), ah = a.height.toDouble();
  final bw = b.width.toDouble(), bh = b.height.toDouble();
  final double rawW, rawH;
  final Rect rawADst, rawBDst;
  if (vertical) {
    final cw = aw > bw ? aw : bw;
    final aH = ah * cw / aw, bH = bh * cw / bw;
    rawW = cw;
    rawH = aH + bH;
    rawADst = Rect.fromLTWH(0, 0, cw, aH);
    rawBDst = Rect.fromLTWH(0, aH, cw, bH);
  } else {
    final ch = ah > bh ? ah : bh;
    final aW = aw * ch / ah, bW = bw * ch / bh;
    rawW = aW + bW;
    rawH = ch;
    rawADst = Rect.fromLTWH(0, 0, aW, ch);
    rawBDst = Rect.fromLTWH(aW, 0, bW, ch);
  }
  final maxDim = math.max(rawW, rawH);
  final downscale = maxDim > maxSide ? maxSide / maxDim : 1.0;
  final totalW = rawW * downscale;
  final totalH = rawH * downscale;
  Rect scaleRect(Rect r) => Rect.fromLTWH(
        r.left * downscale,
        r.top * downscale,
        r.width * downscale,
        r.height * downscale,
      );
  final aDst = scaleRect(rawADst);
  final bDst = scaleRect(rawBDst);

  final outW = totalW.round().clamp(1, maxSide.round());
  final outH = totalH.round().clamp(1, maxSide.round());
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, outW.toDouble(), outH.toDouble()));
  canvas.drawColor(Colors.white, BlendMode.src);
  final paint = Paint()..filterQuality = FilterQuality.high;
  canvas.drawImageRect(a, Rect.fromLTWH(0, 0, aw, ah), aDst, paint);
  canvas.drawImageRect(b, Rect.fromLTWH(0, 0, bw, bh), bDst, paint);
  final pic = recorder.endRecording();
  try {
    return await pic.toImage(outW, outH);
  } finally {
    pic.dispose();
  }
}
