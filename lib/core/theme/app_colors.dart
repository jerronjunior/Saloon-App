import 'package:flutter/material.dart';

/// Premium Dark Luxury Gradient Design System
/// Deep Navy/Black Surfaces · Purple/Indigo/Royal Blue/Cyan Gradients · Glassmorphism
class AppColors {
  // Primary Dark Surfaces
  static const Color deepBackground = Color(0xFF080B1A);
  static const Color secondaryBackground = Color(0xFF10152B);
  static const Color cardBackground = Color(0xFF151B35);
  static const Color elevatedSurface = Color(0xFF1B2342);
  static const Color glassFill = Color(0xB8192041); // rgba(25, 32, 65, 0.72)

  // Gradient Colors
  static const Color primaryPurple = Color(0xFF7657FF);
  static const Color electricViolet = Color(0xFF925CFF);
  static const Color deepViolet = Color(0xFF5636C9);
  static const Color royalBlue = Color(0xFF4169FF);
  static const Color softIndigo = Color(0xFF5965D8);
  static const Color cyanAccent = Color(0xFF48C6EF);

  // Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA7AEC8);
  static const Color textMuted = Color(0xFF747D9E);

  // Semantic & Border Colors
  static const Color success = Color(0xFF35D6A0);
  static const Color warning = Color(0xFFFFB84D);
  static const Color error = Color(0xFFFF5F7E);
  static const Color border = Color(0xFF293252);
  static const Color glassBorder = Color(0x17FFFFFF); // rgba(255, 255, 255, 0.09)

  // Optional Secondary Light Mode Palette (Indigo Minimalist)
  static const Color lightBackground = Color(0xFFF4F6FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFDCE2F5);
  static const Color lightTextPrimary = Color(0xFF0D1226);
  static const Color lightTextSecondary = Color(0xFF5A6484);

  // ================= SIGNATURE GRADIENTS =================

  /// Primary Gradient: linear-gradient(135deg, #7657FF 0%, #4169FF 100%)
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryPurple, royalBlue],
  );

  /// Purple Glow Gradient: linear-gradient(135deg, #925CFF 0%, #5636C9 100%)
  static const LinearGradient purpleGlowGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [electricViolet, deepViolet],
  );

  /// Dark Background Gradient: linear-gradient(160deg, #10152B 0%, #080B1A 65%, #17102F 100%)
  static const LinearGradient darkBackgroundGradient = LinearGradient(
    begin: Alignment(-0.4, -1.0),
    end: Alignment(0.4, 1.0),
    stops: [0.0, 0.65, 1.0],
    colors: [secondaryBackground, deepBackground, Color(0xFF17102F)],
  );

  /// Card Gradient: linear-gradient(145deg, #20294D 0%, #131A35 100%)
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF20294D), Color(0xFF131A35)],
  );

  /// Accent Gradient: linear-gradient(135deg, #48C6EF 0%, #7657FF 100%)
  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cyanAccent, primaryPurple],
  );

  // ================= SHADOWS & GLOWS =================

  static List<BoxShadow> glassCardShadow(bool isDark) => isDark
      ? [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.34),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: primaryPurple.withValues(alpha: 0.08),
            blurRadius: 20,
            spreadRadius: -4,
            offset: const Offset(0, 4),
          ),
        ]
      : [
          BoxShadow(
            color: const Color(0xFF151B35).withValues(alpha: 0.07),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ];

  static List<BoxShadow> primaryGlowShadow = [
    BoxShadow(
      color: primaryPurple.withValues(alpha: 0.42),
      blurRadius: 22,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: royalBlue.withValues(alpha: 0.22),
      blurRadius: 14,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> cyanGlowShadow = [
    BoxShadow(
      color: cyanAccent.withValues(alpha: 0.35),
      blurRadius: 20,
      offset: const Offset(0, 6),
    ),
  ];
}
