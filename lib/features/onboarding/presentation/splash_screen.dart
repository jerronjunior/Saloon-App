import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/animations/luxury_animations.dart';
import '../../../core/constants/api_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/providers/app_providers.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _ringCtrl;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _ringCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();
    _navTimer = Timer(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      final auth = ref.read(authProvider);
      if (auth.isAuthenticated) {
        context.go('/home');
      } else if (auth.hasSeenOnboarding) {
        context.go('/login');
      } else {
        context.go('/onboarding');
      }
    });
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _ringCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: AmbientDepthPainter(isDark: isDark)),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 132,
                  height: 132,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedBuilder(
                        animation: _ringCtrl,
                        builder: (_, __) => CustomPaint(
                          size: const Size(132, 132),
                          painter: LuxuryOrbitalRingPainter(
                            angle: _ringCtrl.value * 6.28318,
                            color: AppColors.champagneGold,
                          ),
                        ),
                      ),
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.champagneGradient,
                          boxShadow: AppColors.goldGlowShadow,
                        ),
                        child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 42),
                      )
                          .animate()
                          .scale(
                            begin: const Offset(0.65, 0.65),
                            end: const Offset(1, 1),
                            duration: 750.ms,
                            curve: Curves.easeOutBack,
                          )
                          .fadeIn(duration: 500.ms),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  ApiConfig.salonName,
                  style: Theme.of(context).textTheme.displayLarge,
                ).animate(delay: 250.ms).fadeIn(duration: 600.ms).slideY(begin: 0.25, end: 0),
                const SizedBox(height: 8),
                Text(
                  ApiConfig.salonTagline.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        letterSpacing: 2.2,
                        color: AppColors.warmBronze,
                      ),
                ).animate(delay: 450.ms).fadeIn(duration: 600.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
