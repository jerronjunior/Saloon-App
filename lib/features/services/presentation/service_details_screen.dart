import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/luxury_3d_widgets.dart';
import '../../../data/models/salon_models.dart';
import '../../../shared/providers/app_providers.dart';

class ServiceDetailsScreen extends ConsumerWidget {
  final String serviceId;
  const ServiceDetailsScreen({super.key, required this.serviceId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favs = ref.watch(favouritesProvider).serviceIds;
    final isFav = favs.contains(serviceId);
    final fmt = NumberFormat('#,##0');

    return FutureBuilder(
      future: Future.wait([
        ref.read(serviceRepositoryProvider).getServiceById(serviceId),
        ref.read(beauticianRepositoryProvider).getBeauticians(),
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
        final service = snap.data![0] as SalonService?;
        if (service == null) {
          return const Scaffold(
            body: DarkLuxuryCanvas(
              child: EmptyStateView(
                icon: Icons.spa_outlined,
                title: 'Service not found',
                subtitle: 'Please return to the services catalog.',
              ),
            ),
          );
        }

        final allBeauticians = snap.data![1] as List<BeauticianProfile>;
        final eligibleBeauticians =
            allBeauticians.where((b) => service.beauticianIds.contains(b.id)).toList();
        final allServices = snap.data![2] as List<SalonService>;
        final related = allServices
            .where((s) => s.id != service.id && s.category == service.category)
            .take(3)
            .toList();

        return Scaffold(
          body: DarkLuxuryCanvas(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 300,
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
                          ref.read(favouritesProvider.notifier).toggleService(service.id),
                    ),
                    const SizedBox(width: 8),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Hero(
                      tag: 'service-hero-${service.id}',
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          SalonNetworkImage(url: service.imageUrl, fit: BoxFit.cover),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  AppColors.deepBackground.withValues(alpha: 0.35),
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
                          StatusBadge(label: service.category, color: AppColors.cyanAccent),
                          const Spacer(),
                          const Icon(Icons.star_rounded, color: AppColors.warning, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            '${service.rating} (${service.reviewCount} reviews)',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(service.name, style: Theme.of(context).textTheme.displayMedium),
                      const SizedBox(height: 14),
                      GlassPanel(
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _metric(context, 'Price', 'Rs. ${fmt.format(service.price)}'),
                            Container(width: 1, height: 32, color: AppColors.border),
                            _metric(context, 'Duration', '${service.durationMinutes} min'),
                            Container(width: 1, height: 32, color: AppColors.border),
                            _metric(context, 'Specialists', '${eligibleBeauticians.length} Experts'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text('About This Ritual', style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 8),
                      Text(service.description, style: Theme.of(context).textTheme.bodyLarge),
                      const SizedBox(height: 24),
                      Text('Available Beauticians',
                          style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 10),
                      ...eligibleBeauticians.map(
                        (b) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Perspective3DCard(
                            onTap: () => context.push('/beauticians/${b.id}'),
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                ClipOval(
                                  child: SalonNetworkImage(url: b.photoUrl, width: 48, height: 48),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(b.name, style: Theme.of(context).textTheme.titleMedium),
                                      Text(
                                        '${b.specialization} · ★ ${b.rating}',
                                        style: Theme.of(context).textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                StatusBadge.forStatus(b.availabilityStatus),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (related.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Text('Related Services', style: Theme.of(context).textTheme.headlineMedium),
                        const SizedBox(height: 10),
                        ...related.map(
                          (r) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Perspective3DCard(
                              onTap: () => context.push('/services/${r.id}'),
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  SalonNetworkImage(
                                    url: r.imageUrl,
                                    width: 56,
                                    height: 56,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(r.name,
                                            style: Theme.of(context).textTheme.titleMedium),
                                        Text(
                                          'Rs. ${fmt.format(r.price)} · ${r.durationMinutes} min',
                                          style: Theme.of(context).textTheme.bodyMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right_rounded,
                                      color: AppColors.cyanAccent),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      FutureBuilder<List<ReviewItem>>(
                        future:
                            ref.read(serviceRepositoryProvider).getReviewsForService(service.name),
                        builder: (context, rSnap) {
                          final reviews = rSnap.data ?? [];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Customer Reviews',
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
                    label: 'Book Now · Rs. ${fmt.format(service.price)}',
                    icon: Icons.calendar_today_rounded,
                    onPressed: () => context.go('/booking?serviceId=${service.id}'),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _metric(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11.5)),
        const SizedBox(height: 3),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.cyanAccent)),
      ],
    );
  }
}
