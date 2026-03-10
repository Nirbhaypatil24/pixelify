import 'package:flutter/material.dart';

/// Central color palette used across the entire app.
class AppColors {
  AppColors._();

  // ---------- Background ----------
  static const Color background = Color(0xFF0A0A0F);
  static const Color surface = Color(0xFF1A1A2E);
  static const Color surfaceVariant = Color(0xFF16213E);

  // ---------- Primary accent ----------
  static const Color primary = Color(0xFF7C3AED); // vibrant violet
  static const Color primaryLight = Color(0xFF9D5CF6);
  static const Color primaryDark = Color(0xFF5B21B6);

  // ---------- Secondary accent ----------
  static const Color secondary = Color(0xFF06B6D4); // cyan
  static const Color secondaryLight = Color(0xFF22D3EE);

  // ---------- Status ----------
  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);

  // ---------- Text ----------
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textHint = Color(0xFF475569);

  // ---------- Borders / dividers ----------
  static const Color border = Color(0xFF334155);
  static const Color divider = Color(0xFF1E293B);

  // ---------- Capture button ----------
  static const Color captureButton = Color(0xFFFFFFFF);
  static const Color captureButtonBorder = Color(0xFF7C3AED);

  // ---------- Overlay ----------
  static const Color overlayDark = Color(0xCC000000);
  static const Color overlayLight = Color(0x33FFFFFF);
}
