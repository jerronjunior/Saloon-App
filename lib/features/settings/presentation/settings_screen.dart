import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/api_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/luxury_3d_widgets.dart';
import '../../../shared/providers/app_providers.dart';
import '../../profile/presentation/profile_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final ctrl = ref.read(settingsProvider.notifier);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Settings')),
      body: DarkLuxuryCanvas(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            children: [
              _sectionTitle(context, 'Account'),
              Perspective3DCard(
                enableTilt: false,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person_outline_rounded, color: AppColors.cyanAccent),
                      title: const Text('Edit Profile'),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                      onTap: () => showEditProfileSheet(context, ref),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.lock_outline_rounded, color: AppColors.cyanAccent),
                      title: const Text('Change Password'),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                      onTap: () => _showChangePasswordDialog(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              _sectionTitle(context, 'Appearance & Language'),
              Perspective3DCard(
                enableTilt: false,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Theme', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(value: ThemeMode.dark, label: Text('Dark Luxury')),
                        ButtonSegment(value: ThemeMode.light, label: Text('Indigo Light')),
                        ButtonSegment(value: ThemeMode.system, label: Text('System')),
                      ],
                      selected: {settings.themeMode},
                      onSelectionChanged: (set) => ctrl.setTheme(set.first),
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Language', style: TextStyle(fontWeight: FontWeight.w600)),
                        DropdownButton<String>(
                          value: settings.language,
                          dropdownColor: AppColors.elevatedSurface,
                          underline: const SizedBox.shrink(),
                          items: const ['English', 'සිංහල', 'தமிழ்']
                              .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) ctrl.setLanguage(v);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              _sectionTitle(context, 'Notifications'),
              Perspective3DCard(
                enableTilt: false,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    SwitchListTile(
                      activeColor: AppColors.primaryPurple,
                      title: const Text('Booking Updates'),
                      value: settings.bookingNotifications,
                      onChanged: ctrl.toggleBookingNotif,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      activeColor: AppColors.primaryPurple,
                      title: const Text('Appointment Reminders'),
                      value: settings.reminderNotifications,
                      onChanged: ctrl.toggleReminderNotif,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      activeColor: AppColors.primaryPurple,
                      title: const Text('Promotional Offers'),
                      value: settings.promoNotifications,
                      onChanged: ctrl.togglePromoNotif,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              _sectionTitle(context, 'Legal & Salon'),
              Perspective3DCard(
                enableTilt: false,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined, color: AppColors.cyanAccent),
                      title: const Text('Privacy Policy'),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                      onTap: () => _showInfo(
                        context,
                        'Privacy Policy',
                        'Customer photos uploaded for verification or AI previews are private and never published. When connected to our backend, photos follow strict access controls and retention deletion.',
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.description_outlined, color: AppColors.cyanAccent),
                      title: const Text('Terms & Conditions'),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                      onTap: () => _showInfo(
                        context,
                        'Terms & Conditions',
                        'Appointments may be rescheduled or cancelled up to 4 hours prior to the reserved time. Prices are displayed in Sri Lankan Rupees (LKR).',
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.storefront_outlined, color: AppColors.cyanAccent),
                      title: const Text('About the Salon'),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                      onTap: () => _showInfo(
                        context,
                        ApiConfig.salonName,
                        '${ApiConfig.salonTagline}\n\n${ApiConfig.salonAddress}\n${ApiConfig.salonHours}\nThree dedicated master beauticians crafting bespoke salon rituals.',
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.help_outline_rounded, color: AppColors.cyanAccent),
                      title: const Text('Help & Support'),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                      onTap: () => _showInfo(
                        context,
                        'Help & Support',
                        'Call ${ApiConfig.salonPhone} or email ${ApiConfig.salonEmail} for concierge assistance.',
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.logout_rounded, color: AppColors.error),
                      title: const Text('Logout',
                          style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600)),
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

  Widget _sectionTitle(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: AppColors.cyanAccent, letterSpacing: 1.5),
      ),
    );
  }

  void _showInfo(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Current Password'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: newCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'New Password'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Password updated (local demo).')),
              );
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }
}
