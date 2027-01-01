import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/salon_models.dart';
import '../../../shared/providers/app_providers.dart';

class BookingDraftState {
  final int stepIndex; // 0..7 visual stages mapping cleanly to Steps 1..10
  final SalonService? service;
  final BeauticianProfile? beautician; // null when anyAvailable == true
  final bool anyAvailable;
  final DateTime selectedDate;
  final List<TimeSlotItem> slots;
  final bool loadingSlots;
  final TimeSlotItem? selectedSlot;
  final String? localImagePath;
  final bool useDemoPortrait;
  final AiVerificationDemoScenario demoScenario;
  final bool isVerifying;
  final AiVerificationResult? verificationResult;
  final String paymentMethod;
  final String notes;
  final bool isSubmitting;
  final AppointmentRecord? confirmedBooking;
  final String? error;

  BookingDraftState({
    this.stepIndex = 0,
    this.service,
    this.beautician,
    this.anyAvailable = false,
    DateTime? selectedDate,
    this.slots = const [],
    this.loadingSlots = false,
    this.selectedSlot,
    this.localImagePath,
    this.useDemoPortrait = false,
    this.demoScenario = AiVerificationDemoScenario.autoApproved,
    this.isVerifying = false,
    this.verificationResult,
    this.paymentMethod = 'Pay at Salon (Cash)',
    this.notes = '',
    this.isSubmitting = false,
    this.confirmedBooking,
    this.error,
  }) : selectedDate = selectedDate ?? DateTime.now().add(const Duration(days: 1));

  bool get hasPhoto => (localImagePath != null && localImagePath!.isNotEmpty) || useDemoPortrait;

  BookingDraftState copyWith({
    int? stepIndex,
    SalonService? service,
    BeauticianProfile? beautician,
    bool clearBeautician = false,
    bool? anyAvailable,
    DateTime? selectedDate,
    List<TimeSlotItem>? slots,
    bool? loadingSlots,
    TimeSlotItem? selectedSlot,
    bool clearSlot = false,
    String? localImagePath,
    bool clearPhoto = false,
    bool? useDemoPortrait,
    AiVerificationDemoScenario? demoScenario,
    bool? isVerifying,
    AiVerificationResult? verificationResult,
    bool clearVerification = false,
    String? paymentMethod,
    String? notes,
    bool? isSubmitting,
    AppointmentRecord? confirmedBooking,
    String? error,
    bool clearError = false,
  }) {
    return BookingDraftState(
      stepIndex: stepIndex ?? this.stepIndex,
      service: service ?? this.service,
      beautician: clearBeautician ? null : (beautician ?? this.beautician),
      anyAvailable: anyAvailable ?? this.anyAvailable,
      selectedDate: selectedDate ?? this.selectedDate,
      slots: slots ?? this.slots,
      loadingSlots: loadingSlots ?? this.loadingSlots,
      selectedSlot: clearSlot ? null : (selectedSlot ?? this.selectedSlot),
      localImagePath: clearPhoto ? null : (localImagePath ?? this.localImagePath),
      useDemoPortrait: clearPhoto ? false : (useDemoPortrait ?? this.useDemoPortrait),
      demoScenario: demoScenario ?? this.demoScenario,
      isVerifying: isVerifying ?? this.isVerifying,
      verificationResult:
          clearVerification ? null : (verificationResult ?? this.verificationResult),
      paymentMethod: paymentMethod ?? this.paymentMethod,
      notes: notes ?? this.notes,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      confirmedBooking: confirmedBooking ?? this.confirmedBooking,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class BookingController extends StateNotifier<BookingDraftState> {
  final Ref _ref;
  BookingController(this._ref) : super(BookingDraftState());

  Future<void> prefill({String? serviceId, String? beauticianId}) async {
    SalonService? svc;
    BeauticianProfile? b;
    bool any = false;

    if (serviceId != null && serviceId.isNotEmpty) {
      svc = await _ref.read(serviceRepositoryProvider).getServiceById(serviceId);
    }
    if (beauticianId == 'any') {
      any = true;
    } else if (beauticianId != null && beauticianId.isNotEmpty) {
      b = await _ref.read(beauticianRepositoryProvider).getBeauticianById(beauticianId);
    }

    int startStep = 0;
    if (svc != null && (b != null || any)) {
      startStep = 2;
    } else if (svc != null) {
      startStep = 1;
    }

    state = BookingDraftState(
      stepIndex: startStep,
      service: svc,
      beautician: b,
      anyAvailable: any,
    );
    if (startStep == 2) {
      await loadSlotsForDate(state.selectedDate);
    }
  }

  void reset() {
    state = BookingDraftState();
  }

  void goToStep(int step) => state = state.copyWith(stepIndex: step, clearError: true);

  void selectService(SalonService service) {
    state = state.copyWith(
      service: service,
      stepIndex: 1,
      clearSlot: true,
      clearError: true,
    );
  }

  Future<void> selectBeautician(BeauticianProfile? beautician, {bool any = false}) async {
    state = state.copyWith(
      beautician: beautician,
      clearBeautician: any,
      anyAvailable: any,
      stepIndex: 2,
      clearSlot: true,
      clearError: true,
    );
    await loadSlotsForDate(state.selectedDate);
  }

  Future<void> loadSlotsForDate(DateTime date) async {
    state = state.copyWith(
      selectedDate: date,
      loadingSlots: true,
      clearSlot: true,
      clearError: true,
    );
    final slots = await _ref.read(appointmentRepositoryProvider).getAvailableSlots(
          beauticianId: state.anyAvailable ? 'any' : (state.beautician?.id ?? 'any'),
          date: date,
          durationMinutes: state.service?.durationMinutes ?? 45,
        );
    state = state.copyWith(slots: slots, loadingSlots: false);
  }

  void selectSlot(TimeSlotItem slot) {
    if (!slot.isAvailable) return;
    state = state.copyWith(selectedSlot: slot, clearError: true);
  }

  void setLocalPhoto(String path) {
    state = state.copyWith(
      localImagePath: path,
      useDemoPortrait: false,
      clearVerification: true,
      clearError: true,
    );
  }

  void selectDemoPortrait() {
    state = state.copyWith(
      localImagePath: null,
      useDemoPortrait: true,
      clearVerification: true,
      clearError: true,
    );
  }

  void removePhoto() {
    state = state.copyWith(clearPhoto: true, clearVerification: true);
  }

  void setDemoScenario(AiVerificationDemoScenario scenario) {
    state = state.copyWith(demoScenario: scenario, clearVerification: true);
  }

  Future<void> runAiVerification() async {
    state = state.copyWith(
      stepIndex: 5,
      isVerifying: true,
      clearVerification: true,
      clearError: true,
    );
    final res = await _ref.read(aiRepositoryProvider).verifyBookingImage(
          imagePath: state.localImagePath ?? 'demo_portrait.jpg',
          demoScenario: state.demoScenario,
        );
    state = state.copyWith(isVerifying: false, verificationResult: res);
  }

  void setPaymentMethod(String method) => state = state.copyWith(paymentMethod: method);
  void setNotes(String notes) => state = state.copyWith(notes: notes);

  Future<void> confirmBooking() async {
    if (state.service == null || state.selectedSlot == null) return;
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final created = await _ref.read(appointmentsProvider.notifier).book(
            service: state.service!,
            beautician: state.anyAvailable ? null : state.beautician,
            date: state.selectedDate,
            slot: state.selectedSlot!,
            paymentMethod: state.paymentMethod,
            localImagePath: state.localImagePath,
            verificationStatus:
                state.verificationResult?.status ?? AiVerificationStatus.approved,
            notes: state.notes,
          );
      _ref.read(notificationsProvider.notifier).addLocalNotification(
            SalonNotification(
              id: 'not-${DateTime.now().millisecondsSinceEpoch}',
              title: 'Booking Confirmed · ${created.bookingCode}',
              body:
                  '${created.serviceName} with ${created.beauticianName} at ${created.timeLabel}.',
              type: NotificationType.bookingConfirmed,
              timestamp: DateTime.now(),
            ),
          );
      state = state.copyWith(
        isSubmitting: false,
        confirmedBooking: created,
        stepIndex: 7,
      );
    } catch (e) {
      state = state.copyWith(isSubmitting: false, error: e.toString());
    }
  }
}

final bookingControllerProvider =
    StateNotifierProvider<BookingController, BookingDraftState>(
  (ref) => BookingController(ref),
);
