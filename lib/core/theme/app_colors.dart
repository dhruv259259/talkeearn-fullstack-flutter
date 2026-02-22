import 'package:flutter/material.dart';

/// Central app colour palette.
/// All values are private — consume via [AppColors].
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryDark = Color(0xFF4B44CC);
  static const Color primaryLight = Color(0xFF9D98FF);
  static const Color secondary = Color(0xFF00C9A7);
  static const Color secondaryDark = Color(0xFF009E84);
  static const Color accent = Color(0xFFFF6584);

  // Backgrounds
  static const Color backgroundDark = Color(0xFF0F0F1A);
  static const Color backgroundCard = Color(0xFF1A1A2E);
  static const Color backgroundElevated = Color(0xFF22223B);
  static const Color backgroundLight = Color(0xFFF4F4FB);

  // Surface
  static const Color surfaceDark = Color(0xFF16213E);
  static const Color surfaceLight = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimary = Color(0xFFEAEAFF);
  static const Color textSecondary = Color(0xFF9494B8);
  static const Color textDisabled = Color(0xFF4A4A6A);
  static const Color textLight = Color(0xFF1A1A2E);

  // Status
  static const Color success = Color(0xFF00C853);
  static const Color error = Color(0xFFFF3D57);
  static const Color warning = Color(0xFFFFB300);
  static const Color info = Color(0xFF40C4FF);

  // Divider / Border
  static const Color divider = Color(0xFF2A2A4A);
  static const Color border = Color(0xFF3A3A5C);

  // Overlay
  static const Color overlay = Color(0x80000000);

  // Caller Role
  static const Color callerBrand = Color(0xFF6C63FF);

  // Host Role
  static const Color hostBrand = Color(0xFF00C9A7);
}
