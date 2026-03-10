import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../../core/utils/image_utils.dart';
import '../models/pixel_art_config.dart';
import 'color_quantizer.dart';

/// Converts a captured photo into pixel art entirely on-device.
///
/// The algorithm:
///   1. Load the source image.
///   2. Downscale by [PixelArtConfig.pixelBlockSize] using nearest-neighbor.
///   3. Optionally colour-quantize against a retro palette.
///   4. Upscale back to the original dimensions using nearest-neighbor
///      (this produces the iconic blocky pixel art look).
///   5. Optionally draw a subtle grid overlay.
///   6. Encode the result to PNG and return the bytes.
///
/// All heavy work runs inside a [Isolate] so the UI thread is never blocked.
class PixelationService {
  const PixelationService();

  /// Converts the image at [sourcePath] using [config] and returns PNG bytes.
  ///
  /// Throws if the image cannot be decoded.
  Future<Uint8List> process(String sourcePath, PixelArtConfig config) async {
    // Load source bytes on the UI thread (cheap IO read).
    final sourceImage = await ImageUtils.loadImage(sourcePath);
    if (sourceImage == null) {
      throw Exception('Failed to decode image at $sourcePath');
    }

    // Run the actual pixelation inside an isolate.
    return Isolate.run(() => _pixelate(sourceImage, config));
  }

  /// Pure synchronous pixelation function – safe to run in an isolate.
  static Uint8List _pixelate(img.Image source, PixelArtConfig config) {
    final blockSize = config.pixelBlockSize.clamp(1, 64);
    final origW = source.width;
    final origH = source.height;

    // ── Step 1: downscale ────────────────────────────────────────────────────
    final smallW = (origW / blockSize).ceil().clamp(1, origW);
    final smallH = (origH / blockSize).ceil().clamp(1, origH);

    final small = img.copyResize(
      source,
      width: smallW,
      height: smallH,
      interpolation: img.Interpolation.nearest,
    );

    // ── Step 2: colour quantization ──────────────────────────────────────────
    if (config.palette != null && config.palette!.isNotEmpty) {
      final quantizer = ColorQuantizer(config.palette!);
      quantizer.quantize(small);
    }

    // ── Step 3: upscale back to original size ────────────────────────────────
    final pixelated = img.copyResize(
      small,
      width: origW,
      height: origH,
      interpolation: img.Interpolation.nearest,
    );

    // ── Step 4: optional grid overlay ────────────────────────────────────────
    if (config.showGrid) {
      _drawGrid(pixelated, blockSize);
    }

    // ── Step 5: encode ───────────────────────────────────────────────────────
    return Uint8List.fromList(img.encodePng(pixelated));
  }

  /// Draws a 1-pixel-wide semi-transparent dark grid aligned to [blockSize].
  static void _drawGrid(img.Image image, int blockSize) {
    final gridColor = img.ColorRgba8(0, 0, 0, 80); // dark, semi-transparent

    // Vertical grid lines
    for (int x = 0; x < image.width; x += blockSize) {
      for (int y = 0; y < image.height; y++) {
        image.setPixel(x, y, gridColor);
      }
    }
    // Horizontal grid lines
    for (int y = 0; y < image.height; y += blockSize) {
      for (int x = 0; x < image.width; x++) {
        image.setPixel(x, y, gridColor);
      }
    }
  }
}
