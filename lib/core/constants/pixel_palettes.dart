import 'dart:ui';

/// Retro game-inspired colour palettes used for pixel art colour quantization.
///
/// Each palette is a fixed list of RGB colours drawn from classic hardware.
class PixelPalettes {
  PixelPalettes._();

  // ── Game Boy (4-colour green LCD) ─────────────────────────────────────────
  static const List<Color> gameBoy = [
    Color(0xFF0F380F), // darkest green
    Color(0xFF306230), // dark green
    Color(0xFF8BAC0F), // light green
    Color(0xFF9BBC0F), // lightest green
  ];

  // ── NES (Nintendo Entertainment System – 54 colours) ──────────────────────
  // Representative subset for colour quantization speed.
  static const List<Color> nes = [
    Color(0xFF000000),
    Color(0xFF7C7C7C),
    Color(0xFFBCBCBC),
    Color(0xFFFFFFFF),
    Color(0xFFFC0000),
    Color(0xFFF83800),
    Color(0xFFFC7460),
    Color(0xFFFCBCB0),
    Color(0xFF803000),
    Color(0xFFFCA044),
    Color(0xFFF8B800),
    Color(0xFFFCE4A0),
    Color(0xFF005800),
    Color(0xFF00A800),
    Color(0xFFB8F818),
    Color(0xFFA8E430),
    Color(0xFF003058),
    Color(0xFF0078F8),
    Color(0xFF3CBCFC),
    Color(0xFFA4E4FC),
    Color(0xFF6844FC),
    Color(0xFF9878F8),
    Color(0xFFD8B8F8),
    Color(0xFFBC00BC),
    Color(0xFFF878F8),
    Color(0xFFFCBCFC),
  ];

  // ── SNES (Super Nintendo – 15-bit colour, sampled palette) ────────────────
  static const List<Color> snes = [
    Color(0xFF000000),
    Color(0xFF1C1C1C),
    Color(0xFF3C3C3C),
    Color(0xFFFFFFFF),
    Color(0xFF7C0000),
    Color(0xFFFC0000),
    Color(0xFFFC7C7C),
    Color(0xFF7C3C00),
    Color(0xFFFC7C00),
    Color(0xFFFCFC00),
    Color(0xFF007C00),
    Color(0xFF00FC00),
    Color(0xFF7CFC7C),
    Color(0xFF00007C),
    Color(0xFF0000FC),
    Color(0xFF7C7CFC),
    Color(0xFF7C007C),
    Color(0xFFFC00FC),
    Color(0xFFFC7CFC),
    Color(0xFF007C7C),
    Color(0xFF00FCFC),
    Color(0xFF7CFCFC),
    Color(0xFF503C00),
    Color(0xFF7C5000),
    Color(0xFFA07800),
    Color(0xFFC4A000),
  ];

  // ── CGA (IBM PC Color Graphics Adapter – 16 colours) ─────────────────────
  static const List<Color> cga = [
    Color(0xFF000000), // black
    Color(0xFF0000AA), // blue
    Color(0xFF00AA00), // green
    Color(0xFF00AAAA), // cyan
    Color(0xFFAA0000), // red
    Color(0xFFAA00AA), // magenta
    Color(0xFFAA5500), // brown
    Color(0xFFAAAAAA), // light grey
    Color(0xFF555555), // dark grey
    Color(0xFF5555FF), // bright blue
    Color(0xFF55FF55), // bright green
    Color(0xFF55FFFF), // bright cyan
    Color(0xFFFF5555), // bright red
    Color(0xFFFF55FF), // bright magenta
    Color(0xFFFFFF55), // yellow
    Color(0xFFFFFFFF), // white
  ];

  // ── Commodore 64 (16 colours) ─────────────────────────────────────────────
  static const List<Color> commodore64 = [
    Color(0xFF000000),
    Color(0xFFFFFFFF),
    Color(0xFF880000),
    Color(0xFFAAFFEE),
    Color(0xFFCC44CC),
    Color(0xFF00CC55),
    Color(0xFF0000AA),
    Color(0xFFEEEE77),
    Color(0xFFDD8855),
    Color(0xFF664400),
    Color(0xFFFF7777),
    Color(0xFF333333),
    Color(0xFF777777),
    Color(0xFFAAFF66),
    Color(0xFF0088FF),
    Color(0xFFBBBBBB),
  ];

  // ── Grayscale (8 levels) ──────────────────────────────────────────────────
  static const List<Color> grayscale = [
    Color(0xFF000000),
    Color(0xFF242424),
    Color(0xFF484848),
    Color(0xFF6C6C6C),
    Color(0xFF909090),
    Color(0xFFB4B4B4),
    Color(0xFFD8D8D8),
    Color(0xFFFFFFFF),
  ];

  /// Returns all available palette entries keyed by display name.
  static Map<String, List<Color>> get all => {
        'Game Boy': gameBoy,
        'NES': nes,
        'SNES': snes,
        'CGA': cga,
        'C64': commodore64,
        'Grayscale': grayscale,
      };
}
