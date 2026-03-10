import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../../../processing/models/pixel_art_config.dart';
import '../../../processing/services/pixelation_service.dart';
import '../../../../core/constants/pixel_palettes.dart';

/// Possible states of the result screen.
enum ResultState {
  idle,
  processing,
  ready,
  saving,
  error,
}

/// State management for the result (pixel art display) screen.
class ResultProvider extends ChangeNotifier {
  final PixelationService _service = const PixelationService();

  ResultState _state = ResultState.idle;
  String? _originalPath;
  Uint8List? _pixelBytes;
  PixelArtConfig _config = const PixelArtConfig();
  String? _errorMessage;

  // ── Getters ────────────────────────────────────────────────────────────────

  ResultState get state => _state;
  String? get originalPath => _originalPath;
  Uint8List? get pixelBytes => _pixelBytes;
  PixelArtConfig get config => _config;
  String? get errorMessage => _errorMessage;

  bool get isReady => _state == ResultState.ready;
  bool get isProcessing => _state == ResultState.processing;

  // ── Setters ────────────────────────────────────────────────────────────────

  /// Stores the initial result after capture & processing.
  void setResult({
    required String originalPath,
    required Uint8List pixelBytes,
    required PixelArtConfig config,
  }) {
    _originalPath = originalPath;
    _pixelBytes = pixelBytes;
    _config = config;
    _setState(ResultState.ready);
  }

  // ── Re-processing ──────────────────────────────────────────────────────────

  /// Applies [newConfig] to the original image and refreshes [pixelBytes].
  Future<void> applyConfig(PixelArtConfig newConfig) async {
    if (_originalPath == null) return;
    if (newConfig == _config) return; // nothing changed

    _config = newConfig;
    _setState(ResultState.processing);

    try {
      _pixelBytes = await _service.process(_originalPath!, newConfig);
      _setState(ResultState.ready);
    } catch (e) {
      _errorMessage = e.toString();
      _setState(ResultState.error);
    }
  }

  /// Updates the pixel block size and re-processes the image.
  Future<void> setPixelSize(int size) async {
    await applyConfig(_config.copyWith(pixelBlockSize: size));
  }

  /// Updates the colour palette and re-processes the image.
  Future<void> setPalette(String? name) async {
    final palette = name != null ? PixelPalettes.all[name] : null;
    await applyConfig(
      _config.copyWith(paletteName: name, palette: palette),
    );
  }

  /// Toggles the pixel grid overlay and re-processes.
  Future<void> toggleGrid() async {
    await applyConfig(_config.copyWith(showGrid: !_config.showGrid));
  }

  // ── Cleanup ────────────────────────────────────────────────────────────────

  /// Clears result state (called when user returns to camera).
  void clear() {
    _originalPath = null;
    _pixelBytes = null;
    _config = const PixelArtConfig();
    _errorMessage = null;
    _setState(ResultState.idle);
  }

  void _setState(ResultState s) {
    _state = s;
    notifyListeners();
  }
}
