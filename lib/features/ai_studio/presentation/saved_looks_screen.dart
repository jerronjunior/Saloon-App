import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/luxury_3d_widgets.dart';
import '../../../shared/providers/app_providers.dart';

class SavedLooksScreen extends ConsumerWidget {
  const SavedLooksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final looks = ref.watch(savedLooksProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Saved AI Looks')),
      body: DarkLuxuryCanvas(
        child: SafeArea(
          child: looks.isEmpty
              ? EmptyStateView(
                  icon: Icons.auto_awesome_outlined,
                  title: 'No saved looks yet',
                  subtitle:
                      'Generate hairstyles, hair colours, or makeup looks in AI Studio to save them here.',
                  actionLabel: 'Explore AI Studio',
                  onAction: () => context.go('/ai-studio'),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
                  itemCount: looks.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (context, idx) {
                    final look = looks[idx];
                    return Perspective3DCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BeforeAfterComparisonSlider(
                            height: 220,
                            before: SalonNetworkImage(url: look.beforeImageUrl, fit: BoxFit.cover),
                            after: SalonNetworkImage(url: look.afterImageUrl, fit: BoxFit.cover),
                            afterLabel: look.styleLabel.toUpperCase(),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      look.toolType.toUpperCase(),
                                      style: const TextStyle(
                                        color: AppColors.cyanAccent,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(look.title,
                                        style: Theme.of(context).textTheme.headlineMedium),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () =>
                                    ref.read(savedLooksProvider.notifier).toggleFavourite(look.id),
                                icon: Icon(
                                  look.isFavourite
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  color: look.isFavourite ? AppColors.error : AppColors.textMuted,
                                ),
                              ),
                              IconButton(
                                onPressed: () =>
                                    ref.read(savedLooksProvider.notifier).removeLook(look.id),
                                icon: const Icon(Icons.delete_outline_rounded,
                                    color: AppColors.textMuted),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: LuxuryGoldButton(
                              label: 'Book This Look',
                              icon: Icons.calendar_today_rounded,
                              onPressed: () =>
                                  context.go('/booking?serviceId=${look.suggestedServiceId}'),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
