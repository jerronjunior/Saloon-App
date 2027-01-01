import '../models/salon_models.dart';

/// 1. Authentication Repository Interface (ready for future JWT REST swap).
abstract class AuthenticationRepository {
  Future<CustomerProfile> login({required String email, required String password});
  Future<CustomerProfile> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  });
  Future<String> requestPasswordReset(String email);
  Future<void> resetPassword({required String code, required String newPassword});
  Future<CustomerProfile> updateProfile(CustomerProfile updated);
  Future<void> logout();
}

/// 2. Service Catalog Repository Interface.
abstract class ServiceRepository {
  Future<List<SalonService>> getServices({String? category, String? searchQuery});
  Future<SalonService?> getServiceById(String id);
  Future<List<PromotionBanner>> getPromotions();
  Future<List<ReviewItem>> getReviewsForService(String serviceName);
}

/// 3. Beautician Repository Interface.
abstract class BeauticianRepository {
  Future<List<BeauticianProfile>> getBeauticians();
  Future<BeauticianProfile?> getBeauticianById(String id);
  Future<List<ReviewItem>> getReviewsForBeautician(String beauticianName);
}

/// 4. Appointment & Slot Availability Repository Interface.
abstract class AppointmentRepository {
  Future<List<AppointmentRecord>> getAppointments();
  Future<List<TimeSlotItem>> getAvailableSlots({
    required String beauticianId, // specific ID or 'any'
    required DateTime date,
    required int durationMinutes,
    String? excludeAppointmentId,
  });
  Future<AppointmentRecord> bookAppointment({
    required SalonService service,
    required BeauticianProfile? beautician, // null = Any Available
    required DateTime date,
    required TimeSlotItem slot,
    required String paymentMethod,
    String? localImagePath,
    required AiVerificationStatus verificationStatus,
    String notes = '',
  });
  Future<AppointmentRecord> rescheduleAppointment({
    required String appointmentId,
    required DateTime newDate,
    required TimeSlotItem newSlot,
  });
  Future<AppointmentRecord> cancelAppointment(String appointmentId);
}

/// 5. AI Verification, AI Studio & Beauty Assistant Repository Interface.
abstract class AIRepository {
  /// Deterministic mock verification now; drop-in real POST /api/ai/verify-image later.
  Future<AiVerificationResult> verifyBookingImage({
    required String imagePath,
    required AiVerificationDemoScenario demoScenario,
  });

  Future<AiSavedLook> generateHairstylePreview({
    required String styleCategory,
    required String? localSelfiePath,
  });

  Future<AiSavedLook> generateHairColourPreview({
    required String colourName,
    required dynamic colourValue,
    required String? localSelfiePath,
  });

  Future<AiSavedLook> generateMakeupPreview({
    required String makeupCategory,
    required String? localSelfiePath,
  });

  Future<HairAnalysisReport> analyzeHairImage({required String? localHairImagePath});

  Future<ChatMessage> sendAssistantMessage(String prompt);
}

/// 6. Gallery Repository Interface.
abstract class GalleryRepository {
  Future<List<GalleryPhoto>> getGalleryPhotos({String? category});
}

/// 7. Notification Repository Interface (ready for Firebase Cloud Messaging).
abstract class NotificationRepository {
  Future<List<SalonNotification>> getNotifications();
  Future<void> markAsRead(String id);
  Future<void> markAllAsRead();
}

/// 8. Loyalty & Rewards Repository Interface.
abstract class LoyaltyRepository {
  Future<int> getPointsBalance();
  Future<List<LoyaltyReward>> getRewards();
  Future<List<LoyaltyPointEvent>> getHistory();
  Future<int> redeemReward(LoyaltyReward reward);
}
