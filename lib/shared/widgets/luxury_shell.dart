import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/luxury_3d_widgets.dart';

class LuxuryMainShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const LuxuryMainShell({super.key, required this.navigationShell});

  static const _items = [
    (icon: Icons.home_outlined, active: Icons.home_rounded, label: 'Home'),
    (icon: Icons.spa_outlined, active: Icons.spa_rounded, label: 'Services'),
    (icon: Icons.calendar_month_outlined, active: Icons.calendar_month_rounded, label: 'Booking'),
    (icon: Icons.auto_awesome_outlined, active: Icons.auto_awesome_rounded, label: 'AI Studio'),
    (icon: Icons.person_outline_rounded, active: Icons.person_rounded, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentIdx = navigationShell.currentIndex;

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          navigationShell,
          // Floating 3D AI Beauty Assistant Orb
          Positioned(
            right: 18,
            bottom: 98,
            child: FloatingAiAssistantButton(
              onTap: () => context.push('/assistant'),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: GlassPanel(
            borderRadius: 28,
            blur: 18,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            tint: isDark
                ? AppColors.noirSurface.withValues(alpha: 0.88)
                : AppColors.pureWhite.withValues(alpha: 0.9),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_items.length, (i) {
                final item = _items[i];
                final selected = i == currentIdx;
                return Expanded(
                  child: Semantics(
                    label: item.label,
                    selected: selected,
                    button: true,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        navigationShell.goBranch(
                          i,
                          initialLocation: i == currentIdx,
                        );
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: selected ? AppColors.champagneGradient : null,
                          boxShadow: selected ? AppColors.goldGlowShadow : null,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedScale(
                              scale: selected ? 1.12 : 1.0,
                              duration: const Duration(milliseconds: 220),
                              child: Icon(
                                selected ? item.active : item.icon,
                                size: 21,
                                color: selected
                                    ? Colors.white
                                    : (isDark ? AppColors.mutedTaupe : AppColors.mutedBrown),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                color: selected
                                    ? Colors.white
                                    : (isDark ? AppColors.mutedTaupe : AppColors.mutedBrown),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
