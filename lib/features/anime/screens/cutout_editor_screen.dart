import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../services/isnet_model_store.dart';
import '../widgets/isnet_cutout_panel.dart';
import '../widgets/mlkit_cutout_panel.dart';

/// Whether the current platform supports ML Kit subject segmentation.
/// iOS plugin in `google_mlkit_subject_segmentation` is an unimplemented stub,
/// and desktop/web are unsupported, so only Android is enabled.
bool get mlkitCutoutSupported => !kIsWeb && Platform.isAndroid;

/// Cuts a transparent-PNG subject out of [sourcePath] (e.g. an anime reference
/// frame) and pops the result bytes back to the caller via `Navigator.pop`.
/// User picks the engine: isnet-anime (ONNX, box/brush/refine) or ML Kit
/// (Google subject detection, box/pick/feather). Used by the collage tool to
/// grab a character to paste onto a photo.
enum CutoutEngine { isnet, mlkit }

class CutoutEditorScreen extends StatefulWidget {
  final String sourcePath;
  final IsnetModelStore? modelStore;
  const CutoutEditorScreen({super.key, required this.sourcePath, this.modelStore});

  @override
  State<CutoutEditorScreen> createState() => _CutoutEditorScreenState();
}

class _CutoutEditorScreenState extends State<CutoutEditorScreen> {
  CutoutEngine _engine = CutoutEngine.isnet;
  Uint8List? _result;

  void _onResult(Uint8List? png) => setState(() => _result = png);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (kIsWeb) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.cutoutTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.cutoutWebUnavailable,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    final source = File(widget.sourcePath);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.cutoutTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: TextButton(
              onPressed:
                  _result == null ? null : () => Navigator.of(context).pop(_result),
              child: Text(l10n.cutoutUseAction),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (mlkitCutoutSupported)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SegmentedButton<CutoutEngine>(
                segments: const [
                  ButtonSegment(
                      value: CutoutEngine.isnet,
                      icon: Icon(Icons.auto_fix_high),
                      label: Text('isnet')),
                  ButtonSegment(
                      value: CutoutEngine.mlkit,
                      icon: Icon(Icons.android),
                      label: Text('ML Kit')),
                ],
                selected: {_engine},
                onSelectionChanged: (s) => setState(() {
                  _engine = s.first;
                  _result = null; // different engine → different result
                }),
              ),
            ),
          Expanded(
            // Key by engine so switching rebuilds the panel fresh.
            // On desktop/web, always use IsnetCutoutPanel.
            child: (!mlkitCutoutSupported || _engine == CutoutEngine.isnet)
                ? IsnetCutoutPanel(
                    key: const ValueKey('isnet'),
                    source: source,
                    modelStore: widget.modelStore,
                    onResult: _onResult,
                  )
                : MlkitCutoutPanel(
                    key: const ValueKey('mlkit'),
                    source: source,
                    onResult: _onResult,
                  ),
          ),
        ],
      ),
    );
  }
}
