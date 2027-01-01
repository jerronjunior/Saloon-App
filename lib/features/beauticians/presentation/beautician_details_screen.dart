import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/luxury_3d_widgets.dart';
import '../../../data/models/salon_models.dart';
import '../../../shared/providers/app_providers.dart';

class BeauticianDetailsScreen extends ConsumerWidget {
  final String beauticianId;
  const BeauticianDetailsScreen({super.key, required this.beauticianId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFav = ref.watch(favouritesProvider).beauticianIds.contains(beauticianId);
    final fmt = NumberFormat('#,##0');

    return FutureBuilder(
      future: Future.wait([
        ref.read(beauticianRepositoryProvider).getBeauticianById(beauticianId),
        ref.read(serviceRepositoryProvider).getServices(),
      ]),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Scaffold(
            body: DarkLuxuryCanvas(
              child: Center(child: CircularProgressIndicator(color: AppColors.primaryPurple)),
            ),
          );
        }
        final b = snap.data![0] as BeauticianProfile?;
        if (b == null) {
          return const Scaffold(
            body: DarkLuxuryCanvas(
              child: EmptyStateView(
                icon: Icons.person_off_outlined,
                title: 'Beautician not found',
                subtitle: 'Please select another specialist from our directory.',
              ),
            ),
          );
        }
        final offered = (snap.data![1] as List<SalonService>)
            .where((s) => b.serviceIds.contains(s.id))
            .toList();

        return Scaffold(
          body: DarkLuxuryCanvas(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 310,
                  pinned: true,
                  backgroundColor: AppColors.deepBackground,
                  actions: [
                    IconButton(
                      icon: CircleAvatar(
                        backgroundColor: AppColors.deepBackground.withValues(alpha: 0.72),
                        child: Icon(
                          isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: isFav ? AppColors.error : Colors.white,
                          size: 20,
                        ),
                      ),
                      onPressed: () =>
                          ref.read(favouritesProvider.notifier).toggleBeautician(b.id),
                    ),
                    const SizedBox(width: 8),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Hero(
                      tag: 'beautician-hero-${b.id}',
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          SalonNetworkImage(url: b.photoUrl, fit: BoxFit.cover),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  AppColors.deepBackground.withValues(alpha: 0.3),
                                  Colors.transparent,
                                  AppColors.deepBackground,
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      Row(
                        children: [
                          StatusBadge.forStatus(b.availabilityStatus),
                          const Spacer(),
                          const Icon(Icons.star_rounded, color: AppColors.warning, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            '${b.rating} (${b.reviewCount} reviews)',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(b.name, style: Theme.of(context).textTheme.displayMedium),
                      Text(
                        '${b.roleTitle} · ${b.experienceYears} Years Experience',
                        style: const TextStyle(
                            color: AppColors.cyanAccent, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 14),
                      Perspective3DCard(
                        enableTilt: false,
                        child: Text(b.bio, style: Theme.of(context).textTheme.bodyLarge),
                      ),
                      const SizedBox(height: 22),
                      Text('Working Hours', style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 10),
                      Perspective3DCard(
                        enableTilt: false,
                        child: Column(
                          children: b.workingHours.entries
                              .map(
                                (e) => Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 5),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(e.key,
                                          style: const TextStyle(fontWeight: FontWeight.w600)),
                                      Text(e.value, style: Theme.of(context).textTheme.bodyMedium),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text('Services Offered', style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 10),
                      ...offered.map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Perspective3DCard(
                            padding: const EdgeInsets.all(12),
                            onTap: () =>
                                context.go('/booking?serviceId=${s.id}&beauticianId=${b.id}'),
                            child: Row(
                              children: [
                                SalonNetworkImage(
                                  url: s.imageUrl,
                                  width: 52,
                                  height: 52,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(s.name, style: Theme.of(context).textTheme.titleMedium),
                                      Text(
                                        'Rs. ${fmt.format(s.price)} · ${s.durationMinutes} min',
                                        style: Theme.of(context).textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                const Text('Book →',
                                    style: TextStyle(
                                        color: AppColors.cyanAccent, fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      FutureBuilder<List<ReviewItem>>(
                        future:
                            ref.read(beauticianRepositoryProvider).getReviewsForBeautician(b.name),
                        builder: (context, rSnap) {
                          final reviews = rSnap.data ?? [];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Client Reviews',
                                  style: Theme.of(context).textTheme.headlineMedium),
                              const SizedBox(height: 10),
                              ...reviews.map(
                                (rev) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Perspective3DCard(
                                    enableTilt: false,
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(rev.customerName,
                                                style:
                                                    const TextStyle(fontWeight: FontWeight.w700)),
                                            const Spacer(),
                                            Text('★ ${rev.rating}',
                                                style: const TextStyle(
                                                    color: AppColors.warning,
                                                    fontWeight: FontWeight.w700)),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(rev.comment,
                                            style: Theme.of(context).textTheme.bodyMedium),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ]),
                  ),
                ),
              ],
            ),
          ),
          bottomSheet: Container(
            color: AppColors.secondaryBackground,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: LuxuryGoldButton(
                    label: 'Book Appointment with ${b.name.split(' ').first}',
                    icon: Icons.calendar_month_rounded,
                    onPressed: () => context.go('/booking?beauticianId=${b.id}'),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
