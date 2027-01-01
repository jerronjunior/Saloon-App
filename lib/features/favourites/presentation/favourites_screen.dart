import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/luxury_3d_widgets.dart';
import '../../../data/mock_data/salon_mock_data.dart';
import '../../../shared/providers/app_providers.dart';

class FavouritesScreen extends ConsumerWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favs = ref.watch(favouritesProvider);
    final favServices =
        SalonMockData.services.where((s) => favs.serviceIds.contains(s.id)).toList();
    final favBeauticians =
        SalonMockData.beauticians.where((b) => favs.beauticianIds.contains(b.id)).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: const Text('My Favourites'),
          bottom: const TabBar(
            indicatorColor: AppColors.primaryPurple,
            labelColor: AppColors.cyanAccent,
            tabs: [
              Tab(text: 'Services'),
              Tab(text: 'Beauticians'),
            ],
          ),
        ),
        body: DarkLuxuryCanvas(
          child: SafeArea(
            child: TabBarView(
              children: [
                favServices.isEmpty
                    ? const EmptyStateView(
                        icon: Icons.favorite_border_rounded,
                        title: 'No favourite services yet',
                        subtitle: 'Tap the heart on any service to save it here.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(20),
                        itemCount: favServices.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) {
                          final s = favServices[i];
                          return Perspective3DCard(
                            onTap: () => context.push('/services/${s.id}'),
                            child: Row(
                              children: [
                                SalonNetworkImage(
                                  url: s.imageUrl,
                                  width: 58,
                                  height: 58,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(s.name, style: Theme.of(context).textTheme.titleMedium),
                                      Text('Rs. ${s.price.toInt()} · ${s.durationMinutes} min',
                                          style: Theme.of(context).textTheme.bodyMedium),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.favorite_rounded, color: AppColors.error),
                                  onPressed: () =>
                                      ref.read(favouritesProvider.notifier).toggleService(s.id),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                favBeauticians.isEmpty
                    ? const EmptyStateView(
                        icon: Icons.favorite_border_rounded,
                        title: 'No favourite beauticians yet',
                        subtitle: 'Save your preferred specialist for one-tap booking.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(20),
                        itemCount: favBeauticians.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) {
                          final b = favBeauticians[i];
                          return Perspective3DCard(
                            onTap: () => context.push('/beauticians/${b.id}'),
                            child: Row(
                              children: [
                                ClipOval(
                                  child: SalonNetworkImage(url: b.photoUrl, width: 56, height: 56),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(b.name, style: Theme.of(context).textTheme.titleMedium),
                                      Text(b.specialization,
                                          style: Theme.of(context).textTheme.bodyMedium),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.favorite_rounded, color: AppColors.error),
                                  onPressed: () =>
                                      ref.read(favouritesProvider.notifier).toggleBeautician(b.id),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
