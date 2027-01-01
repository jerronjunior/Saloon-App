import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../animations/luxury_animations.dart';
import '../../features/ai_studio/presentation/ai_studio_screen.dart';
import '../../features/ai_studio/presentation/hair_analysis_screen.dart';
import '../../features/ai_studio/presentation/hair_colour_preview_screen.dart';
import '../../features/ai_studio/presentation/hairstyle_tryon_screen.dart';
import '../../features/ai_studio/presentation/makeup_preview_screen.dart';
import '../../features/ai_studio/presentation/saved_looks_screen.dart';
import '../../features/appointments/presentation/appointment_details_screen.dart';
import '../../features/appointments/presentation/my_appointments_screen.dart';
import '../../features/authentication/presentation/forgot_password_screen.dart';
import '../../features/authentication/presentation/login_screen.dart';
import '../../features/authentication/presentation/register_screen.dart';
import '../../features/beauticians/presentation/beautician_details_screen.dart';
import '../../features/beauticians/presentation/beauticians_screen.dart';
import '../../features/beauty_assistant/presentation/beauty_assistant_screen.dart';
import '../../features/booking/presentation/booking_flow_screen.dart';
import '../../features/favourites/presentation/favourites_screen.dart';
import '../../features/gallery/presentation/gallery_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/loyalty/presentation/loyalty_rewards_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/services/presentation/service_details_screen.dart';
import '../../features/services/presentation/services_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../shared/widgets/luxury_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (_, state) => luxuryPageTransition(state: state, child: const SplashScreen()),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (_, state) =>
            luxuryPageTransition(state: state, child: const OnboardingScreen()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (_, state) => luxuryPageTransition(state: state, child: const LoginScreen()),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (_, state) =>
            luxuryPageTransition(state: state, child: const RegistrationScreen()),
      ),
      GoRoute(
        path: '/forgot-password',
        pageBuilder: (_, state) =>
            luxuryPageTransition(state: state, child: const ForgotPasswordScreen()),
      ),

      // 5-Tab Floating Glassmorphic Shell (Home, Services, Booking, AI Studio, Profile)
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => LuxuryMainShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/services', builder: (_, __) => const ServicesScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/booking',
              builder: (_, state) => BookingFlowScreen(
                initialServiceId: state.uri.queryParameters['serviceId'],
                initialBeauticianId: state.uri.queryParameters['beauticianId'],
              ),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/ai-studio', builder: (_, __) => const AiStudioScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
          ]),
        ],
      ),

      // Detail & Feature Sub-Routes
      GoRoute(
        path: '/services/:id',
        pageBuilder: (_, state) => luxuryPageTransition(
          state: state,
          child: ServiceDetailsScreen(serviceId: state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/beauticians',
        pageBuilder: (_, state) =>
            luxuryPageTransition(state: state, child: const BeauticiansScreen()),
      ),
      GoRoute(
        path: '/beauticians/:id',
        pageBuilder: (_, state) => luxuryPageTransition(
          state: state,
          child: BeauticianDetailsScreen(beauticianId: state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/appointments',
        pageBuilder: (_, state) =>
            luxuryPageTransition(state: state, child: const MyAppointmentsScreen()),
      ),
      GoRoute(
        path: '/appointments/:id',
        pageBuilder: (_, state) => luxuryPageTransition(
          state: state,
          child: AppointmentDetailsScreen(appointmentId: state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/ai-studio/hairstyle',
        pageBuilder: (_, state) =>
            luxuryPageTransition(state: state, child: const HairstyleTryOnScreen()),
      ),
      GoRoute(
        path: '/ai-studio/hair-color',
        pageBuilder: (_, state) =>
            luxuryPageTransition(state: state, child: const HairColourPreviewScreen()),
      ),
      GoRoute(
        path: '/ai-studio/makeup',
        pageBuilder: (_, state) =>
            luxuryPageTransition(state: state, child: const MakeupPreviewScreen()),
      ),
      GoRoute(
        path: '/ai-studio/hair-analysis',
        pageBuilder: (_, state) =>
            luxuryPageTransition(state: state, child: const HairAnalysisScreen()),
      ),
      GoRoute(
        path: '/ai-studio/saved-looks',
        pageBuilder: (_, state) =>
            luxuryPageTransition(state: state, child: const SavedLooksScreen()),
      ),
      GoRoute(
        path: '/assistant',
        pageBuilder: (_, state) =>
            luxuryPageTransition(state: state, child: const BeautyAssistantScreen()),
      ),
      GoRoute(
        path: '/gallery',
        pageBuilder: (_, state) =>
            luxuryPageTransition(state: state, child: const GalleryScreen()),
      ),
      GoRoute(
        path: '/favourites',
        pageBuilder: (_, state) =>
            luxuryPageTransition(state: state, child: const FavouritesScreen()),
      ),
      GoRoute(
        path: '/notifications',
        pageBuilder: (_, state) =>
            luxuryPageTransition(state: state, child: const NotificationsScreen()),
      ),
      GoRoute(
        path: '/loyalty',
        pageBuilder: (_, state) =>
            luxuryPageTransition(state: state, child: const LoyaltyRewardsScreen()),
      ),
      GoRoute(
        path: '/settings',
        pageBuilder: (_, state) =>
            luxuryPageTransition(state: state, child: const SettingsScreen()),
      ),
    ],
  );
});
