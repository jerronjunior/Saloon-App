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
    transitionDuration: const Duration(milliseconds: 320),
    reverseTransitionDuration: const Duration(milliseconds: 240),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Dark Luxury Gradient Background Painter matching:
/// - linear-gradient(160deg, #10152B 0%, #080B1A 65%, #17102F 100%)
/// - radial-gradient(circle at 15% 10%, rgba(118, 87, 255, 0.16), transparent 35%)
/// - radial-gradient(circle at 85% 80%, rgba(65, 105, 255, 0.12), transparent 35%)
class AmbientDepthPainter extends CustomPainter {
  final bool isDark;
  AmbientDepthPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    if (isDark) {
      final bgPaint = Paint()..shader = AppColors.darkBackgroundGradient.createShader(rect);
      canvas.drawRect(rect, bgPaint);

      // Top-left radial purple glow (15%, 10%)
      final purpleCenter = Offset(size.width * 0.15, size.height * 0.10);
      final purpleRadius = math.max(size.width, size.height) * 0.42;
      final purpleGlow = Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.primaryPurple.withValues(alpha: 0.20),
            AppColors.electricViolet.withValues(alpha: 0.07),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: purpleCenter, radius: purpleRadius));
      canvas.drawCircle(purpleCenter, purpleRadius, purpleGlow);

      // Bottom-right radial royal blue glow (85%, 80%)
      final blueCenter = Offset(size.width * 0.85, size.height * 0.80);
      final blueRadius = math.max(size.width, size.height) * 0.42;
      final blueGlow = Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.royalBlue.withValues(alpha: 0.16),
            AppColors.cyanAccent.withValues(alpha: 0.05),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: blueCenter, radius: blueRadius));
      canvas.drawCircle(blueCenter, blueRadius, blueGlow);
    } else {
      final bgPaint = Paint()..color = AppColors.lightBackground;
      canvas.drawRect(rect, bgPaint);

      final lightPurple = Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.primaryPurple.withValues(alpha: 0.09),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(
            center: Offset(size.width * 0.15, size.height * 0.10),
            radius: size.width * 0.65,
          ),
        );
      canvas.drawCircle(
        Offset(size.width * 0.15, size.height * 0.10),
        size.width * 0.65,
        lightPurple,
      );

      final lightBlue = Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.cyanAccent.withValues(alpha: 0.09),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(
            center: Offset(size.width * 0.85, size.height * 0.82),
            radius: size.width * 0.6,
          ),
        );
      canvas.drawCircle(
        Offset(size.width * 0.85, size.height * 0.82),
        size.width * 0.6,
        lightBlue,
      );
    }
  }

  @override
  bool shouldRepaint(covariant AmbientDepthPainter oldDelegate) => oldDelegate.isDark != isDark;
}

/// Glowing AI Verification laser scanner line + corner HUD targeting brackets.
class AiScannerOverlayPainter extends CustomPainter {
  final double progress;
  final Color accentColor;

  AiScannerOverlayPainter({
    required this.progress,
    this.accentColor = AppColors.cyanAccent,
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

    canvas.drawLine(const Offset(pad, pad), const Offset(pad + bracketLen, pad), bracketPaint);
    canvas.drawLine(const Offset(pad, pad), const Offset(pad, pad + bracketLen), bracketPaint);
    canvas.drawLine(
      Offset(size.width - pad, pad),
      Offset(size.width - pad - bracketLen, pad),
      bracketPaint,
    );
    canvas.drawLine(
      Offset(size.width - pad, pad),
      Offset(size.width - pad, pad + bracketLen),
      bracketPaint,
    );
    canvas.drawLine(
      Offset(pad, size.height - pad),
      Offset(pad + bracketLen, size.height - pad),
      bracketPaint,
    );
    canvas.drawLine(
      Offset(pad, size.height - pad),
      Offset(pad, size.height - pad - bracketLen),
      bracketPaint,
    );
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

    final y = pad + 8 + (size.height - (pad + 8) * 2) * progress;
    final glowRect = Rect.fromLTWH(pad + 4, y - 28, size.width - (pad + 4) * 2, 56);
    final glowPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          AppColors.primaryPurple.withValues(alpha: 0.35),
          accentColor.withValues(alpha: 0.25),
          Colors.transparent,
        ],
      ).createShader(glowRect);
    canvas.drawRect(glowRect, glowPaint);

    final linePaint = Paint()
      ..shader = LinearGradient(
        colors: [
          accentColor.withValues(alpha: 0.0),
          AppColors.primaryPurple,
          accentColor,
          Colors.white,
          accentColor,
          AppColors.primaryPurple,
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

/// Delicate rotating purple-cyan orbital ring for Splash & Floating AI Orb.
class LuxuryOrbitalRingPainter extends CustomPainter {
  final double angle;
  final Color color;

  LuxuryOrbitalRingPainter({
    required this.angle,
    this.color = AppColors.cyanAccent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 4;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..shader = SweepGradient(
        transform: GradientRotation(angle),
        colors: [
          color.withValues(alpha: 0.0),
          AppColors.primaryPurple.withValues(alpha: 0.8),
          color.withValues(alpha: 0.9),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant LuxuryOrbitalRingPainter oldDelegate) => oldDelegate.angle != angle;
}
