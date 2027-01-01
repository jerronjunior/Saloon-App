import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/luxury_3d_widgets.dart';
import '../../../data/models/salon_models.dart';
import '../../../shared/providers/app_providers.dart';

class AppointmentDetailsScreen extends ConsumerWidget {
  final String appointmentId;
  const AppointmentDetailsScreen({super.key, required this.appointmentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(appointmentsProvider).valueOrNull ?? [];
    final appt = list.where((a) => a.id == appointmentId).firstOrNull;
    final fmt = NumberFormat('#,##0');

    if (appt == null) {
      return const Scaffold(
        body: DarkLuxuryCanvas(
          child: EmptyStateView(
            icon: Icons.event_busy_outlined,
            title: 'Appointment not found',
            subtitle: 'Return to My Appointments to view your bookings.',
          ),
        ),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: Text(appt.bookingCode)),
      body: DarkLuxuryCanvas(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            children: [
              Perspective3DCard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SalonNetworkImage(
                      url: appt.serviceImageUrl,
                      height: 175,
                      width: double.infinity,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              StatusBadge.forStatus(appt.status.name),
                              const Spacer(),
                              Text(appt.bookingCode,
                                  style: const TextStyle(
                                      color: AppColors.cyanAccent, fontWeight: FontWeight.w700)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(appt.serviceName, style: Theme.of(context).textTheme.headlineLarge),
                          const SizedBox(height: 14),
                          _row('Date', DateFormat('EEEE, dd MMM yyyy').format(appt.date)),
                          _row('Time', '${appt.timeLabel} (${appt.durationMinutes} min)'),
                          _row('Stylist', appt.beauticianName),
                          _row('AI Verification', appt.verificationStatus.name.toUpperCase()),
                          if (appt.notes.isNotEmpty) _row('Notes', appt.notes),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GlassPanel(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Payment Details', style: Theme.of(context).textTheme.headlineMedium),
                    const Divider(height: 22),
                    _row('Method', appt.paymentMethod),
                    _row('Payment Status', appt.paymentStatus),
                    _row('Total Payable', 'Rs. ${fmt.format(appt.price)}'),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              if (appt.status == AppointmentStatus.upcoming) ...[
                LuxuryGoldButton(
                  label: 'Reschedule Appointment',
                  icon: Icons.event_repeat_rounded,
                  onPressed: () => _openRescheduleSheet(context, ref, appt),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: BorderSide(color: AppColors.error.withValues(alpha: 0.65)),
                  ),
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Cancel Appointment?'),
                        content: Text(
                          'Are you sure you want to cancel ${appt.serviceName} (${appt.bookingCode})?',
                        ),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Keep')),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Confirm Cancel'),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) {
                      await ref.read(appointmentsProvider.notifier).cancel(appt.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Appointment cancelled.')),
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Cancel Appointment'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openRescheduleSheet(
    BuildContext context,
    WidgetRef ref,
    AppointmentRecord appt,
  ) async {
    DateTime pickedDate = appt.date.add(const Duration(days: 1));
    List<TimeSlotItem> slots = await ref.read(appointmentRepositoryProvider).getAvailableSlots(
          beauticianId: appt.beauticianId,
          date: pickedDate,
          durationMinutes: appt.durationMinutes,
          excludeAppointmentId: appt.id,
        );
    TimeSlotItem? chosen;

    if (!context.mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Reschedule Appointment', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: pickedDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 45)),
                  );
                  if (d != null) {
                    pickedDate = d;
                    chosen = null;
                    slots = await ref.read(appointmentRepositoryProvider).getAvailableSlots(
                          beauticianId: appt.beauticianId,
                          date: pickedDate,
                          durationMinutes: appt.durationMinutes,
                          excludeAppointmentId: appt.id,
                        );
                    setLocal(() {});
                  }
                },
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text('Date: ${DateFormat('EEE, dd MMM yyyy').format(pickedDate)}'),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: slots
                    .where((s) => s.isAvailable)
                    .take(10)
                    .map(
                      (s) => ChoiceChip(
                        label: Text(s.time),
                        selected: chosen?.startMinutes == s.startMinutes,
                        onSelected: (_) => setLocal(() => chosen = s),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 18),
              LuxuryGoldButton(
                label: 'Confirm New Time',
                onPressed: chosen == null
                    ? null
                    : () async {
                        await ref
                            .read(appointmentsProvider.notifier)
                            .reschedule(appt.id, pickedDate, chosen!);
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Appointment rescheduled!')),
                          );
                        }
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: const TextStyle(color: AppColors.textSecondary)),
          Flexible(
            child: Text(v,
                textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
