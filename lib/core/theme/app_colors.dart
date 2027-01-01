import 'package:flutter/material.dart';

/// Exact Luxury + Modern 3D + Glassmorphism Colour Palette.
class AppColors {
  // Light Palette (Primary)
  static const Color warmIvory = Color(0xFFFAF7F2);
  static const Color softBeige = Color(0xFFEDE4D8);
  static const Color champagneGold = Color(0xFFC8A46B);
  static const Color warmBronze = Color(0xFFA98255);
  static const Color darkCharcoal = Color(0xFF292521);
  static const Color mutedBrown = Color(0xFF82766A);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color hairlineBeige = Color(0xFFE4D9C9);

  // Dark Palette (Noir Luxury)
  static const Color noirCanvas = Color(0xFF13110F);
  static const Color noirSurface = Color(0xFF1E1A17);
  static const Color noirCard = Color(0xFF27221D);
  static const Color noirBorder = Color(0xFF3A332C);
  static const Color luminousGold = Color(0xFFD9B67F);
  static const Color alabaster = Color(0xFFF6F1EA);
  static const Color mutedTaupe = Color(0xFFA69B90);

  // Semantic Status
  static const Color sageGreen = Color(0xFF3D7A5A);
  static const Color amberGold = Color(0xFFC78E32);
  static const Color roseRed = Color(0xFFB94B4B);

  static const LinearGradient champagneGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD8B884), champagneGold, warmBronze],
  );

  static const LinearGradient darkCharcoalGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF35302B), darkCharcoal, Color(0xFF1B1815)],
  );

  static List<BoxShadow> soft3DShadow(bool isDark) => isDark
      ? [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ]
      : [
          BoxShadow(
            color: darkCharcoal.withValues(alpha: 0.06),
            blurRadius: 26,
            spreadRadius: -2,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: warmBronze.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ];

  static List<BoxShadow> goldGlowShadow = [
    BoxShadow(
      color: champagneGold.withValues(alpha: 0.36),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];
}
