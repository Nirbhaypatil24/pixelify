import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

import '../../../core/utils/permission_utils.dart';

/// Possible states of the camera.
enum CameraState {
  uninitialized,
  initializing,
  ready,
  capturing,
  error,
}

/// State management for the live camera preview and photo capture.
class CameraProvider extends ChangeNotifier {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  CameraState _state = CameraState.uninitialized;
  String? _errorMessage;

  /// Active [CameraController] or `null` before initialization.
  CameraController? get controller => _controller;

  /// Current operational state of the camera.
  CameraState get state => _state;

  /// Human-readable error message, set when [state] is [CameraState.error].
  String? get errorMessage => _errorMessage;

  /// Whether the camera preview is available for display.
  bool get isReady =>
      _state == CameraState.ready || _state == CameraState.capturing;

  /// Whether a capture is in progress.
  bool get isCapturing => _state == CameraState.capturing;

  // ── Initialization ─────────────────────────────────────────────────────────

  /// Requests camera permission then initializes the rear camera.
  Future<void> initialize() async {
    if (_state == CameraState.initializing) return;
    _setState(CameraState.initializing);

    // 1. Permission check
    final granted = await PermissionUtils.requestCameraPermission();
    if (!granted) {
      _setError('Camera permission denied.');
      return;
    }

    // 2. Enumerate cameras
    try {
      _cameras = await availableCameras();
    } catch (e) {
      _setError('Failed to enumerate cameras: $e');
      return;
    }

    if (_cameras.isEmpty) {
      _setError('No cameras found on this device.');
      return;
    }

    // 3. Prefer rear camera
    final description = _cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => _cameras.first,
    );

    // 4. Create and initialise controller
    final controller = CameraController(
      description,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await controller.initialize();
      _controller = controller;
      _setState(CameraState.ready);
    } catch (e) {
      await controller.dispose();
      _setError('Camera initialization failed: $e');
    }
  }

  // ── Capture ────────────────────────────────────────────────────────────────

  /// Takes a photo and returns the path to the temporary JPEG file.
  ///
  /// Returns `null` if the camera is not ready or capture fails.
  Future<String?> capturePhoto() async {
    if (_controller == null || !isReady || isCapturing) return null;
    _setState(CameraState.capturing);

    try {
      final file = await _controller!.takePicture();
      return file.path;
    } catch (e) {
      _setError('Capture failed: $e');
      return null;
    } finally {
      if (_state == CameraState.capturing) {
        _setState(CameraState.ready);
      }
    }
  }

  // ── Flash / torch ──────────────────────────────────────────────────────────

  /// Cycles through flash modes: off → auto → always → off.
  Future<void> cycleFlash() async {
    if (_controller == null || !isReady) return;
    final current = _controller!.value.flashMode;
    final next = switch (current) {
      FlashMode.off => FlashMode.auto,
      FlashMode.auto => FlashMode.always,
      _ => FlashMode.off,
    };
    await _controller!.setFlashMode(next);
    notifyListeners();
  }

  /// Current flash mode, or [FlashMode.off] if unavailable.
  FlashMode get flashMode =>
      _controller?.value.flashMode ?? FlashMode.off;

  // ── Camera switch ──────────────────────────────────────────────────────────

  /// Switches between front and rear camera.
  Future<void> switchCamera() async {
    if (_cameras.length < 2 || !isReady) return;

    final current = _controller!.description;
    final next = _cameras.firstWhere(
      (c) => c.lensDirection != current.lensDirection,
      orElse: () => current,
    );
    if (next == current) return;

    await _controller?.dispose();
    _controller = null;

    final newController = CameraController(
      next,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    _setState(CameraState.initializing);

    try {
      await newController.initialize();
      _controller = newController;
      _setState(CameraState.ready);
    } catch (e) {
      await newController.dispose();
      _setError('Failed to switch camera: $e');
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  void _setState(CameraState newState) {
    _state = newState;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    _state = CameraState.error;
    notifyListeners();
  }

  @override
  Future<void> dispose() async {
    await _controller?.dispose();
    super.dispose();
  }
}
