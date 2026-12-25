import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show compute, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import '../../../core/database/database.dart' show NewReferenceImage;
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/platform_media.dart';
import '../../library/providers/place_providers.dart' show placeRepositoryProvider;
import '../../library/widgets/place_page_parts.dart' show framePath, framePathOnDevice;
import '../providers/camera_provider.dart';
import '../widgets/camera_preview_frame.dart';
import '../widgets/capture_sheets.dart';

enum _CameraFrameMode { native, screenFill }

class _CropArgs {
  final Uint8List bytes;
  final double targetAspectRatio;

  const _CropArgs({
    required this.bytes,
    required this.targetAspectRatio,
  });
}

Future<Uint8List?> _cropPhotoToAspectInIsolate(_CropArgs args) async {
  final decoded = img.decodeImage(args.bytes);
  if (decoded == null) return null;

  final oriented = img.bakeOrientation(decoded);
  final imageAspectRatio = oriented.width / oriented.height;

  var cropX = 0;
  var cropY = 0;
  var cropWidth = oriented.width;
  var cropHeight = oriented.height;

  if (imageAspectRatio > args.targetAspectRatio) {
    cropWidth = (oriented.height * args.targetAspectRatio).round();
    cropX = ((oriented.width - cropWidth) / 2).round();
  } else if (imageAspectRatio < args.targetAspectRatio) {
    cropHeight = (oriented.width / args.targetAspectRatio).round();
    cropY = ((oriented.height - cropHeight) / 2).round();
  }

  final cropped = img.copyCrop(
    oriented,
    x: cropX,
    y: cropY,
    width: cropWidth,
    height: cropHeight,
  );
  return Uint8List.fromList(img.encodeJpg(cropped, quality: 95));
}

class CameraScreen extends ConsumerStatefulWidget {
  /// The place the shot is for, when the camera was opened from one.
  final String? placeKey;

  /// The trip the shot is filed under; see [openCaptureInEditor].
  final String? tripId;

  /// The trip stop the shot is for (holds synced frames scoped by stop ID).
  final String? stopId;

  /// The place's frame to start on, when the camera was opened from one.
  final String? frameId;

  const CameraScreen({
    super.key,
    this.placeKey,
    this.tripId,
    this.stopId,
    this.frameId,
  });

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen>
    with WidgetsBindingObserver {
  int _cameraInitSeq = 0;
  Future<void> _disposeQueue = Future.value();
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  int _cameraIndex = 0;
  FlashMode _flashMode = FlashMode.off;
  bool _flashSupported = true;
  bool _isCameraReady = false;
  bool _isTakingPicture = false;
  Offset _gestureStartOffset = Offset.zero;
  Offset _gestureStartFocalPoint = Offset.zero;
  double _gestureStartScale = 1;
  double _minZoom = 1;
  double _maxZoom = 1;
  double _currentZoom = 1;
  double _gestureStartZoom = 1;
  _CameraFrameMode _frameMode = _CameraFrameMode.native;

  /// The place's frames on the device, to switch between with ‹ › once one
  /// of them is the reference.
  List<NewReferenceImage> _placeFrames = const [];
  Map<String, String> _resolvedFramePaths = const {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }
    Future.microtask(() {
      if (!mounted) return;
      ref.read(cameraProvider.notifier).initialize(widget.placeKey);
      _initializeCameras();
      if (widget.placeKey != null ||
          widget.stopId != null ||
          widget.frameId != null) {
        _loadPlaceFrames(
          widget.placeKey,
          stopId: widget.stopId,
          tripId: widget.tripId,
          startOn: widget.frameId,
        );
      }
    });
  }

  /// Loads [placeKey] and/or [stopId]'s frames for ‹ ›, and starts on
  /// [startOn] (or the first available frame when omitted).
  Future<void> _loadPlaceFrames(
    String? placeKey, {
    String? stopId,
    String? tripId,
    String? startOn,
  }) async {
    var frames = await spotFramesOnDevice(
      ref,
      placeKey: placeKey,
      stopId: stopId,
      tripId: tripId,
    );
    if (!mounted) return;

    NewReferenceImage? start;
    if (startOn != null) {
      start = frames.where((f) => f.id == startOn).firstOrNull;
      if (start == null) {
        final direct =
            await ref.read(placeRepositoryProvider).getReferenceImage(startOn);
        if (!mounted) return;
        if (direct != null) {
          final directPath = await framePath(ref, direct);
          if (!mounted) return;
          if (directPath != null) {
            start = direct;
            frames = [direct, ...frames];
          }
        }
      }
    } else if (frames.isNotEmpty) {
      start = frames.first;
    }

    final resolvedPaths = <String, String>{};
    for (final f in frames) {
      final path = (start != null && f.id == start.id)
          ? await framePath(ref, f)
          : await framePathOnDevice(ref, f);
      if (!mounted) return;
      final resolved = path ?? _framePathOrUrl(f);
      if (resolved != null) resolvedPaths[f.id] = resolved;
    }

    setState(() {
      _placeFrames = frames;
      _resolvedFramePaths = {..._resolvedFramePaths, ...resolvedPaths};
    });

    final startPath = start == null ? null : resolvedPaths[start.id];
    if (start != null &&
        startPath != null &&
        ref.read(cameraProvider).effectiveReferencePath == null) {
      ref.read(cameraProvider.notifier).setReferencePath(
            startPath,
            referenceImageId: start.id,
          );
    }
  }

  String? _framePathOrUrl(NewReferenceImage frame) {
    final local = frame.localPath;
    if (local != null && local.isNotEmpty) {
      if (!kIsWeb || isRemoteOrMemoryUri(local)) return local;
    }
    final remote = frame.remoteUrl;
    if (remote != null && remote.isNotEmpty) return remote;
    return null;
  }

  /// The reference's place in [_placeFrames]; null when it isn't one of them.
  int? _frameIndex(CameraState camState) {
    final i = _placeFrames.indexWhere((f) => f.id == camState.referenceImageId);
    return i < 0 ? null : i;
  }

  /// Shows the place's frame [step] away, keeping the overlay where it is.
  void _switchFrame(CameraState camState, int step) {
    final i = _frameIndex(camState);
    if (i == null || _placeFrames.length < 2) return;
    final next = _placeFrames[(i + step) % _placeFrames.length];
    final nextPath = _resolvedFramePaths[next.id] ?? _framePathOrUrl(next);
    if (nextPath == null) return;
    ref
        .read(cameraProvider.notifier)
        .switchReferencePath(nextPath, referenceImageId: next.id);
  }

  Future<void> _disposeControllerSerialized(CameraController? controller) {
    if (controller == null) return _disposeQueue;
    return _disposeQueue = _disposeQueue.then((_) async {
      try {
        await controller.dispose();
      } catch (e) {
        debugPrint('[CameraScreen] Controller dispose error: $e');
      }
    });
  }

  Future<void> _detachAndDisposeController() {
    final controller = _controller;
    _controller = null;
    if (mounted) setState(() => _isCameraReady = false);
    return _disposeControllerSerialized(controller);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      _cameraInitSeq++;
      unawaited(_detachAndDisposeController());
    } else if (state == AppLifecycleState.resumed) {
      if (!mounted) return;
      if (_cameras.isNotEmpty) {
        unawaited(_initializeCamera(_cameras[_cameraIndex]));
      } else {
        unawaited(_initializeCameras());
      }
    }
  }

  @override
  void dispose() {
    _cameraInitSeq++;
    WidgetsBinding.instance.removeObserver(this);
    final controller = _controller;
    _controller = null;
    unawaited(_disposeControllerSerialized(controller));
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    super.dispose();
  }

  Future<void> _initializeCameras() async {
    final seq = _cameraInitSeq;
    try {
      if (!kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux)) {
        if (mounted) {
          ref.read(cameraProvider.notifier).setCameraError(
                context.l10n.cameraDesktopUnsupported,
              );
        }
        return;
      }
      final cameras = await availableCameras();
      if (!mounted || seq != _cameraInitSeq) return;

      if (cameras.isEmpty) {
        ref.read(cameraProvider.notifier).setCameraError(context.l10n.cameraNotFound);
        return;
      }

      final backCameraIndex = cameras.indexWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
      );

      _cameras = cameras;
      _cameraIndex = backCameraIndex == -1 ? 0 : backCameraIndex;
      await _initializeCamera(_cameras[_cameraIndex]);
    } on CameraException catch (e) {
      if (!mounted || seq != _cameraInitSeq) return;
      ref
          .read(cameraProvider.notifier)
          .setCameraError(context.l10n.cameraUnavailable(e.description ?? e.code));
    } catch (e) {
      if (!mounted || seq != _cameraInitSeq) return;
      ref.read(cameraProvider.notifier).setCameraError(context.l10n.cameraError(e.toString()));
    }
  }

  Future<void> _initializeCamera(CameraDescription camera) async {
    if (!mounted) return;
    final seq = ++_cameraInitSeq;
    await _detachAndDisposeController();
    if (!mounted || seq != _cameraInitSeq) return;

    final controller = CameraController(
      camera,
      ResolutionPreset.max,
      enableAudio: false,
    );

    try {
      await controller.initialize();
      if (!mounted || seq != _cameraInitSeq) {
        unawaited(_disposeControllerSerialized(controller));
        return;
      }
      var flashSupported = true;
      try {
        await controller.setFlashMode(_flashMode);
      } catch (_) {
        // Webcams and browsers without torch capabilities throw here.
        flashSupported = false;
      }
      if (!mounted || seq != _cameraInitSeq) {
        unawaited(_disposeControllerSerialized(controller));
        return;
      }
      double minZoom = 1;
      double maxZoom = 1;
      double initialZoom = 1;
      try {
        minZoom = await controller.getMinZoomLevel();
        maxZoom = await controller.getMaxZoomLevel();
        initialZoom = math.max(1, minZoom).clamp(minZoom, maxZoom).toDouble();
        if (maxZoom > minZoom) {
          await controller.setZoomLevel(initialZoom);
        }
      } catch (_) {
        minZoom = 1;
        maxZoom = 1;
        initialZoom = 1;
      }
      if (!mounted || seq != _cameraInitSeq) {
        unawaited(_disposeControllerSerialized(controller));
        return;
      }
      _controller = controller;
      setState(() {
        _flashSupported = flashSupported;
        _minZoom = minZoom;
        _maxZoom = maxZoom;
        _currentZoom = initialZoom;
        _isCameraReady = true;
      });
    } on CameraException catch (e) {
      unawaited(_disposeControllerSerialized(controller));
      if (!mounted || seq != _cameraInitSeq) return;
      ref
          .read(cameraProvider.notifier)
          .setCameraError(context.l10n.cameraUnavailable(e.description ?? e.code));
    } catch (e) {
      unawaited(_disposeControllerSerialized(controller));
      if (!mounted || seq != _cameraInitSeq) return;
      ref.read(cameraProvider.notifier).setCameraError(context.l10n.cameraError(e.toString()));
    }
  }

  Future<void> _takePicture() async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        _isTakingPicture) {
      return;
    }

    try {
      setState(() => _isTakingPicture = true);
      if (!kIsWeb) HapticFeedback.mediumImpact();
      final screenSize = MediaQuery.sizeOf(context);
      final screenAspectRatio = screenSize.width / screenSize.height;
      final file = await controller.takePicture();
      if (!mounted) return;
      final visiblePath = _frameMode == _CameraFrameMode.screenFill
          ? await _cropPhotoToAspect(file, screenAspectRatio)
          : file.path;
      if (!mounted) return;

      // Hand the capture off to the standalone photo editor by route
      // rather than swapping screens inline — keeps the camera's
      // controller alive underneath, so popping out of the editor
      // (back, save, or discard) returns straight to live preview
      // without re-running camera init.
      //
      // When the camera was opened without a place (Anime Camera entry
      // from the home screen), the editor opens with no place: the photo
      // goes to the phone's gallery, and the editor's place button can
      // save it into a place from the library or a new one as well.
      //
      // If the user already picked a place earlier via the frames button
      // (which writes to `cameraProvider.placeKey`), the editor starts
      // with that one.
      final camState = ref.read(cameraProvider);
      openCaptureInEditor(
        context,
        photoPath: visiblePath,
        placeKey: widget.placeKey ?? camState.placeKey,
        tripId: widget.tripId,
        referencePath: camState.effectiveReferencePath,
        referenceImageId: camState.referenceImageId,
      );
    } on CameraException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.cameraCaptureFailed(e.description ?? e.code))),
      );
    } finally {
      if (mounted) setState(() => _isTakingPicture = false);
    }
  }

  Future<String> _cropPhotoToAspect(
    XFile photoFile,
    double targetAspectRatio,
  ) async {
    try {
      final sourceBytes = await photoFile.readAsBytes();
      final croppedBytes = await compute(
        _cropPhotoToAspectInIsolate,
        _CropArgs(
          bytes: sourceBytes,
          targetAspectRatio: targetAspectRatio,
        ),
      );
      if (croppedBytes == null) return photoFile.path;
      if (kIsWeb) {
        return XFile.fromData(
          croppedBytes,
          mimeType: 'image/jpeg',
          name: 'capture_screen.jpg',
        ).path;
      }
      final replaced = photoFile.path.replaceFirst(
        RegExp(r'\.(jpe?g|png)$', caseSensitive: false),
        '_screen.jpg',
      );
      final targetPath =
          replaced == photoFile.path ? '${photoFile.path}_screen.jpg' : replaced;
      await File(targetPath).writeAsBytes(croppedBytes);
      return targetPath;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.cameraScreenCropFailed(e.toString()))),
        );
      }
      return photoFile.path;
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2) return;

    _cameraIndex = (_cameraIndex + 1) % _cameras.length;
    await _initializeCamera(_cameras[_cameraIndex]);
  }

  Future<void> _toggleFlash() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    final nextMode = _flashMode == FlashMode.off
        ? FlashMode.auto
        : FlashMode.off;

    try {
      await controller.setFlashMode(nextMode);
      if (!mounted) return;
      setState(() => _flashMode = nextMode);
    } on CameraException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.cameraFlashUnavailable(e.description ?? e.code)),
        ),
      );
    }
  }

  Future<void> _setZoom(double zoom) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    final nextZoom = zoom.clamp(_minZoom, _maxZoom).toDouble();

    try {
      await controller.setZoomLevel(nextZoom);
      if (!mounted) return;
      setState(() => _currentZoom = nextZoom);
    } on CameraException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.cameraZoomUnavailable(e.description ?? e.code))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final camState = ref.watch(cameraProvider);

    if (camState.error != null) {
      final l10n = context.l10n;
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  camState.error!,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                if (kIsWeb) ...[
                  FilledButton.icon(
                    onPressed: _captureViaSystemPicker,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text(l10n.cameraUseBrowserPicker),
                  ),
                  const SizedBox(height: 8),
                ],
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    l10n.cameraGoBack,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return _buildCameraScreen(camState);
  }

  Future<void> _captureViaSystemPicker() async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.camera);
      if (picked == null || !mounted) return;
      final camState = ref.read(cameraProvider);
      openCaptureInEditor(
        context,
        photoPath: picked.path,
        placeKey: widget.placeKey ?? camState.placeKey,
        tripId: widget.tripId,
        referencePath: camState.effectiveReferencePath,
        referenceImageId: camState.referenceImageId,
      );
    } on PlatformException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.cameraPickerFailed(e.message ?? e.code))),
      );
    }
  }

  Widget _buildCameraScreen(CameraState camState) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildCameraPreview(camState),
          if (camState.effectiveReferencePath != null && camState.overlayVisible)
            _buildReferenceOverlay(camState),
          _buildTopBar(camState),
          _buildBottomControls(camState),
          if (_isTakingPicture)
            Container(
              color: Colors.black.withValues(alpha: 0.18),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCameraPreview(CameraState camState) {
    final controller = _controller;

    if (!_isCameraReady ||
        controller == null ||
        !controller.value.isInitialized) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onScaleStart: camState.effectiveReferencePath == null && _maxZoom > _minZoom
          ? (_) => _gestureStartZoom = _currentZoom
          : null,
      onScaleUpdate: camState.effectiveReferencePath == null && _maxZoom > _minZoom
          ? (details) => _setZoom(_gestureStartZoom * details.scale)
          : null,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final previewSize = controller.value.previewSize;
          final rawAspect = kIsWeb
              ? ((previewSize == null || previewSize.height == 0)
                  ? controller.value.aspectRatio
                  : previewSize.width / previewSize.height)
              : (previewSize == null
                  ? controller.value.aspectRatio
                  : previewSize.height / previewSize.width);
          return CameraPreviewFrame(
            aspectRatio: rawAspect > 0 ? rawAspect : 1.0,
            fill: _frameMode == _CameraFrameMode.screenFill,
            width: constraints.maxWidth,
            child: CameraPreview(controller),
          );
        },
      ),
    );
  }

  Widget _buildReferenceOverlay(CameraState camState) {
    return Positioned.fill(
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onScaleStart: (details) {
          _gestureStartOffset = camState.overlayOffset;
          _gestureStartFocalPoint = details.focalPoint;
          _gestureStartScale = camState.overlayScale;
        },
        onScaleUpdate: (details) {
          ref
              .read(cameraProvider.notifier)
              .updateOverlayTransform(
                offset:
                    _gestureStartOffset +
                    (details.focalPoint - _gestureStartFocalPoint),
                scale: _gestureStartScale * details.scale,
              );
        },
        onDoubleTap: () => ref.read(cameraProvider.notifier).resetOverlay(),
        child: Center(
          child: Transform.translate(
            offset: camState.overlayOffset,
            child: Transform.scale(
              scale: camState.overlayScale,
              child: Opacity(
                opacity: camState.overlayOpacity,
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.86,
                    maxHeight: MediaQuery.sizeOf(context).height * 0.58,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white70, width: 1.5),
                  ),
                  child: PlatformImage(
                    camState.effectiveReferencePath!,
                    fit: BoxFit.contain,
                    cacheWidth: 1080,
                    errorBuilder: (ctx, _, _) => Container(
                      padding: const EdgeInsets.all(16),
                      color: Colors.black87,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.broken_image_outlined, color: Colors.white70, size: 32),
                          const SizedBox(height: 8),
                          Text(
                            ctx.l10n.cameraRefLoadFailed,
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(CameraState camState) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              _CameraIconButton(
                icon: Icons.arrow_back,
                onTap: () => Navigator.pop(context),
              ),
              const Spacer(),
              _CameraIconButton(
                icon: Icons.photo_library_outlined,
                onTap: _pickPlaceFrame,
              ),
              const SizedBox(width: 10),
              _FrameModeToggle(
                mode: _frameMode,
                onChanged: (mode) => setState(() => _frameMode = mode),
              ),
              if (_flashSupported) ...[
                const SizedBox(width: 10),
                _CameraIconButton(
                  icon: _flashMode == FlashMode.off
                      ? Icons.flash_off
                      : Icons.flash_auto,
                  onTap: _toggleFlash,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls(CameraState camState) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                Colors.black.withValues(alpha: 0.82),
                Colors.black.withValues(alpha: 0.38),
                Colors.transparent,
              ],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (camState.overlayVisible && _placeFrames.length > 1 && _frameIndex(camState) != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _CameraIconButton(
                      icon: Icons.chevron_left,
                      size: 38,
                      onTap: () => _switchFrame(camState, _placeFrames.length - 1),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '${_frameIndex(camState)! + 1}/${_placeFrames.length}',
                        style: const TextStyle(color: Colors.white, fontFeatures: [FontFeature.tabularFigures()]),
                      ),
                    ),
                    _CameraIconButton(
                      icon: Icons.chevron_right,
                      size: 38,
                      onTap: () => _switchFrame(camState, 1),
                    ),
                  ],
                ),
              if (camState.effectiveReferencePath != null)
                Row(
                  children: [
                    // Layers icon + opacity slider only show while the
                    // overlay is visible — when the user has tucked it
                    // away the slider would have nothing to act on, and
                    // showing it disabled just adds visual noise.
                    if (camState.overlayVisible) ...[
                      const Icon(Icons.layers,
                          color: Colors.white70, size: 18),
                      Expanded(
                        child: Slider(
                          value: camState.overlayOpacity,
                          min: 0.1,
                          max: 1,
                          activeColor: Colors.white,
                          inactiveColor: Colors.white24,
                          onChanged: (value) => ref
                              .read(cameraProvider.notifier)
                              .setOverlayOpacity(value),
                        ),
                      ),
                      _CameraIconButton(
                        // Reset translate / scale / opacity to defaults
                        // — same icon the editor uses so the two
                        // screens share the same affordance.
                        icon: Icons.restart_alt,
                        size: 38,
                        onTap: () => ref
                            .read(cameraProvider.notifier)
                            .resetOverlay(),
                      ),
                      const SizedBox(width: 8),
                    ] else
                      const Spacer(),
                    _CameraIconButton(
                      // Eye toggle: hides / shows the overlay (and its
                      // controls) without dropping the reference from
                      // state. To actually swap the reference image
                      // the user goes through the library button at
                      // the top.
                      icon: camState.overlayVisible
                          ? Icons.visibility_off
                          : Icons.visibility,
                      size: 38,
                      onTap: () => ref
                          .read(cameraProvider.notifier)
                          .toggleOverlayVisibility(),
                    ),
                  ],
                ),
              if (_maxZoom > _minZoom)
                Row(
                  children: [
                    SizedBox(
                      width: 42,
                      child: Text(
                        '${_currentZoom.toStringAsFixed(1)}x',
                        style: const TextStyle(
                          color: Colors.white,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        value: _currentZoom
                            .clamp(_minZoom, _maxZoom)
                            .toDouble(),
                        min: _minZoom,
                        max: _maxZoom,
                        activeColor: Colors.white,
                        inactiveColor: Colors.white24,
                        onChanged: (value) => _setZoom(value),
                      ),
                    ),
                    _CameraIconButton(
                      icon: Icons.center_focus_weak,
                      size: 38,
                      onTap: () => _setZoom(math.max(1, _minZoom)),
                    ),
                  ],
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _ReferenceButton(
                    referencePath: camState.placeKey == null
                        ? camState.effectiveReferencePath
                        : null,
                    emptyIcon: camState.placeKey == null
                        ? Icons.image
                        : Icons.file_upload_outlined,
                    onTap: _pickReferenceImage,
                  ),
                  _ShutterButton(isBusy: _isTakingPicture, onTap: _takePicture),
                  _CameraIconButton(
                    icon: Icons.cameraswitch,
                    size: 52,
                    onTap: _cameras.length > 1 ? _switchCamera : null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickReferenceImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    if (!mounted) return;
    // Adding a photo to a place lives on the place page's "Add photos"
    // button, so this button only sets the current camera overlay
    // reference regardless of context.
    ref.read(cameraProvider.notifier).setReferencePath(picked.path);
  }

  Future<void> _pickPlaceFrame() async {
    final placeKey = await _resolvePlaceForFrame();
    if (placeKey == null || !mounted) return;

    final samePlace = placeKey == widget.placeKey;
    final picked = await pickPlaceFrame(
      context,
      ref,
      placeKey,
      stopId: samePlace ? widget.stopId : null,
      tripId: samePlace ? widget.tripId : null,
    );
    if (picked == null || !mounted) return;
    final path = await framePath(ref, picked) ?? _framePathOrUrl(picked);
    if (path == null || !mounted) return;

    _resolvedFramePaths = {..._resolvedFramePaths, picked.id: path};
    ref
        .read(cameraProvider.notifier)
        .setReferencePath(path, referenceImageId: picked.id);
    if (_placeFrames.every((f) => f.id != picked.id)) {
      await _loadPlaceFrames(
        placeKey,
        stopId: samePlace ? widget.stopId : null,
        tripId: samePlace ? widget.tripId : null,
        startOn: picked.id,
      );
    }
  }

  Future<String?> _resolvePlaceForFrame() async {
    final current = ref.read(cameraProvider).placeKey;
    if (current != null) return current;

    final picked = await pickPlaceKey(context, ref);
    if (picked == null) return null;

    ref.read(cameraProvider.notifier).setPlaceKey(picked);
    return picked;
  }
}

class _FrameModeToggle extends StatelessWidget {
  final _CameraFrameMode mode;
  final ValueChanged<_CameraFrameMode> onChanged;

  const _FrameModeToggle({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: Colors.white12),
      ),
      padding: const EdgeInsets.all(3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _FrameModeButton(
            label: context.l10n.cameraFrameModeNative,
            selected: mode == _CameraFrameMode.native,
            onTap: () => onChanged(_CameraFrameMode.native),
          ),
          _FrameModeButton(
            label: context.l10n.cameraFrameModeFill,
            selected: mode == _CameraFrameMode.screenFill,
            onTap: () => onChanged(_CameraFrameMode.screenFill),
          ),
        ],
      ),
    );
  }
}
class _FrameModeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FrameModeButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.black : Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _CameraIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;

  const _CameraIconButton({
    required this.icon,
    required this.onTap,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? 0.35 : 1,
        child: Container(
          width: size,
          height: size,
          // Anchor every icon at the centre so swapping glyphs with
          // slightly different bounding boxes (e.g. visibility_off's
          // slash extending past the eye) doesn't visibly nudge the
          // button up or down on the swap.
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black.withValues(alpha: 0.42),
            border: Border.all(color: Colors.white12),
          ),
          child: Icon(icon, color: Colors.white, size: size * 0.48),
        ),
      ),
    );
  }
}

class _ReferenceButton extends StatelessWidget {
  final String? referencePath;
  final IconData emptyIcon;
  final VoidCallback onTap;

  const _ReferenceButton({
    required this.referencePath,
    required this.emptyIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.black.withValues(alpha: 0.42),
          border: Border.all(color: Colors.white30, width: 1.2),
        ),
        clipBehavior: Clip.antiAlias,
        child: referencePath == null
            ? Icon(emptyIcon, color: Colors.white, size: 28)
            : PlatformImage(referencePath!, fit: BoxFit.cover, cacheWidth: 200),
      ),
    );
  }
}

class _ShutterButton extends StatelessWidget {
  final bool isBusy;
  final VoidCallback onTap;

  const _ShutterButton({required this.isBusy, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isBusy ? null : onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 120),
        opacity: isBusy ? 0.55 : 1,
        child: Container(
          width: 78,
          height: 78,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 4),
          ),
          child: Container(
            margin: const EdgeInsets.all(5),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
