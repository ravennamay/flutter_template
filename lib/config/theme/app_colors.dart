import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary - Cyberpunk Cyan/Neon Blue
  static const Color primary = Color(0xFF00D9FF);
  static const Color primaryDark = Color(0xFF00B8D4);
  static const Color primaryLight = Color(0xFF4DFFFF);

  // Backgrounds - Premium Dark
  static const Color background = Color(0xFF0A0E27);
  static const Color surfaceLight = Color(0xFF131829);
  static const Color surface = Color(0xFF1A1F3A);
  static const Color surfaceDark = Color(0xFF0F1428);

  // Accent & Status
  static const Color accent = Color(0xFF6C5CE7);
  static const Color success = Color(0xFF00D9A3);
  static const Color warning = Color(0xFFFFB347);
  static const Color error = Color(0xFFFF4757);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B8D4);
  static const Color textTertiary = Color(0xFF808BA3);

  // Borders & Dividers
  static const Color borderLight = Color(0xFF2A2F4B);
  static const Color borderMedium = Color(0xFF3A3F5B);
  static const Color borderDark = Color(0xFF1A1F3A);

  // Glassmorphism
  static const Color glassLight = Color(0x1AFFFFFF);
  static const Color glassDark = Color(0x0A0E27);

  // Gradient
  static const List<Color> gradientPrimary = [
    Color(0xFF00D9FF),
    Color(0xFF6C5CE7),
  ];

  static const List<Color> gradientDanger = [
    Color(0xFFFF4757),
    Color(0xFFFFB347),
  ];

  static const List<Color> gradientSuccess = [
    Color(0xFF00D9A3),
    Color(0xFF00D9FF),
  ];
}
