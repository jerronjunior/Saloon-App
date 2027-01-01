import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/luxury_3d_widgets.dart';
import '../../../data/models/salon_models.dart';
import '../../../shared/providers/app_providers.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  IconData _iconFor(NotificationType type) {
    switch (type) {
      case NotificationType.bookingConfirmed:
        return Icons.check_circle_outline_rounded;
      case NotificationType.bookingReminder:
        return Icons.alarm_rounded;
      case NotificationType.bookingCancelled:
        return Icons.cancel_outlined;
      case NotificationType.appointmentRescheduled:
        return Icons.event_repeat_rounded;
      case NotificationType.promotionalOffer:
        return Icons.local_offer_outlined;
      case NotificationType.loyaltyEarned:
        return Icons.workspace_premium_outlined;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(notificationsProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () => ref.read(notificationsProvider.notifier).markAllRead(),
            child: const Text('Mark All Read', style: TextStyle(color: AppColors.cyanAccent)),
          ),
        ],
      ),
      body: DarkLuxuryCanvas(
        child: SafeArea(
          child: items.isEmpty
              ? const EmptyStateView(
                  icon: Icons.notifications_none_rounded,
                  title: 'All Caught Up',
                  subtitle: 'Booking reminders, offers & loyalty alerts will appear here.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, idx) {
                    final n = items[idx];
                    return Perspective3DCard(
                      enableTilt: false,
                      border: !n.isRead
                          ? Border.all(color: AppColors.primaryPurple.withValues(alpha: 0.55))
                          : null,
                      onTap: () => ref.read(notificationsProvider.notifier).markRead(n.id),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(_iconFor(n.type), color: Colors.white, size: 19),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(n.title,
                                          style: Theme.of(context).textTheme.titleMedium),
                                    ),
                                    if (!n.isRead)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: AppColors.cyanAccent,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(n.body, style: Theme.of(context).textTheme.bodyMedium),
                                const SizedBox(height: 6),
                                Text(
                                  DateFormat('dd MMM · h:mm a').format(n.timestamp),
                                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                ),
                              ],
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
