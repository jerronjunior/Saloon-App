import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../core/animations/luxury_animations.dart';
import '../../../core/constants/api_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/luxury_3d_widgets.dart';
import '../../../data/models/salon_models.dart';
import '../../../shared/providers/app_providers.dart';

final _homeCatalogProvider = FutureProvider.autoDispose((ref) async {
  final services = await ref.read(serviceRepositoryProvider).getServices();
  final promos = await ref.read(serviceRepositoryProvider).getPromotions();
  final beauticians = await ref.read(beauticianRepositoryProvider).getBeauticians();
  return (services: services, promos: promos, beauticians: beauticians);
});

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scrollCtrl = ScrollController();
  final _promoCtrl = PageController(viewportFraction: 0.92);
  double _scrollOffset = 0;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(() {
      if (mounted) setState(() => _scrollOffset = _scrollCtrl.offset.clamp(0, 220));
    });
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _promoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final appointments = ref.watch(appointmentsProvider).valueOrNull ?? [];
    final upcoming = appointments.where((a) => a.status == AppointmentStatus.upcoming).toList();
    final unread = ref.watch(notificationsProvider).where((n) => !n.isRead).length;
    final catalogAsync = ref.watch(_homeCatalogProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fmt = NumberFormat('#,##0');

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: AmbientDepthPainter(isDark: isDark)),
          SafeArea(
            bottom: false,
            child: CustomScrollView(
              controller: _scrollCtrl,
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Top Header Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: AppColors.champagneGradient,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: AppColors.goldGlowShadow,
                          ),
                          child: const Icon(Icons.auto_awesome_rounded,
                              color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'WELCOME TO ${ApiConfig.salonName.toUpperCase()}',
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: AppColors.warmBronze,
                                      fontSize: 10,
                                      letterSpacing: 1.5,
                                    ),
                              ),
                              Text(
                                user.fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.headlineMedium,
                              ),
                            ],
                          ),
                        ),
                        // Notifications Icon
                        Stack(
                          children: [
                            IconButton(
                              onPressed: () => context.push('/notifications'),
                              icon: const Icon(Icons.notifications_none_rounded, size: 26),
                            ),
                            if (unread > 0)
                              Positioned(
                                right: 8,
                                top: 8,
                                child: Container(
                                  width: 17,
                                  height: 17,
                                  alignment: Alignment.center,
                                  decoration: const BoxDecoration(
                                    color: AppColors.champagneGold,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '$unread',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 4),
                        // Profile Shortcut
                        GestureDetector(
                          onTap: () => context.go('/profile'),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.champagneGold, width: 1.6),
                            ),
                            child: ClipOval(
                              child: SalonNetworkImage(
                                url: user.avatarUrl,
                                width: 38,
                                height: 38,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 380.ms),
                ),

                // 3D Layered Parallax Hero Card
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Perspective3DCard(
                      padding: EdgeInsets.zero,
                      borderRadius: 28,
                      onTap: () => context.go('/ai-studio'),
                      child: SizedBox(
                        height: 240,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(28),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Transform.translate(
                                offset: Offset(0, _scrollOffset * 0.16),
                                child: const SalonNetworkImage(
                                  url:
                                      'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=1100&q=85',
                                  fit: BoxFit.cover,
                                ),
                              ),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      AppColors.darkCharcoal.withValues(alpha: 0.88),
                                      AppColors.darkCharcoal.withValues(alpha: 0.45),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(22),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    GlassPanel(
                                      padding:
                                          const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      borderRadius: 999,
                                      tint: AppColors.darkCharcoal.withValues(alpha: 0.45),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.auto_awesome_rounded,
                                              size: 13, color: AppColors.luminousGold),
                                          SizedBox(width: 6),
                                          Text(
                                            '3D AI BEAUTY STUDIO',
                                            style: TextStyle(
                                              color: AppColors.luminousGold,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 1.3,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Your Beauty,\nYour Style.',
                                          style: Theme.of(context)
                                              .textTheme
                                              .displayMedium
                                              ?.copyWith(color: AppColors.warmIvory, height: 1.12),
                                        ),
                                        const SizedBox(height: 6),
                                        const Text(
                                          'Discover your next beautiful look.',
                                          style: TextStyle(
                                              color: AppColors.softBeige, fontSize: 13.5),
                                        ),
                                        const SizedBox(height: 14),
                                        LuxuryGoldButton(
                                          label: 'Explore AI Studio',
                                          icon: Icons.auto_awesome_rounded,
                                          onPressed: () => context.go('/ai-studio'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ).animate().fadeIn(duration: 450.ms).slideY(begin: 0.08, end: 0),
                ),

                // 4 Quick Action 3D Cards
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 6),
                    child: GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 2.05,
                      children: [
                        _QuickActionCard(
                          icon: Icons.calendar_month_rounded,
                          title: 'Book Appointment',
                          subtitle: '10-step smart flow',
                          onTap: () => context.go('/booking'),
                        ),
                        _QuickActionCard(
                          icon: Icons.auto_awesome_rounded,
                          title: 'AI Studio',
                          subtitle: 'Try hairstyles & colour',
                          onTap: () => context.go('/ai-studio'),
                        ),
                        _QuickActionCard(
                          icon: Icons.spa_rounded,
                          title: 'Our Services',
                          subtitle: '16 curated rituals',
                          onTap: () => context.go('/services'),
                        ),
                        _QuickActionCard(
                          icon: Icons.groups_rounded,
                          title: 'Our Beauticians',
                          subtitle: '3 master experts',
                          onTap: () => context.push('/beauticians'),
                        ),
                      ],
                    ),
                  ).animate(delay: 120.ms).fadeIn(duration: 420.ms),
                ),

                // Upcoming Appointment Preview
                if (upcoming.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                      child: _UpcomingCard(appointment: upcoming.first),
                    ).animate(delay: 160.ms).fadeIn(duration: 420.ms),
                  ),

                // Catalog Sections (Popular Services, 3 Beauticians, Promotions)
                catalogAsync.when(
                  loading: () => const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator(color: AppColors.champagneGold)),
                    ),
                  ),
                  error: (e, _) => SliverToBoxAdapter(
                    child: EmptyStateView(
                      icon: Icons.error_outline,
                      title: 'Unable to load salon showcase',
                      subtitle: e.toString(),
                    ),
                  ),
                  data: (catalog) {
                    final popular = catalog.services.where((s) => s.isPopular).toList();
                    return SliverList(
                      delegate: SliverChildListDelegate([
                        // Popular Services Carousel
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
                          child: SectionHeading(
                            title: 'Popular Services',
                            subtitle: 'Signature treatments loved by our guests',
                            actionLabel: 'See All',
                            onAction: () => context.go('/services'),
                          ),
                        ),
                        SizedBox(
                          height: 274,
                          child: ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            scrollDirection: Axis.horizontal,
                            itemCount: popular.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 14),
                            itemBuilder: (context, idx) {
                              final s = popular[idx];
                              return SizedBox(
                                width: 222,
                                child: Perspective3DCard(
                                  padding: EdgeInsets.zero,
                                  onTap: () => context.push('/services/${s.id}'),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Hero(
                                        tag: 'service-hero-${s.id}',
                                        child: SalonNetworkImage(
                                          url: s.imageUrl,
                                          height: 132,
                                          width: double.infinity,
                                          borderRadius: const BorderRadius.vertical(
                                            top: Radius.circular(22),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.all(13),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    s.name,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: Theme.of(context).textTheme.titleMedium,
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    'From Rs. ${fmt.format(s.price)} · ${s.durationMinutes} min',
                                                    style: Theme.of(context).textTheme.bodyMedium,
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                children: [
                                                  const Icon(Icons.star_rounded,
                                                      size: 15, color: AppColors.champagneGold),
                                                  const SizedBox(width: 3),
                                                  Text(
                                                    s.rating.toStringAsFixed(1),
                                                    style: const TextStyle(
                                                        fontWeight: FontWeight.w600, fontSize: 12),
                                                  ),
                                                  const Spacer(),
                                                  const Text(
                                                    'View Details →',
                                                    style: TextStyle(
                                                      color: AppColors.warmBronze,
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        // Our Three Beauticians
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
                          child: SectionHeading(
                            title: 'Our Beauticians',
                            subtitle: 'Three dedicated specialists (Demo Profiles)',
                            actionLabel: 'All Experts',
                            onAction: () => context.push('/beauticians'),
                          ),
                        ),
                        SizedBox(
                          height: 242,
                          child: ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            scrollDirection: Axis.horizontal,
                            itemCount: catalog.beauticians.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 14),
                            itemBuilder: (context, idx) {
                              final b = catalog.beauticians[idx];
                              return SizedBox(
                                width: 196,
                                child: Perspective3DCard(
                                  padding: const EdgeInsets.all(14),
                                  onTap: () => context.push('/beauticians/${b.id}'),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        children: [
                                          Hero(
                                            tag: 'beautician-hero-${b.id}',
                                            child: Container(
                                              padding: const EdgeInsets.all(3),
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: AppColors.champagneGold,
                                                  width: 2,
                                                ),
                                              ),
                                              child: ClipOval(
                                                child: SalonNetworkImage(
                                                  url: b.photoUrl,
                                                  width: 68,
                                                  height: 68,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            b.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context).textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            b.specialization,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.center,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(fontSize: 12),
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              const Icon(Icons.star_rounded,
                                                  size: 15, color: AppColors.champagneGold),
                                              const SizedBox(width: 3),
                                              Text(
                                                '${b.rating} · Demo',
                                                style: const TextStyle(
                                                    fontSize: 11.5, fontWeight: FontWeight.w600),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      SizedBox(
                                        width: double.infinity,
                                        child: OutlinedButton(
                                          style: OutlinedButton.styleFrom(
                                            minimumSize: const Size(0, 36),
                                            padding: const EdgeInsets.symmetric(vertical: 6),
                                          ),
                                          onPressed: () =>
                                              context.go('/booking?beauticianId=${b.id}'),
                                          child: const Text('Book', style: TextStyle(fontSize: 12.5)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        // Promotional Banners
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
                          child: SectionHeading(
                            title: 'Atelier Offers',
                            subtitle: 'Seasonal privileges & gallery inspiration',
                            actionLabel: 'Gallery',
                            onAction: () => context.push('/gallery'),
                          ),
                        ),
                        SizedBox(
                          height: 162,
                          child: PageView.builder(
                            controller: _promoCtrl,
                            itemCount: catalog.promos.length,
                            itemBuilder: (context, idx) {
                              final p = catalog.promos[idx];
                              return Padding(
                                padding: const EdgeInsets.only(right: 12),
                                child: Perspective3DCard(
                                  padding: EdgeInsets.zero,
                                  onTap: () => context.push('/services/${p.relatedServiceId}'),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(22),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        SalonNetworkImage(url: p.imageUrl, fit: BoxFit.cover),
                                        DecoratedBox(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                AppColors.darkCharcoal.withValues(alpha: 0.88),
                                                AppColors.darkCharcoal.withValues(alpha: 0.35),
                                              ],
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(18),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(
                                                        horizontal: 10, vertical: 4),
                                                    decoration: BoxDecoration(
                                                      color: AppColors.champagneGold,
                                                      borderRadius: BorderRadius.circular(999),
                                                    ),
                                                    child: Text(
                                                      p.badge,
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 9.5,
                                                        fontWeight: FontWeight.w700,
                                                        letterSpacing: 1,
                                                      ),
                                                    ),
                                                  ),
                                                  const Spacer(),
                                                  Text(
                                                    'CODE: ${p.code}',
                                                    style: const TextStyle(
                                                      color: AppColors.luminousGold,
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    p.title,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .headlineMedium
                                                        ?.copyWith(color: Colors.white),
                                                  ),
                                                  const SizedBox(height: 3),
                                                  Text(
                                                    p.subtitle,
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      color: AppColors.softBeige,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        Center(
                          child: SmoothPageIndicator(
                            controller: _promoCtrl,
                            count: catalog.promos.length,
                            effect: const ExpandingDotsEffect(
                              dotHeight: 6,
                              dotWidth: 6,
                              activeDotColor: AppColors.champagneGold,
                              dotColor: AppColors.hairlineBeige,
                            ),
                          ),
                        ),
                        const SizedBox(height: 120),
                      ]),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Perspective3DCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderRadius: 20,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.champagneGold.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: AppColors.warmBronze, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 13.5),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UpcomingCard extends StatelessWidget {
  final AppointmentRecord appointment;
  const _UpcomingCard({required this.appointment});

  @override
  Widget build(BuildContext context) {
    return Perspective3DCard(
      gradient: AppColors.darkCharcoalGradient,
      onTap: () => context.push('/appointments/${appointment.id}'),
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.champagneGold.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.event_available_rounded, color: AppColors.luminousGold),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'UPCOMING APPOINTMENT',
                  style: TextStyle(
                    color: AppColors.luminousGold,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.3,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  appointment.serviceName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${DateFormat('EEE, dd MMM').format(appointment.date)} · ${appointment.timeLabel} · ${appointment.beauticianName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.softBeige, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusBadge.forStatus('Confirmed'),
        ],
      ),
    );
  }
}
