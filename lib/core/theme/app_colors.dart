import 'package:flutter/material.dart';

/// PakWheels-inspired AgriWheel palette + semantic aliases.
abstract final class AppColors {
  static const Color headerNavy = Color(0xFF2C3E75);
  static const Color actionBlue = Color(0xFF1E88E5);
  static const Color white = Color(0xFFFFFFFF);
  static const Color screenMuted = Color(0xFFF8F9FB);
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF757575);
  static const Color accentYellow = Color(0xFFFFC107);

  // Semantic (legacy names map to new palette)
  static const Color green = actionBlue;
  static const Color yellow = accentYellow;
  static const Color brand = actionBlue;
  static const Color primary = actionBlue;
  static const Color primaryContainer = headerNavy;
  static const Color accent = accentYellow;
  static const Color secondaryContainer = accentYellow;
  static const Color surface = white;
  static const Color surfaceLow = screenMuted;
  static const Color surfaceContainer = white;
  static const Color onPrimary = white;
  static const Color onSurface = textPrimary;
  static const Color secondary = actionBlue;
}