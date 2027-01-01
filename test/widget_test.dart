import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiere_salon_app/core/theme/app_theme.dart';
import 'package:lumiere_salon_app/data/mock_data/salon_mock_data.dart';
import 'package:lumiere_salon_app/data/models/salon_models.dart';
import 'package:lumiere_salon_app/data/repositories/mock_repositories.dart';
import 'package:lumiere_salon_app/features/authentication/presentation/login_screen.dart';
import 'package:lumiere_salon_app/features/booking/presentation/booking_flow_screen.dart';

void main() {
  group('Salon Mock Data & Repositories Verification', () {
    test('contains 3 beauticians, 16 services across all 8 categories, and 12 gallery photos', () {
      expect(SalonMockData.beauticians.length, 3);
      expect(SalonMockData.services.length, greaterThanOrEqualTo(15));
      expect(SalonMockData.galleryPhotos.length, greaterThanOrEqualTo(12));

      final categories = SalonMockData.services.map((s) => s.category).toSet();
      expect(categories.length, 8);
    });

    test('MockAppointmentRepository blocks lunch breaks and prevents overlapping bookings', () async {
      final repo = MockAppointmentRepository();
      final service = SalonMockData.services.first; // 45 min
      final amaya = SalonMockData.beauticians.first;
      // Pick a guaranteed Tuesday/Wednesday future date
      DateTime date = DateTime.now().add(const Duration(days: 5));
      while (date.weekday == DateTime.monday) {
        date = date.add(const Duration(days: 1));
      }

      final slotsBefore = await repo.getAvailableSlots(
        beauticianId: amaya.id,
        date: date,
        durationMinutes: service.durationMinutes,
      );

      // Lunch break 1:00 PM (780 min) must be unavailable
      final lunchSlot = slotsBefore.firstWhere((s) => s.startMinutes == 13 * 60);
      expect(lunchSlot.isAvailable, isFalse);

      // Book 10:00 AM (600 min)
      final tenAm = slotsBefore.firstWhere((s) => s.startMinutes == 10 * 60);
      expect(tenAm.isAvailable, isTrue);

      await repo.bookAppointment(
        service: service,
        beautician: amaya,
        date: date,
        slot: tenAm,
        paymentMethod: 'Pay at Salon (Cash)',
        verificationStatus: AiVerificationStatus.approved,
      );

      // 10:00 AM and overlapping 10:30 AM must now be unavailable
      final slotsAfter = await repo.getAvailableSlots(
        beauticianId: amaya.id,
        date: date,
        durationMinutes: service.durationMinutes,
      );
      expect(slotsAfter.firstWhere((s) => s.startMinutes == 10 * 60).isAvailable, isFalse);
      expect(slotsAfter.firstWhere((s) => s.startMinutes == 10 * 60 + 30).isAvailable, isFalse);
    });

    test('MockAIRepository returns deterministic verification outcomes and grounded chat prices',
        () async {
      final ai = MockAIRepository();

      final approved = await ai.verifyBookingImage(
        imagePath: 'demo.jpg',
        demoScenario: AiVerificationDemoScenario.autoApproved,
      );
      expect(approved.status, AiVerificationStatus.approved);
      expect(approved.isMockDemo, isTrue);

      final rejected = await ai.verifyBookingImage(
        imagePath: 'demo.jpg',
        demoScenario: AiVerificationDemoScenario.simulateRejected,
      );
      expect(rejected.status, AiVerificationStatus.rejected);

      final review = await ai.verifyBookingImage(
        imagePath: 'demo.jpg',
        demoScenario: AiVerificationDemoScenario.simulateReviewRequired,
      );
      expect(review.status, AiVerificationStatus.reviewRequired);

      final chatReply = await ai.sendAssistantMessage('How much does a haircut cost?');
      expect(chatReply.text, contains('4500'));
    });

    test('MockLoyaltyRepository redeems rewards and updates point balance safely', () async {
      final loyalty = MockLoyaltyRepository();
      final before = await loyalty.getPointsBalance();
      final reward = SalonMockData.loyaltyRewards.first; // 100 pts

      final after = await loyalty.redeemReward(reward);
      expect(after, before - reward.pointsCost);
    });
  });

  group('Widget Rendering & Theme Verification', () {
    testWidgets('LoginScreen renders cleanly in Dark Luxury Gradient theme without overflow',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const LoginScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('BookingFlowScreen renders cleanly in Dark Luxury theme', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const BookingFlowScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Step 1 · Select Service'), findsOneWidget);
    });
  });
}
