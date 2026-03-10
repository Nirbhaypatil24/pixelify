import 'dart:ui' show Color;

import 'package:image/image.dart' as img;

/// Maps each pixel colour in an [img.Image] to the nearest colour in a
/// predefined palette using Euclidean distance in RGB space.
class ColorQuantizer {
  /// Pre-computed list of palette entries as (r, g, b) integer triples.
  final List<(int, int, int)> _palette;

  ColorQuantizer(List<Color> palette)
      : _palette = palette
            .map((c) => (c.red, c.green, c.blue))
            .toList(growable: false);

  /// Returns the nearest palette colour index for the given [r], [g], [b].
  int nearestIndex(int r, int g, int b) {
    int bestIndex = 0;
    double bestDist = double.infinity;

    for (int i = 0; i < _palette.length; i++) {
      final (pr, pg, pb) = _palette[i];
      final dist = _distSq(r, g, b, pr, pg, pb);
      if (dist < bestDist) {
        bestDist = dist;
        bestIndex = i;
        if (dist == 0) break; // exact match – early exit
      }
    }
    return bestIndex;
  }

  /// Returns the nearest palette [Color] for the given [r], [g], [b].
  (int, int, int) nearest(int r, int g, int b) => _palette[nearestIndex(r, g, b)];

  /// Applies palette quantization in-place to every pixel of [image].
  ///
  /// Operates directly on the pixel buffer for maximum speed.
  void quantize(img.Image image) {
    for (final pixel in image) {
      final r = pixel.r.toInt();
      final g = pixel.g.toInt();
      final b = pixel.b.toInt();
      final (nr, ng, nb) = nearest(r, g, b);
      pixel
        ..r = nr
        ..g = ng
        ..b = nb;
    }
  }

  /// Squared Euclidean distance in RGB space (no sqrt needed for comparison).
  static double _distSq(int r1, int g1, int b1, int r2, int g2, int b2) {
    final dr = r1 - r2;
    final dg = g1 - g2;
    final db = b1 - b2;
    return (dr * dr + dg * dg + db * db).toDouble();
  }
}
