import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/api_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/luxury_3d_widgets.dart';
import '../../../shared/providers/app_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final points = ref.watch(loyaltyProvider).points;
    final unread = ref.watch(notificationsProvider).where((n) => !n.isRead).length;
    final savedCount = ref.watch(savedLooksProvider).length;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: DarkLuxuryCanvas(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
            children: [
              // Profile Glass Card
              GlassPanel(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2.5),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.accentGradient,
                      ),
                      child: ClipOval(
                        child: SalonNetworkImage(url: user.avatarUrl, width: 68, height: 68),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.fullName, style: Theme.of(context).textTheme.headlineMedium),
                          Text(user.email, style: Theme.of(context).textTheme.bodyMedium),
                          Text(user.phone, style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Edit Profile',
                      onPressed: () => showEditProfileSheet(context, ref),
                      icon: const Icon(Icons.edit_outlined, color: AppColors.cyanAccent),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Loyalty Highlight Gradient Card
              Perspective3DCard(
                gradient: AppColors.primaryGradient,
                elevatedGlow: true,
                onTap: () => context.push('/loyalty'),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.workspace_premium_rounded, color: Colors.white),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.membershipTier,
                            style: const TextStyle(
                              color: AppColors.cyanAccent,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '$points Loyalty Points',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Colors.white),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              Perspective3DCard(
                enableTilt: false,
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    _tile(
                      icon: Icons.calendar_month_outlined,
                      title: 'My Appointments',
                      subtitle: 'Upcoming, completed & cancelled',
                      onTap: () => context.push('/appointments'),
                    ),
                    const Divider(height: 1),
                    _tile(
                      icon: Icons.favorite_outline_rounded,
                      title: 'Favourite Beauticians & Services',
                      subtitle: 'Your curated salon picks',
                      onTap: () => context.push('/favourites'),
                    ),
                    const Divider(height: 1),
                    _tile(
                      icon: Icons.auto_awesome_outlined,
                      title: 'Saved AI Looks',
                      subtitle: '$savedCount saved previews',
                      onTap: () => context.push('/ai-studio/saved-looks'),
                    ),
                    const Divider(height: 1),
                    _tile(
                      icon: Icons.collections_outlined,
                      title: 'Gallery & Inspiration',
                      subtitle: 'Explore transformations & bridal looks',
                      onTap: () => context.push('/gallery'),
                    ),
                    const Divider(height: 1),
                    _tile(
                      icon: Icons.receipt_long_outlined,
                      title: 'Payment History',
                      subtitle: 'Invoices & booking receipts',
                      onTap: () => _showPaymentHistory(context, ref),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Perspective3DCard(
                enableTilt: false,
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    _tile(
                      icon: Icons.notifications_none_rounded,
                      title: 'Notifications',
                      subtitle: unread > 0 ? '$unread unread alerts' : 'All caught up',
                      onTap: () => context.push('/notifications'),
                    ),
                    const Divider(height: 1),
                    _tile(
                      icon: Icons.settings_outlined,
                      title: 'Settings',
                      subtitle: 'Theme, language, password & policies',
                      onTap: () => context.push('/settings'),
                    ),
                    const Divider(height: 1),
                    _tile(
                      icon: Icons.help_outline_rounded,
                      title: 'Help & Support',
                      subtitle: ApiConfig.salonPhone,
                      onTap: () => _showHelpDialog(context),
                    ),
                    const Divider(height: 1),
                    _tile(
                      icon: Icons.logout_rounded,
                      title: 'Logout',
                      color: AppColors.error,
                      onTap: () async {
                        await ref.read(authProvider.notifier).logout();
                        if (context.mounted) context.go('/login');
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required String title,
    String? subtitle,
    Color? color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppColors.cyanAccent),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: color)),
      subtitle: subtitle != null ? Text(subtitle, style: const TextStyle(fontSize: 12)) : null,
      trailing: const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textMuted),
      onTap: onTap,
    );
  }

  void _showPaymentHistory(BuildContext context, WidgetRef ref) {
    final appts = ref.read(appointmentsProvider).valueOrNull ?? [];
    final fmt = NumberFormat('#,##0');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Payment History', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 14),
            ...appts.take(5).map(
                  (a) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(a.serviceName, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${a.bookingCode} · ${a.paymentMethod}'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('Rs. ${fmt.format(a.price)}',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text(a.paymentStatus,
                            style: const TextStyle(fontSize: 11, color: AppColors.cyanAccent)),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Concierge Support'),
        content: const Text(
          'Lumière Atelier\n${ApiConfig.salonAddress}\nPhone: ${ApiConfig.salonPhone}\nEmail: ${ApiConfig.salonEmail}\nHours: ${ApiConfig.salonHours}',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }
}

Future<void> showEditProfileSheet(BuildContext context, WidgetRef ref) async {
  final user = ref.read(authProvider).user;
  final nameCtrl = TextEditingController(text: user.fullName);
  final phoneCtrl = TextEditingController(text: user.phone);
  final emailCtrl = TextEditingController(text: user.email);

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Edit Profile', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name')),
          const SizedBox(height: 12),
          TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
          const SizedBox(height: 12),
          TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone')),
          const SizedBox(height: 18),
          LuxuryGoldButton(
            label: 'Save Changes',
            onPressed: () async {
              await ref.read(authProvider.notifier).updateProfile(
                    user.copyWith(
                      fullName: nameCtrl.text.trim(),
                      email: emailCtrl.text.trim(),
                      phone: phoneCtrl.text.trim(),
                    ),
                  );
              if (ctx.mounted) Navigator.pop(ctx);
            },
          ),
        ],
      ),
    ),
  );
}
