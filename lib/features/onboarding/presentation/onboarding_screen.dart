import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/luxury_3d_widgets.dart';
import '../../../shared/providers/app_providers.dart';

class _OnboardingSlide {
  final String title;
  final String description;
  final String imageUrl;
  final String badge;
  final IconData icon;

  const _OnboardingSlide({
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.badge,
    required this.icon,
  });
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _slides = [
    _OnboardingSlide(
      badge: 'BESPOKE RITUALS',
      title: 'Discover Your Beauty',
      description: 'Explore professional salon services designed for your style.',
      imageUrl:
          'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=1080&q=85',
      icon: Icons.spa_outlined,
    ),
    _OnboardingSlide(
      badge: 'THREE MASTER SPECIALISTS',
      title: 'Meet Your Beauty Experts',
      description: 'Choose your favourite beautician and book your preferred appointment.',
      imageUrl:
          'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?auto=format&fit=crop&w=1080&q=85',
      icon: Icons.groups_2_outlined,
    ),
    _OnboardingSlide(
      badge: 'INTELLIGENT STUDIO',
      title: 'Experience AI Beauty',
      description:
          'Discover new hairstyles and beauty looks with intelligent AI-powered experiences.',
      imageUrl:
          'https://images.unsplash.com/photo-1487412947147-5cebf100ffc2?auto=format&fit=crop&w=1080&q=85',
      icon: Icons.auto_awesome_rounded,
    ),
  ];

  Future<void> _finish() async {
    await ref.read(authProvider.notifier).completeOnboarding();
    if (mounted) context.go('/login');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _page == _slides.length - 1;
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: _slides.length,
            onPageChanged: (idx) => setState(() => _page = idx),
            itemBuilder: (context, idx) {
              final slide = _slides[idx];
              return Stack(
                fit: StackFit.expand,
                children: [
                  SalonNetworkImage(url: slide.imageUrl, fit: BoxFit.cover),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.0, 0.42, 0.82, 1.0],
                        colors: [
                          AppColors.deepBackground.withValues(alpha: 0.55),
                          AppColors.primaryPurple.withValues(alpha: 0.14),
                          AppColors.deepBackground.withValues(alpha: 0.85),
                          AppColors.deepBackground,
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GlassPanel(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    borderRadius: 999,
                    tint: AppColors.secondaryBackground.withValues(alpha: 0.72),
                    child: const Row(
                      children: [
                        Icon(Icons.auto_awesome, size: 14, color: AppColors.cyanAccent),
                        SizedBox(width: 6),
                        Text(
                          'LUMIÈRE ATELIER',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: _finish,
                    child: const Text(
                      'Skip',
                      style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            left: 20,
            right: 20,
            bottom: 34,
            child: GlassPanel(
              padding: const EdgeInsets.all(24),
              borderRadius: 24,
              tint: AppColors.glassFill,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: AppColors.primaryGlowShadow,
                        ),
                        child: Icon(_slides[_page].icon, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _slides[_page].badge,
                        style: const TextStyle(
                          color: AppColors.cyanAccent,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.6,
                        ),
                      ),
                    ],
                  ).animate(key: ValueKey('badge-$_page')).fadeIn(duration: 350.ms),
                  const SizedBox(height: 16),
                  Text(
                    _slides[_page].title,
                    style: Theme.of(context)
                        .textTheme
                        .displayMedium
                        ?.copyWith(color: AppColors.textPrimary),
                  )
                      .animate(key: ValueKey('title-$_page'))
                      .fadeIn(duration: 380.ms)
                      .slideY(begin: 0.14, end: 0),
                  const SizedBox(height: 8),
                  Text(
                    _slides[_page].description,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14.5,
                      height: 1.5,
                    ),
                  ).animate(key: ValueKey('desc-$_page')).fadeIn(delay: 80.ms, duration: 380.ms),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      SmoothPageIndicator(
                        controller: _controller,
                        count: _slides.length,
                        effect: const ExpandingDotsEffect(
                          dotHeight: 7,
                          dotWidth: 7,
                          activeDotColor: AppColors.primaryPurple,
                          dotColor: AppColors.border,
                          expansionFactor: 3.4,
                        ),
                      ),
                      const Spacer(),
                      LuxuryGoldButton(
                        label: isLast ? 'Get Started' : 'Next',
                        icon: isLast ? Icons.arrow_forward_rounded : null,
                        onPressed: () {
                          if (isLast) {
                            _finish();
                          } else {
                            _controller.nextPage(
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeOutCubic,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
