import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/luxury_3d_widgets.dart';
import '../../../data/mock_data/salon_mock_data.dart';
import '../../../data/models/salon_models.dart';
import '../../../shared/providers/app_providers.dart';
import '../application/booking_controller.dart';
import 'widgets/ai_verification_step.dart';
import 'widgets/booking_success_view.dart';

final _bookingServicesProvider = FutureProvider<List<SalonService>>(
  (ref) => ref.watch(serviceRepositoryProvider).getServices(),
);

final _bookingBeauticiansProvider = FutureProvider<List<BeauticianProfile>>(
  (ref) => ref.watch(beauticianRepositoryProvider).getBeauticians(),
);

class BookingFlowScreen extends ConsumerStatefulWidget {
  final String? initialServiceId;
  final String? initialBeauticianId;

  const BookingFlowScreen({
    super.key,
    this.initialServiceId,
    this.initialBeauticianId,
  });

  @override
  ConsumerState<BookingFlowScreen> createState() => _BookingFlowScreenState();
}

class _BookingFlowScreenState extends ConsumerState<BookingFlowScreen> {
  final _notesCtrl = TextEditingController();
  String? _lastPrefillKey;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final key = '${widget.initialServiceId}-${widget.initialBeauticianId}';
    if ((widget.initialServiceId != null || widget.initialBeauticianId != null) &&
        key != _lastPrefillKey) {
      _lastPrefillKey = key;
      Future.microtask(
        () => ref.read(bookingControllerProvider.notifier).prefill(
              serviceId: widget.initialServiceId,
              beauticianId: widget.initialBeauticianId,
            ),
      );
    }
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  static const _stepHeaders = [
    'Step 1 · Select Service',
    'Step 2 · Choose Beautician',
    'Step 3 · Select Date',
    'Step 4–5 · Choose Time Slot',
    'Step 6 · Upload Your Photo',
    'Step 7 · AI Verification',
    'Step 8–9 · Review & Confirm',
    'Step 10 · Booking Confirmed',
  ];

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(bookingControllerProvider);
    final ctrl = ref.read(bookingControllerProvider.notifier);

    if (draft.stepIndex == 7 && draft.confirmedBooking != null) {
      return BookingSuccessView(
        booking: draft.confirmedBooking!,
        onBookAnother: () => ctrl.reset(),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(_stepHeaders[draft.stepIndex]),
        leading: draft.stepIndex > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => ctrl.goToStep(draft.stepIndex - 1),
              )
            : null,
        actions: [
          if (draft.stepIndex > 0)
            TextButton(
              onPressed: ctrl.reset,
              child: const Text('Reset', style: TextStyle(color: AppColors.cyanAccent)),
            ),
        ],
      ),
      body: DarkLuxuryCanvas(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
                child: Column(
                  children: [
                    Row(
                      children: List.generate(7, (i) {
                        final done = i <= draft.stepIndex;
                        return Expanded(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            height: 5,
                            margin: const EdgeInsets.symmetric(horizontal: 2.5),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(99),
                              gradient: done ? AppColors.primaryGradient : null,
                              color: done ? null : AppColors.border,
                            ),
                          ),
                        );
                      }),
                    ),
                    if (draft.error != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          draft.error!,
                          style: const TextStyle(color: AppColors.error, fontSize: 13),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  child: KeyedSubtree(
                    key: ValueKey('booking-step-${draft.stepIndex}'),
                    child: _buildStep(context, draft, ctrl),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(BuildContext context, BookingDraftState draft, BookingController ctrl) {
    final fmt = NumberFormat('#,##0');

    switch (draft.stepIndex) {
      case 0:
        final services = ref.watch(_bookingServicesProvider).valueOrNull ?? [];
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 120),
          itemCount: services.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final s = services[i];
            final active = draft.service?.id == s.id;
            return Perspective3DCard(
              border: active ? Border.all(color: AppColors.primaryPurple, width: 1.8) : null,
              padding: const EdgeInsets.all(12),
              onTap: () => ctrl.selectService(s),
              child: Row(
                children: [
                  SalonNetworkImage(
                    url: s.imageUrl,
                    width: 68,
                    height: 68,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.category.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.cyanAccent,
                          ),
                        ),
                        Text(s.name, style: Theme.of(context).textTheme.titleMedium),
                        Text(
                          'Rs. ${fmt.format(s.price)} · ${s.durationMinutes} min',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.cyanAccent),
                ],
              ),
            );
          },
        );

      case 1:
        final all = ref.watch(_bookingBeauticiansProvider).valueOrNull ?? [];
        final eligible = draft.service == null
            ? all
            : all.where((b) => draft.service!.beauticianIds.contains(b.id)).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 120),
          children: [
            Perspective3DCard(
              gradient: AppColors.primaryGradient,
              elevatedGlow: true,
              onTap: () => ctrl.selectBeautician(null, any: true),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    child: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Any Available Beautician',
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                        Text(
                          'Earliest open slot across our eligible specialists',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Colors.white),
                ],
              ),
            ),
            const SizedBox(height: 14),
            ...eligible.map(
              (b) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Perspective3DCard(
                  border: draft.beautician?.id == b.id
                      ? Border.all(color: AppColors.primaryPurple, width: 1.8)
                      : null,
                  onTap: () => ctrl.selectBeautician(b),
                  child: Row(
                    children: [
                      ClipOval(
                        child: SalonNetworkImage(url: b.photoUrl, width: 58, height: 58),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(b.name, style: Theme.of(context).textTheme.titleMedium),
                            Text(b.specialization, style: Theme.of(context).textTheme.bodyMedium),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.star_rounded, size: 15, color: AppColors.warning),
                                Text(' ${b.rating} · ${b.experienceYears} yrs',
                                    style: const TextStyle(fontSize: 12)),
                              ],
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
          ],
        );

      case 2:
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 120),
          children: [
            GlassPanel(
              padding: const EdgeInsets.all(10),
              child: TableCalendar(
                firstDay: DateTime.now(),
                lastDay: DateTime.now().add(const Duration(days: 45)),
                focusedDay: draft.selectedDate,
                selectedDayPredicate: (d) => isSameDay(d, draft.selectedDate),
                onDaySelected: (selected, _) => ctrl.loadSlotsForDate(selected),
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                ),
                calendarStyle: CalendarStyle(
                  selectedDecoration: const BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: AppColors.primaryPurple.withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle: const TextStyle(
                    color: AppColors.cyanAccent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Perspective3DCard(
              enableTilt: false,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(Icons.schedule_rounded, color: AppColors.cyanAccent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Selected: ${DateFormat('EEEE, dd MMM yyyy').format(draft.selectedDate)} · Duration ${draft.service?.durationMinutes ?? 45} min',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            LuxuryGoldButton(
              label: 'View Available Time Slots',
              icon: Icons.access_time_rounded,
              onPressed: () => ctrl.goToStep(3),
            ),
          ],
        );

      case 3:
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 120),
          children: [
            Text(
              'Available Times · ${DateFormat('EEE, dd MMM').format(draft.selectedDate)}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Service duration: ${draft.service?.durationMinutes ?? 45} minutes. Reserved & lunch-break slots are disabled automatically.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            if (draft.loadingSlots)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(color: AppColors.primaryPurple),
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 2.25,
                ),
                itemCount: draft.slots.length,
                itemBuilder: (_, i) {
                  final slot = draft.slots[i];
                  final selected = draft.selectedSlot?.startMinutes == slot.startMinutes;
                  return GestureDetector(
                    onTap: slot.isAvailable ? () => ctrl.selectSlot(slot) : null,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: selected ? AppColors.primaryGradient : null,
                        color: !slot.isAvailable
                            ? AppColors.secondaryBackground.withValues(alpha: 0.6)
                            : (selected ? null : AppColors.elevatedSurface.withValues(alpha: 0.7)),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? Colors.white.withValues(alpha: 0.25)
                              : (slot.isAvailable ? AppColors.border : Colors.transparent),
                        ),
                        boxShadow: selected ? AppColors.primaryGlowShadow : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            slot.time,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              decoration: slot.isAvailable ? null : TextDecoration.lineThrough,
                              color: selected
                                  ? Colors.white
                                  : (slot.isAvailable ? null : AppColors.textMuted),
                            ),
                          ),
                          if (!slot.isAvailable && slot.reason != null)
                            Text(
                              slot.reason!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 9, color: AppColors.textMuted),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: 24),
            LuxuryGoldButton(
              label: 'Continue to Photo Upload',
              icon: Icons.camera_alt_outlined,
              onPressed: draft.selectedSlot == null ? null : () => ctrl.goToStep(4),
            ),
          ],
        );

      case 4:
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 120),
          children: [
            GlassPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.verified_user_outlined, color: AppColors.cyanAccent),
                      SizedBox(width: 8),
                      Text('Customer Photo Verification',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Please upload a clear portrait photo before booking. This demo uses deterministic local verification scenarios ready for future backend Vision AI.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (draft.hasPhoto) ...[
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: draft.localImagePath != null
                        ? Image.file(
                            File(draft.localImagePath!),
                            height: 250,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          )
                        : SalonNetworkImage(
                            url: SalonMockData.defaultCustomer.avatarUrl,
                            height: 250,
                            width: double.infinity,
                          ),
                  ),
                  Positioned(
                    right: 12,
                    top: 12,
                    child: CircleAvatar(
                      backgroundColor: AppColors.deepBackground.withValues(alpha: 0.78),
                      child: IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.white),
                        onPressed: ctrl.removePhoto,
                      ),
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 300.ms),
              const SizedBox(height: 14),
            ],
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final x = await ImagePicker()
                          .pickImage(source: ImageSource.camera, imageQuality: 88);
                      if (x != null) ctrl.setLocalPhoto(x.path);
                    },
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Camera'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final x = await ImagePicker()
                          .pickImage(source: ImageSource.gallery, imageQuality: 88);
                      if (x != null) ctrl.setLocalPhoto(x.path);
                    },
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Gallery'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: ctrl.selectDemoPortrait,
              icon: const Icon(Icons.face_retouching_natural_rounded),
              label: const Text('Use Demo Portrait Photo'),
            ),
            const SizedBox(height: 18),
            Perspective3DCard(
              enableTilt: false,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'MOCK AI VERIFICATION SCENARIO (DETERMINISTIC DEMO)',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                      color: AppColors.cyanAccent,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Approved'),
                        selected: draft.demoScenario == AiVerificationDemoScenario.autoApproved,
                        onSelected: (_) =>
                            ctrl.setDemoScenario(AiVerificationDemoScenario.autoApproved),
                      ),
                      ChoiceChip(
                        label: const Text('Review Required'),
                        selected:
                            draft.demoScenario == AiVerificationDemoScenario.simulateReviewRequired,
                        onSelected: (_) =>
                            ctrl.setDemoScenario(AiVerificationDemoScenario.simulateReviewRequired),
                      ),
                      ChoiceChip(
                        label: const Text('Rejected'),
                        selected: draft.demoScenario == AiVerificationDemoScenario.simulateRejected,
                        onSelected: (_) =>
                            ctrl.setDemoScenario(AiVerificationDemoScenario.simulateRejected),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            LuxuryGoldButton(
              label: 'Verify Image with AI',
              icon: Icons.auto_awesome_rounded,
              onPressed: draft.hasPhoto ? ctrl.runAiVerification : null,
            ),
          ],
        );

      case 5:
        return AiVerificationStepView(
          draft: draft,
          onUploadAnother: () => ctrl.goToStep(4),
          onContinue: () => ctrl.goToStep(6),
        );

      case 6:
      default:
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 120),
          children: [
            GlassPanel(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Appointment Summary', style: Theme.of(context).textTheme.headlineMedium),
                  const Divider(height: 24),
                  _row('Service', draft.service?.name ?? '-'),
                  _row(
                    'Beautician',
                    draft.anyAvailable
                        ? 'Any Available Beautician'
                        : (draft.beautician?.name ?? '-'),
                  ),
                  _row('Date', DateFormat('EEE, dd MMM yyyy').format(draft.selectedDate)),
                  _row(
                      'Time', '${draft.selectedSlot?.time} (${draft.service?.durationMinutes} min)'),
                  _row(
                    'Photo Verification',
                    draft.verificationResult?.headline ?? 'APPROVED',
                  ),
                  const Divider(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Price', style: TextStyle(fontWeight: FontWeight.w700)),
                      Text(
                        'Rs. ${fmt.format(draft.service?.price ?? 0)}',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(color: AppColors.cyanAccent),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Perspective3DCard(
              enableTilt: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Payment Option', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  ...[
                    'Pay at Salon (Cash)',
                    'Card / Online Payment (Demo)',
                    'Loyalty Points + Cash',
                  ].map(
                    (method) => RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppColors.primaryPurple,
                      value: method,
                      groupValue: draft.paymentMethod,
                      title: Text(method, style: const TextStyle(fontSize: 14)),
                      onChanged: (v) => ctrl.setPaymentMethod(v!),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _notesCtrl,
              maxLines: 2,
              onChanged: ctrl.setNotes,
              decoration: const InputDecoration(
                labelText: 'Stylist Notes (optional)',
                prefixIcon: Icon(Icons.edit_note_rounded),
              ),
            ),
            const SizedBox(height: 22),
            LuxuryGoldButton(
              label: 'Confirm Booking',
              icon: Icons.check_circle_outline_rounded,
              loading: draft.isSubmitting,
              onPressed: ctrl.confirmBooking,
            ),
          ],
        );
    }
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
