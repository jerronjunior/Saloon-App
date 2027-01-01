import 'package:flutter/material.dart';
import '../../core/constants/api_config.dart';
import '../mock_data/salon_mock_data.dart';
import '../models/salon_models.dart';
import 'repository_interfaces.dart';

class MockAuthenticationRepository implements AuthenticationRepository {
  CustomerProfile _current = SalonMockData.defaultCustomer;

  @override
  Future<CustomerProfile> login({required String email, required String password}) async {
    await Future.delayed(const Duration(milliseconds: 550));
    final nameGuess = email.split('@').first;
    final formattedName = nameGuess.isEmpty
        ? _current.fullName
        : '${nameGuess[0].toUpperCase()}${nameGuess.substring(1)}';
    _current = _current.copyWith(
      email: email.trim(),
      fullName: email.toLowerCase() == SalonMockData.defaultCustomer.email
          ? SalonMockData.defaultCustomer.fullName
          : formattedName,
    );
    return _current;
  }

  @override
  Future<CustomerProfile> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 650));
    _current = CustomerProfile(
      id: 'cust-${DateTime.now().millisecondsSinceEpoch}',
      fullName: fullName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      avatarUrl: SalonMockData.defaultCustomer.avatarUrl,
      membershipTier: 'Ivory Member',
    );
    return _current;
  }

  @override
  Future<String> requestPasswordReset(String email) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return 'Demo reset code sent to $email (use code 482910).';
  }

  @override
  Future<void> resetPassword({required String code, required String newPassword}) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<CustomerProfile> updateProfile(CustomerProfile updated) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _current = updated;
    return _current;
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 250));
  }
}

class MockServiceRepository implements ServiceRepository {
  @override
  Future<List<SalonService>> getServices({String? category, String? searchQuery}) async {
    await Future.delayed(const Duration(milliseconds: 220));
    return SalonMockData.services.where((s) {
      final matchesCat = category == null || category == 'All' || s.category == category;
      final q = (searchQuery ?? '').trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          s.name.toLowerCase().contains(q) ||
          s.category.toLowerCase().contains(q) ||
          s.description.toLowerCase().contains(q);
      return matchesCat && matchesQuery;
    }).toList();
  }

  @override
  Future<SalonService?> getServiceById(String id) async {
    for (final s in SalonMockData.services) {
      if (s.id == id) return s;
    }
    return null;
  }

  @override
  Future<List<PromotionBanner>> getPromotions() async => SalonMockData.promotions;

  @override
  Future<List<ReviewItem>> getReviewsForService(String serviceName) async {
    final matched = SalonMockData.reviews.where((r) => r.serviceName == serviceName).toList();
    return matched.isNotEmpty ? matched : SalonMockData.reviews.take(2).toList();
  }
}

class MockBeauticianRepository implements BeauticianRepository {
  @override
  Future<List<BeauticianProfile>> getBeauticians() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return SalonMockData.beauticians;
  }

  @override
  Future<BeauticianProfile?> getBeauticianById(String id) async {
    for (final b in SalonMockData.beauticians) {
      if (b.id == id) return b;
    }
    return null;
  }

  @override
  Future<List<ReviewItem>> getReviewsForBeautician(String beauticianName) async {
    final first = beauticianName.split(' ').first.toLowerCase();
    final matched =
        SalonMockData.reviews.where((r) => r.comment.toLowerCase().contains(first)).toList();
    return matched.isNotEmpty ? matched : SalonMockData.reviews.take(2).toList();
  }
}

/// Local mock booking engine with REAL overlap & lunch-break conflict detection!
class MockAppointmentRepository implements AppointmentRepository {
  final List<AppointmentRecord> _store = SalonMockData.initialAppointments();

  static String _formatMinutes(int totalMinutes) {
    final h24 = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    final period = h24 >= 12 ? 'PM' : 'AM';
    final h12 = h24 == 0 ? 12 : (h24 > 12 ? h24 - 12 : h24);
    return '${h12.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')} $period';
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _overlaps(int aStart, int aEnd, int bStart, int bEnd) => aStart < bEnd && bStart < aEnd;

  @override
  Future<List<AppointmentRecord>> getAppointments() async {
    await Future.delayed(const Duration(milliseconds: 180));
    return List.unmodifiable(_store);
  }

  @override
  Future<List<TimeSlotItem>> getAvailableSlots({
    required String beauticianId,
    required DateTime date,
    required int durationMinutes,
    String? excludeAppointmentId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 220));
    final isMonday = date.weekday == DateTime.monday;
    final slots = <TimeSlotItem>[];

    // Working hours 9:00 AM (540) to 6:30 PM (1110), step 30 mins
    for (int start = 9 * 60; start + durationMinutes <= 19 * 60; start += 30) {
      final end = start + durationMinutes;

      if (isMonday && beauticianId != 'b-dilini') {
        slots.add(TimeSlotItem(
          time: _formatMinutes(start),
          startMinutes: start,
          isAvailable: false,
          reason: 'Salon closed / Day off',
        ));
        continue;
      }

      // Lunch break 1:00 PM – 2:00 PM (780 – 840)
      if (_overlaps(start, end, 13 * 60, 14 * 60)) {
        slots.add(TimeSlotItem(
          time: _formatMinutes(start),
          startMinutes: start,
          isAvailable: false,
          reason: 'Lunch break',
        ));
        continue;
      }

      // Demo busy slot at 11:30 AM on even days for realism
      final isDemoBusy = date.day.isEven && start == 11 * 60 + 30 && beauticianId == 'b-kasun';

      // Check existing upcoming appointments in local store for real overlap prevention
      final hasConflict = _store.any((a) {
        if (a.status != AppointmentStatus.upcoming) return false;
        if (excludeAppointmentId != null && a.id == excludeAppointmentId) return false;
        if (!_sameDay(a.date, date)) return false;
        if (beauticianId != 'any' && a.beauticianId != beauticianId) return false;
        return _overlaps(start, end, a.startMinutes, a.startMinutes + a.durationMinutes);
      });

      slots.add(TimeSlotItem(
        time: _formatMinutes(start),
        startMinutes: start,
        isAvailable: !hasConflict && !isDemoBusy,
        reason: hasConflict || isDemoBusy ? 'Reserved' : null,
      ));
    }

    return slots;
  }

  @override
  Future<AppointmentRecord> bookAppointment({
    required SalonService service,
    required BeauticianProfile? beautician,
    required DateTime date,
    required TimeSlotItem slot,
    required String paymentMethod,
    String? localImagePath,
    required AiVerificationStatus verificationStatus,
    String notes = '',
  }) async {
    await Future.delayed(const Duration(milliseconds: 550));
    final chosen = beautician ?? SalonMockData.beauticians.first;

    // Re-check overlap right before committing
    final conflict = _store.any((a) =>
        a.status == AppointmentStatus.upcoming &&
        a.beauticianId == chosen.id &&
        _sameDay(a.date, date) &&
        _overlaps(
          slot.startMinutes,
          slot.startMinutes + service.durationMinutes,
          a.startMinutes,
          a.startMinutes + a.durationMinutes,
        ));
    if (conflict) {
      throw Exception('This time slot overlaps an existing booking. Please pick another time.');
    }

    final code = 'LUM-2026-${1000 + (_store.length * 137) % 8999}';
    final record = AppointmentRecord(
      id: 'appt-${DateTime.now().millisecondsSinceEpoch}',
      bookingCode: code,
      serviceId: service.id,
      serviceName: service.name,
      serviceImageUrl: service.imageUrl,
      beauticianId: chosen.id,
      beauticianName: chosen.name,
      beauticianPhotoUrl: chosen.photoUrl,
      date: date,
      timeLabel: slot.time,
      startMinutes: slot.startMinutes,
      durationMinutes: service.durationMinutes,
      price: service.price,
      paymentMethod: paymentMethod,
      paymentStatus: paymentMethod.contains('Card') ? 'Paid' : 'Pending',
      status: AppointmentStatus.upcoming,
      localImagePath: localImagePath,
      verificationStatus: verificationStatus,
      notes: notes,
    );
    _store.insert(0, record);
    return record;
  }

  @override
  Future<AppointmentRecord> rescheduleAppointment({
    required String appointmentId,
    required DateTime newDate,
    required TimeSlotItem newSlot,
  }) async {
    await Future.delayed(const Duration(milliseconds: 350));
    final idx = _store.indexWhere((a) => a.id == appointmentId);
    if (idx == -1) throw Exception('Appointment not found.');
    final updated = _store[idx].copyWith(
      date: newDate,
      timeLabel: newSlot.time,
      startMinutes: newSlot.startMinutes,
    );
    _store[idx] = updated;
    return updated;
  }

  @override
  Future<AppointmentRecord> cancelAppointment(String appointmentId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final idx = _store.indexWhere((a) => a.id == appointmentId);
    if (idx == -1) throw Exception('Appointment not found.');
    final updated = _store[idx].copyWith(status: AppointmentStatus.cancelled);
    _store[idx] = updated;
    return updated;
  }
}

/// Clearly labelled Mock AI Repository (deterministic scenarios, never random!).
class MockAIRepository implements AIRepository {
  static const Map<String, String> _hairstyleDemoImages = {
    'Short Hair':
        'https://images.unsplash.com/photo-1580489944761-15a19d654956?auto=format&fit=crop&w=800&q=80',
    'Long Hair':
        'https://images.unsplash.com/photo-1519699047748-de8e457a634e?auto=format&fit=crop&w=800&q=80',
    'Layered Hair':
        'https://images.unsplash.com/photo-1522337094846-8a818192de1f?auto=format&fit=crop&w=800&q=80',
    'Bob Haircut':
        'https://images.unsplash.com/photo-1595476108010-b4d1f102b1b1?auto=format&fit=crop&w=800&q=80',
    'Modern Styles':
        'https://images.unsplash.com/photo-1562322140-8baeececf3df?auto=format&fit=crop&w=800&q=80',
    'Classic Styles':
        'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?auto=format&fit=crop&w=800&q=80',
  };

  static const Map<String, String> _makeupDemoImages = {
    'Natural Makeup':
        'https://images.unsplash.com/photo-1522337660859-02fbefca4702?auto=format&fit=crop&w=800&q=80',
    'Party Makeup':
        'https://images.unsplash.com/photo-1512496015851-a90fb38ba796?auto=format&fit=crop&w=800&q=80',
    'Bridal Makeup':
        'https://images.unsplash.com/photo-1487412947147-5cebf100ffc2?auto=format&fit=crop&w=800&q=80',
    'Evening Makeup':
        'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=800&q=80',
  };

  @override
  Future<AiVerificationResult> verifyBookingImage({
    required String imagePath,
    required AiVerificationDemoScenario demoScenario,
  }) async {
    await Future.delayed(const Duration(milliseconds: 2200));
    switch (demoScenario) {
      case AiVerificationDemoScenario.autoApproved:
        return const AiVerificationResult(
          status: AiVerificationStatus.approved,
          confidence: 0.96,
          headline: 'APPROVED',
          message: 'Human image detected. You can continue.',
          isMockDemo: true,
        );
      case AiVerificationDemoScenario.simulateRejected:
        return const AiVerificationResult(
          status: AiVerificationStatus.rejected,
          confidence: 0.14,
          headline: 'REJECTED',
          message: "We couldn't detect the required human image. Please upload another photo.",
          isMockDemo: true,
        );
      case AiVerificationDemoScenario.simulateReviewRequired:
        return const AiVerificationResult(
          status: AiVerificationStatus.reviewRequired,
          confidence: 0.58,
          headline: 'REVIEW REQUIRED',
          message:
              "We couldn't confidently verify this image. Please try again or request manual review.",
          isMockDemo: true,
        );
    }
  }

  @override
  Future<AiSavedLook> generateHairstylePreview({
    required String styleCategory,
    required String? localSelfiePath,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1200));
    final suggestedId = styleCategory == 'Bob Haircut' ? 'svc-02' : 'svc-01';
    return AiSavedLook(
      id: 'look-${DateTime.now().millisecondsSinceEpoch}',
      toolType: 'Hairstyle',
      title: '$styleCategory Preview',
      styleLabel: styleCategory,
      beforeImageUrl: SalonMockData.defaultCustomer.avatarUrl,
      afterImageUrl: _hairstyleDemoImages[styleCategory] ?? _hairstyleDemoImages['Layered Hair']!,
      localSelfiePath: localSelfiePath,
      suggestedServiceId: suggestedId,
      isFavourite: false,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<AiSavedLook> generateHairColourPreview({
    required String colourName,
    required dynamic colourValue,
    required String? localSelfiePath,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1100));
    return AiSavedLook(
      id: 'look-${DateTime.now().millisecondsSinceEpoch}',
      toolType: 'Hair Colour',
      title: '$colourName Tone',
      styleLabel: colourName,
      beforeImageUrl: SalonMockData.defaultCustomer.avatarUrl,
      afterImageUrl:
          'https://images.unsplash.com/photo-1605497788044-5a32c7078486?auto=format&fit=crop&w=800&q=80',
      localSelfiePath: localSelfiePath,
      tintOverlay: colourValue is Color ? colourValue : null,
      suggestedServiceId: colourName == 'Blonde' ? 'svc-06' : 'svc-07',
      isFavourite: false,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<AiSavedLook> generateMakeupPreview({
    required String makeupCategory,
    required String? localSelfiePath,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1100));
    return AiSavedLook(
      id: 'look-${DateTime.now().millisecondsSinceEpoch}',
      toolType: 'Makeup',
      title: makeupCategory,
      styleLabel: makeupCategory,
      beforeImageUrl: SalonMockData.defaultCustomer.avatarUrl,
      afterImageUrl: _makeupDemoImages[makeupCategory] ?? _makeupDemoImages['Natural Makeup']!,
      localSelfiePath: localSelfiePath,
      suggestedServiceId: makeupCategory == 'Bridal Makeup' ? 'svc-13' : 'svc-12',
      isFavourite: false,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<HairAnalysisReport> analyzeHairImage({required String? localHairImagePath}) async {
    await Future.delayed(const Duration(milliseconds: 1600));
    return const HairAnalysisReport(
      hairLength: 'Medium-Long (Shoulder to Mid-Back)',
      hairTexture: 'Soft Natural Waves (Type 2B)',
      hairColour: 'Deep Espresso Brown with Warm Undertones',
      moistureLevel: 'Moderate Dryness at Ends',
      styleSummary: 'Soft Face-Framing Silhouette',
      recommendations: [
        'Use a lightweight camellia or argan oil serum on damp ends to boost mirror gloss.',
        'Schedule a botanical conditioning treatment every 4–6 weeks to smooth humidity frizz.',
        'Soft internal layering complements natural 2B waves without losing fullness.',
      ],
      suggestedServiceId: 'svc-08',
      demoDisclaimer:
          'Demo Preview: Displayed traits are local demonstration data until a real vision AI backend is connected. Cosmetic guidance only — not a medical assessment.',
    );
  }

  /// Grounded strictly in SalonMockData (never invents prices, services, or availability).
  @override
  Future<ChatMessage> sendAssistantMessage(String prompt) async {
    await Future.delayed(const Duration(milliseconds: 850));
    final q = prompt.toLowerCase();

    if (q.contains('cost') || q.contains('price') || q.contains('haircut')) {
      final cut = SalonMockData.services[0];
      final bob = SalonMockData.services[1];
      final fade = SalonMockData.services[2];
      return ChatMessage(
        id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
        isUser: false,
        text:
            'Here are our current Haircut prices at ${ApiConfig.salonName}:\n• ${cut.name}: Rs. ${cut.price.toInt()} (${cut.durationMinutes} min)\n• ${bob.name}: Rs. ${bob.price.toInt()} (${bob.durationMinutes} min)\n• ${fade.name}: Rs. ${fade.price.toInt()} (${fade.durationMinutes} min)\n\nWould you like to preview a cut in AI Studio or reserve a slot?',
        timestamp: DateTime.now(),
        quickReplies: const ['Book a haircut', 'Which beautician is available?'],
        suggestedServiceId: cut.id,
      );
    }

    if (q.contains('opening') || q.contains('time') || q.contains('hours')) {
      return ChatMessage(
        id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
        isUser: false,
        text:
            '${ApiConfig.salonName} is open ${ApiConfig.salonHours} at ${ApiConfig.salonAddress}.\n\nFor assistance you can also reach our concierge at ${ApiConfig.salonPhone}.',
        timestamp: DateTime.now(),
        quickReplies: const ['How can I book an appointment?', 'What services are available?'],
      );
    }

    if (q.contains('beautician') || q.contains('stylist') || q.contains('available')) {
      final lines = SalonMockData.beauticians
          .map((b) => '• ${b.name} — ${b.specialization} (${b.availabilityStatus})')
          .join('\n');
      return ChatMessage(
        id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
        isUser: false,
        text:
            'Our three salon specialists (demo schedule):\n$lines\n\nYou can also select "Any Available Beautician" during booking for the earliest live slot.',
        timestamp: DateTime.now(),
        quickReplies: const ['How can I book an appointment?', 'What haircut suits my style?'],
      );
    }

    if (q.contains('service')) {
      return ChatMessage(
        id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
        isUser: false,
        text:
            'We offer 16 bespoke rituals across 8 categories: Haircut, Hair Styling, Hair Colouring, Hair Treatment, Facial, Makeup, Beard Grooming, and Other Services.\n\nPopular picks include Signature Precision Haircut (Rs. 4,500), Champagne Dimensional Balayage (Rs. 16,500), and 24K Gold Hydra-Glow Facial (Rs. 8,800).',
        timestamp: DateTime.now(),
        quickReplies: const ['How much does a haircut cost?', 'Which beautician is available?'],
        suggestedServiceId: 'svc-06',
      );
    }

    if (q.contains('suit') || q.contains('style') || q.contains('recommend')) {
      return ChatMessage(
        id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
        isUser: false,
        text:
            'For effortless luxury movement, soft face-framing layers or a Parisian Textured Bob flatter most face shapes. You can upload a selfie in our AI Beauty Studio to preview hairstyles and colours before booking!',
        timestamp: DateTime.now(),
        quickReplies: const ['How much does a haircut cost?', 'How can I book an appointment?'],
        suggestedServiceId: 'svc-02',
      );
    }

    return ChatMessage(
      id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
      isUser: false,
      text:
          'To book an appointment, tap the Booking tab below: pick your service, select one of our three beauticians (or Any Available), pick your date & time slot, complete quick photo verification, and confirm!',
      timestamp: DateTime.now(),
      quickReplies: const [
        'What services are available?',
        'What is the salon opening time?',
        'How much does a haircut cost?',
      ],
    );
  }
}

class MockGalleryRepository implements GalleryRepository {
  @override
  Future<List<GalleryPhoto>> getGalleryPhotos({String? category}) async {
    await Future.delayed(const Duration(milliseconds: 200));
    if (category == null || category == 'All') return SalonMockData.galleryPhotos;
    return SalonMockData.galleryPhotos.where((g) => g.category == category).toList();
  }
}

class MockNotificationRepository implements NotificationRepository {
  final List<SalonNotification> _items = SalonMockData.initialNotifications();

  @override
  Future<List<SalonNotification>> getNotifications() async => List.unmodifiable(_items);

  @override
  Future<void> markAsRead(String id) async {
    final idx = _items.indexWhere((n) => n.id == id);
    if (idx != -1) _items[idx] = _items[idx].copyWith(isRead: true);
  }

  @override
  Future<void> markAllAsRead() async {
    for (int i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isRead: true);
    }
  }
}

class MockLoyaltyRepository implements LoyaltyRepository {
  int _points = 290;
  final List<LoyaltyPointEvent> _history = SalonMockData.initialLoyaltyHistory();

  @override
  Future<int> getPointsBalance() async => _points;

  @override
  Future<List<LoyaltyReward>> getRewards() async => SalonMockData.loyaltyRewards;

  @override
  Future<List<LoyaltyPointEvent>> getHistory() async => List.unmodifiable(_history);

  @override
  Future<int> redeemReward(LoyaltyReward reward) async {
    await Future.delayed(const Duration(milliseconds: 350));
    if (_points < reward.pointsCost) {
      throw Exception('You need ${reward.pointsCost - _points} more points to redeem this reward.');
    }
    _points -= reward.pointsCost;
    _history.insert(
      0,
      LoyaltyPointEvent(
        id: 'lp-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Redeemed: ${reward.title}',
        deltaPoints: -reward.pointsCost,
        date: DateTime.now(),
      ),
    );
    return _points;
  }
}
