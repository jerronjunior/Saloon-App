import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';

/// Smooth luxury fade + subtle vertical slide page transition for GoRouter.
CustomTransitionPage<void> luxuryPageTransition({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 340),
    reverseTransitionDuration: const Duration(milliseconds: 260),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.035),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Subtle 3D depth-based ambient background glow painter (60 FPS lightweight).
class AmbientDepthPainter extends CustomPainter {
  final bool isDark;
  AmbientDepthPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final topGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.champagneGold.withValues(alpha: isDark ? 0.14 : 0.18),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(center: Offset(size.width * 0.85, size.height * 0.08), radius: size.width * 0.7),
      );
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.08), size.width * 0.7, topGlow);

    final bottomGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.softBeige.withValues(alpha: isDark ? 0.07 : 0.55),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(center: Offset(size.width * 0.12, size.height * 0.72), radius: size.width * 0.65),
      );
    canvas.drawCircle(Offset(size.width * 0.12, size.height * 0.72), size.width * 0.65, bottomGlow);
  }

  @override
  bool shouldRepaint(covariant AmbientDepthPainter oldDelegate) => oldDelegate.isDark != isDark;
}

/// Glowing AI Verification laser scanner line + corner targeting brackets.
class AiScannerOverlayPainter extends CustomPainter {
  final double progress; // 0.0 -> 1.0 oscillating
  final Color accentColor;

  AiScannerOverlayPainter({
    required this.progress,
    this.accentColor = AppColors.champagneGold,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const bracketLen = 28.0;
    const pad = 16.0;
    final bracketPaint = Paint()
      ..color = accentColor
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // 4 Corner HUD Brackets
    // Top-left
    canvas.drawLine(const Offset(pad, pad), const Offset(pad + bracketLen, pad), bracketPaint);
    canvas.drawLine(const Offset(pad, pad), const Offset(pad, pad + bracketLen), bracketPaint);
    // Top-right
    canvas.drawLine(Offset(size.width - pad, pad), Offset(size.width - pad - bracketLen, pad), bracketPaint);
    canvas.drawLine(Offset(size.width - pad, pad), Offset(size.width - pad, pad + bracketLen), bracketPaint);
    // Bottom-left
    canvas.drawLine(Offset(pad, size.height - pad), Offset(pad + bracketLen, size.height - pad), bracketPaint);
    canvas.drawLine(Offset(pad, size.height - pad), Offset(pad, size.height - pad - bracketLen), bracketPaint);
    // Bottom-right
    canvas.drawLine(
      Offset(size.width - pad, size.height - pad),
      Offset(size.width - pad - bracketLen, size.height - pad),
      bracketPaint,
    );
    canvas.drawLine(
      Offset(size.width - pad, size.height - pad),
      Offset(size.width - pad, size.height - pad - bracketLen),
      bracketPaint,
    );

    // Sweeping glowing laser line
    final y = pad + 8 + (size.height - (pad + 8) * 2) * progress;
    final glowRect = Rect.fromLTWH(pad + 4, y - 24, size.width - (pad + 4) * 2, 48);
    final glowPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          accentColor.withValues(alpha: 0.35),
          accentColor.withValues(alpha: 0.05),
          Colors.transparent,
        ],
      ).createShader(glowRect);
    canvas.drawRect(glowRect, glowPaint);

    final linePaint = Paint()
      ..shader = LinearGradient(
        colors: [
          accentColor.withValues(alpha: 0.0),
          accentColor,
          Colors.white,
          accentColor,
          accentColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(pad, y, size.width - pad * 2, 2))
      ..strokeWidth = 2.6;
    canvas.drawLine(Offset(pad + 6, y), Offset(size.width - pad - 6, y), linePaint);
  }

  @override
  bool shouldRepaint(covariant AiScannerOverlayPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.accentColor != accentColor;
}

/// Delicate rotating orbital ring for Splash & Floating AI Orb.
class LuxuryOrbitalRingPainter extends CustomPainter {
  final double angle;
  final Color color;

  LuxuryOrbitalRingPainter({required this.angle, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 4;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..shader = SweepGradient(
        transform: GradientRotation(angle),
        colors: [
          color.withValues(alpha: 0.0),
          color.withValues(alpha: 0.75),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant LuxuryOrbitalRingPainter oldDelegate) => oldDelegate.angle != angle;
}
