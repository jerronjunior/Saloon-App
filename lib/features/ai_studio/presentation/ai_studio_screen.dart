import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/luxury_3d_widgets.dart';
import '../../../shared/providers/app_providers.dart';

class AiStudioScreen extends ConsumerWidget {
  const AiStudioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedCount = ref.watch(savedLooksProvider).length;

    final tools = [
      (
        title: 'AI Hairstyle Try-On',
        subtitle: 'Preview Short, Long, Layered, Bob, Modern & Classic cuts.',
        icon: Icons.content_cut_rounded,
        gradient: AppColors.primaryGradient,
        route: '/ai-studio/hairstyle',
        image:
            'https://images.unsplash.com/photo-1595476108010-b4d1f102b1b1?auto=format&fit=crop&w=800&q=80',
      ),
      (
        title: 'AI Hair Colour Preview',
        subtitle: 'Explore Black, Brown, Blonde, Burgundy, Ash Grey & Custom shades.',
        icon: Icons.palette_outlined,
        gradient: AppColors.purpleGlowGradient,
        route: '/ai-studio/hair-color',
        image:
            'https://images.unsplash.com/photo-1605497788044-5a32c7078486?auto=format&fit=crop&w=800&q=80',
      ),
      (
        title: 'AI Makeup Preview',
        subtitle: 'Try Natural, Party, Bridal & Evening makeup artistry.',
        icon: Icons.face_retouching_natural_rounded,
        gradient: AppColors.accentGradient,
        route: '/ai-studio/makeup',
        image:
            'https://images.unsplash.com/photo-1487412947147-5cebf100ffc2?auto=format&fit=crop&w=800&q=80',
      ),
      (
        title: 'AI Hair Analysis',
        subtitle: 'Demo cosmetic hair length, texture, colour & care insights.',
        icon: Icons.biotech_outlined,
        gradient: const LinearGradient(colors: [AppColors.royalBlue, AppColors.cyanAccent]),
        route: '/ai-studio/hair-analysis',
        image:
            'https://images.unsplash.com/photo-1519699047748-de8e457a634e?auto=format&fit=crop&w=800&q=80',
      ),
    ];

    return Scaffold(
      body: DarkLuxuryCanvas(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryPurple.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppColors.primaryPurple.withValues(alpha: 0.4),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.auto_awesome_rounded, size: 14, color: AppColors.cyanAccent),
                        SizedBox(width: 6),
                        Text(
                          'AI BEAUTY STUDIO · DEMO ENGINE',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: AppColors.cyanAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => context.push('/ai-studio/saved-looks'),
                    icon: const Icon(Icons.favorite_outline_rounded,
                        size: 18, color: AppColors.cyanAccent),
                    label: Text(
                      'Saved ($savedCount)',
                      style: const TextStyle(
                          color: AppColors.cyanAccent, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text('Discover Your New Look', style: Theme.of(context).textTheme.displayLarge),
              const SizedBox(height: 6),
              Text(
                'Explore different styles with AI.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 15),
              ),
              const SizedBox(height: 22),

              ...tools.asMap().entries.map((entry) {
                final idx = entry.key;
                final t = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Perspective3DCard(
                    padding: EdgeInsets.zero,
                    borderRadius: 22,
                    onTap: () => context.push(t.route),
                    child: SizedBox(
                      height: 152,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            SalonNetworkImage(url: t.image, fit: BoxFit.cover),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.deepBackground.withValues(alpha: 0.94),
                                    AppColors.secondaryBackground.withValues(alpha: 0.72),
                                    AppColors.primaryPurple.withValues(alpha: 0.25),
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(18),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            gradient: t.gradient,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Icon(t.icon, color: Colors.white, size: 18),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          t.title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineMedium
                                              ?.copyWith(color: Colors.white),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          t.subtitle,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              color: AppColors.textSecondary, fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.arrow_forward_ios_rounded,
                                      color: AppColors.cyanAccent, size: 18),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ).animate(delay: (idx * 70).ms).fadeIn(duration: 380.ms).slideY(begin: 0.06),
                );
              }),

              Perspective3DCard(
                gradient: AppColors.purpleGlowGradient,
                elevatedGlow: true,
                onTap: () => context.push('/assistant'),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.chat_bubble_outline_rounded, color: Colors.white),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ask Beauty Assistant',
                            style: TextStyle(
                                color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                          ),
                          Text(
                            'Get haircut recommendations, real prices & booking help',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Colors.white),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
