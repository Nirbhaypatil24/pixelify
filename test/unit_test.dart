import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:pixelify/core/constants/app_colors.dart';
import 'package:pixelify/core/constants/pixel_palettes.dart';
import 'package:pixelify/features/processing/models/pixel_art_config.dart';
import 'package:pixelify/features/processing/services/color_quantizer.dart';

void main() {
  group('PixelArtConfig', () {
    test('default values are sensible', () {
      const config = PixelArtConfig();
      expect(config.pixelBlockSize, 16);
      expect(config.palette, isNull);
      expect(config.showGrid, isFalse);
    });

    test('copyWith overrides specific fields', () {
      const config = PixelArtConfig(pixelBlockSize: 8);
      final updated = config.copyWith(pixelBlockSize: 32, showGrid: true);
      expect(updated.pixelBlockSize, 32);
      expect(updated.showGrid, isTrue);
    });

    test('equality is based on relevant fields', () {
      const a = PixelArtConfig(pixelBlockSize: 16, paletteName: 'NES');
      const b = PixelArtConfig(pixelBlockSize: 16, paletteName: 'NES');
      expect(a, equals(b));
    });
  });

  group('PixelPalettes', () {
    test('all() returns 6 palettes', () {
      expect(PixelPalettes.all.length, 6);
    });

    test('Game Boy palette has 4 colours', () {
      expect(PixelPalettes.gameBoy.length, 4);
    });

    test('CGA palette has 16 colours', () {
      expect(PixelPalettes.cga.length, 16);
    });

    test('Commodore 64 palette has 16 colours', () {
      expect(PixelPalettes.commodore64.length, 16);
    });
  });

  group('ColorQuantizer', () {
    test('returns exact match for palette colour', () {
      const palette = [Color(0xFFFF0000), Color(0xFF00FF00), Color(0xFF0000FF)];
      final quantizer = ColorQuantizer(palette);
      // Pure red should map to index 0
      expect(quantizer.nearestIndex(255, 0, 0), 0);
      // Pure green → index 1
      expect(quantizer.nearestIndex(0, 255, 0), 1);
      // Pure blue → index 2
      expect(quantizer.nearestIndex(0, 0, 255), 2);
    });

    test('maps intermediate colour to nearest palette entry', () {
      const palette = [Color(0xFF000000), Color(0xFFFFFFFF)];
      final quantizer = ColorQuantizer(palette);
      // Mid-grey (128, 128, 128) is closer to white (dist² = 3*127²=48387)
      // than to black (dist² = 3*128²=49152) — so should map to index 1.
      expect(quantizer.nearestIndex(128, 128, 128), 1);
    });
  });

  group('AppColors', () {
    test('background is not transparent', () {
      expect(AppColors.background.alpha, 255);
    });

    test('primary colour is defined', () {
      expect(AppColors.primary, isNotNull);
    });
  });
}
