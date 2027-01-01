import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/luxury_3d_widgets.dart';
import '../../../data/models/salon_models.dart';
import '../../../shared/providers/app_providers.dart';

class ServicesScreen extends ConsumerStatefulWidget {
  const ServicesScreen({super.key});

  @override
  ConsumerState<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends ConsumerState<ServicesScreen> {
  String _category = 'All';
  String _query = '';
  List<SalonService> _services = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final items = await ref
        .read(serviceRepositoryProvider)
        .getServices(category: _category, searchQuery: _query);
    if (mounted) {
      setState(() {
        _services = items;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final favs = ref.watch(favouritesProvider).serviceIds;
    final fmt = NumberFormat('#,##0');

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Salon Services')),
      body: DarkLuxuryCanvas(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search haircuts, balayage, facials, makeup...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                  onChanged: (v) {
                    _query = v;
                    _load();
                  },
                ),
              ),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: kSalonCategories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final cat = kSalonCategories[i];
                    final active = _category == cat;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _category = cat);
                        _load();
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          gradient: active ? AppColors.primaryGradient : null,
                          color: active ? null : AppColors.elevatedSurface.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: active ? Colors.white.withValues(alpha: 0.2) : AppColors.border,
                          ),
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(
                            color: active ? Colors.white : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(color: AppColors.primaryPurple),
                      )
                    : _services.isEmpty
                        ? const EmptyStateView(
                            icon: Icons.spa_outlined,
                            title: 'No matching services',
                            subtitle: 'Try another category or clear your search term.',
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                            itemCount: _services.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 14),
                            itemBuilder: (context, idx) {
                              final s = _services[idx];
                              final isFav = favs.contains(s.id);
                              return Perspective3DCard(
                                padding: EdgeInsets.zero,
                                onTap: () => context.push('/services/${s.id}'),
                                child: Row(
                                  children: [
                                    Hero(
                                      tag: 'service-hero-${s.id}',
                                      child: SalonNetworkImage(
                                        url: s.imageUrl,
                                        width: 118,
                                        height: 126,
                                        borderRadius: const BorderRadius.horizontal(
                                          left: Radius.circular(20),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    s.category.toUpperCase(),
                                                    style: const TextStyle(
                                                      color: AppColors.cyanAccent,
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.w700,
                                                      letterSpacing: 1,
                                                    ),
                                                  ),
                                                ),
                                                GestureDetector(
                                                  onTap: () => ref
                                                      .read(favouritesProvider.notifier)
                                                      .toggleService(s.id),
                                                  child: Icon(
                                                    isFav
                                                        ? Icons.favorite_rounded
                                                        : Icons.favorite_border_rounded,
                                                    size: 19,
                                                    color: isFav
                                                        ? AppColors.error
                                                        : AppColors.textMuted,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              s.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context).textTheme.titleMedium,
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              s.description,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(fontSize: 12),
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                Text(
                                                  'Rs. ${fmt.format(s.price)}',
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.cyanAccent,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  '· ${s.durationMinutes} min',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodyMedium
                                                      ?.copyWith(fontSize: 12),
                                                ),
                                                const Spacer(),
                                                if (s.isFeatured)
                                                  StatusBadge.forStatus('Featured'),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                                  .animate(delay: (idx * 30).ms)
                                  .fadeIn(duration: 300.ms)
                                  .slideY(begin: 0.05);
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
