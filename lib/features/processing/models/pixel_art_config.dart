import 'dart:ui' show Color;
import 'package:flutter/foundation.dart' show immutable;

/// Configures how an image is converted to pixel art.
@immutable
class PixelArtConfig {
  /// Size (in pixels) of each "pixel block" in the output image.
  ///
  /// Supported values: 8, 16, 32.
  final int pixelBlockSize;

  /// Named retro colour palette to quantize colours against.
  ///
  /// `null` means no palette quantization (full colour).
  final String? paletteName;

  /// The actual colour list derived from [paletteName].
  ///
  /// `null` or empty means no quantization.
  final List<Color>? palette;

  /// Whether to render a subtle grid overlay on top of the pixel blocks.
  final bool showGrid;

  const PixelArtConfig({
    this.pixelBlockSize = 16,
    this.paletteName,
    this.palette,
    this.showGrid = false,
  });

  PixelArtConfig copyWith({
    int? pixelBlockSize,
    String? paletteName,
    List<Color>? palette,
    bool? showGrid,
  }) {
    return PixelArtConfig(
      pixelBlockSize: pixelBlockSize ?? this.pixelBlockSize,
      paletteName: paletteName ?? this.paletteName,
      palette: palette ?? this.palette,
      showGrid: showGrid ?? this.showGrid,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PixelArtConfig &&
          other.pixelBlockSize == pixelBlockSize &&
          other.paletteName == paletteName &&
          other.showGrid == showGrid;

  @override
  int get hashCode =>
      Object.hash(pixelBlockSize, paletteName, showGrid);
}
