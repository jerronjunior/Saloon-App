import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/luxury_3d_widgets.dart';
import '../../../data/models/salon_models.dart';
import '../../../shared/providers/app_providers.dart';

class MyAppointmentsScreen extends ConsumerStatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  ConsumerState<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends ConsumerState<MyAppointmentsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final apptsAsync = ref.watch(appointmentsProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('My Appointments'),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: AppColors.primaryPurple,
          labelColor: AppColors.cyanAccent,
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'Completed'),
            Tab(text: 'Cancelled'),
          ],
        ),
      ),
      body: DarkLuxuryCanvas(
        child: SafeArea(
          child: apptsAsync.when(
            loading: () =>
                const Center(child: CircularProgressIndicator(color: AppColors.primaryPurple)),
            error: (e, _) => EmptyStateView(
              icon: Icons.error_outline,
              title: 'Could not load appointments',
              subtitle: e.toString(),
            ),
            data: (list) => TabBarView(
              controller: _tabs,
              children: [
                _buildTab(
                    context,
                    list.where((a) => a.status == AppointmentStatus.upcoming).toList(),
                    'upcoming'),
                _buildTab(
                    context,
                    list.where((a) => a.status == AppointmentStatus.completed).toList(),
                    'completed'),
                _buildTab(
                    context,
                    list.where((a) => a.status == AppointmentStatus.cancelled).toList(),
                    'cancelled'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTab(BuildContext context, List<AppointmentRecord> items, String label) {
    final fmt = NumberFormat('#,##0');
    if (items.isEmpty) {
      return EmptyStateView(
        icon: Icons.calendar_today_outlined,
        title: 'No $label appointments',
        subtitle: 'Reserve your next luxury ritual at Lumière Atelier anytime.',
        actionLabel: label == 'upcoming' ? 'Book Appointment' : null,
        onAction: label == 'upcoming' ? () => context.go('/booking') : null,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, idx) {
        final a = items[idx];
        return Perspective3DCard(
          onTap: () => context.push('/appointments/${a.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    a.bookingCode,
                    style: const TextStyle(
                      color: AppColors.cyanAccent,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  const Spacer(),
                  StatusBadge.forStatus(a.status.name),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  SalonNetworkImage(
                    url: a.serviceImageUrl,
                    width: 62,
                    height: 62,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.serviceName, style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 3),
                        Text(a.beauticianName, style: Theme.of(context).textTheme.bodyMedium),
                        const SizedBox(height: 3),
                        Text(
                          '${DateFormat('EEE, dd MMM yyyy').format(a.date)} · ${a.timeLabel}',
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 22),
              Row(
                children: [
                  Text('Rs. ${fmt.format(a.price)}',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(width: 8),
                  StatusBadge.forStatus(a.paymentStatus),
                  const Spacer(),
                  const Text(
                    'View Details →',
                    style: TextStyle(
                      color: AppColors.cyanAccent,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
