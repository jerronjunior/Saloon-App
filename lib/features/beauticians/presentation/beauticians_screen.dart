import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/luxury_3d_widgets.dart';
import '../../../data/models/salon_models.dart';
import '../../../shared/providers/app_providers.dart';

final _beauticiansListProvider = FutureProvider<List<BeauticianProfile>>(
  (ref) => ref.watch(beauticianRepositoryProvider).getBeauticians(),
);

class BeauticiansScreen extends ConsumerWidget {
  const BeauticiansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favs = ref.watch(favouritesProvider).beauticianIds;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Our Beauticians')),
      body: DarkLuxuryCanvas(
        child: SafeArea(
          child: ref.watch(_beauticiansListProvider).when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.primaryPurple),
            ),
            error: (e, _) => EmptyStateView(
              icon: Icons.error_outline,
              title: 'Unable to load beauticians',
              subtitle: e.toString(),
            ),
            data: (beauticians) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
                children: [
                  Perspective3DCard(
                    gradient: AppColors.primaryGradient,
                    elevatedGlow: true,
                    onTap: () => context.go('/booking?beauticianId=any'),
                    child: Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Any Available Beautician',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15.5,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Automatically matches the earliest opening among our three specialists.',
                                style: TextStyle(color: Colors.white70, fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: Colors.white),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  ...beauticians.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final b = entry.value;
                    final isFav = favs.contains(b.id);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Perspective3DCard(
                        onTap: () => context.push('/beauticians/${b.id}'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Hero(
                                  tag: 'beautician-hero-${b.id}',
                                  child: SalonNetworkImage(
                                    url: b.photoUrl,
                                    width: 82,
                                    height: 92,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(b.name,
                                                style: Theme.of(context).textTheme.headlineMedium),
                                          ),
                                          GestureDetector(
                                            onTap: () => ref
                                                .read(favouritesProvider.notifier)
                                                .toggleBeautician(b.id),
                                            child: Icon(
                                              isFav
                                                  ? Icons.favorite_rounded
                                                  : Icons.favorite_border_rounded,
                                              color: isFav ? AppColors.error : AppColors.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        b.roleTitle,
                                        style: const TextStyle(
                                          color: AppColors.cyanAccent,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          const Icon(Icons.star_rounded,
                                              size: 16, color: AppColors.warning),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${b.rating} (${b.reviewCount}) · ${b.experienceYears} yrs exp',
                                            style: const TextStyle(
                                                fontSize: 12.5, fontWeight: FontWeight.w600),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      StatusBadge.forStatus(b.availabilityStatus),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: b.tags
                                  .map(
                                    (t) => Container(
                                      padding:
                                          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryPurple.withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(
                                          color: AppColors.primaryPurple.withValues(alpha: 0.3),
                                        ),
                                      ),
                                      child: Text(t,
                                          style: const TextStyle(
                                              fontSize: 11, color: AppColors.textSecondary)),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ).animate(delay: (idx * 80).ms).fadeIn(duration: 380.ms).slideY(begin: 0.06),
                    );
                  }),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
