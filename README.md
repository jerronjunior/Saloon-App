# Lumière Atelier — Premium 3D AI-Powered Salon Mobile Application

A luxury, 3D-inspired, richly animated **Flutter Customer Mobile Application** crafted for a single physical beauty salon with **three dedicated beauticians**. Built with Clean Architecture, Riverpod, GoRouter, Material 3, local mock repositories, and full API readiness for seamless future backend integration.

---

## Visual Design System — Dark Luxury Gradient Style

- **Palette**: Deep Background (`#080B1A`), Secondary Background (`#10152B`), Card Background (`#151B35`), Elevated Surface (`#1B2342`), Primary Purple (`#7657FF`), Electric Violet (`#925CFF`), Royal Blue (`#4169FF`), Soft Indigo (`#5965D8`), Cyan Accent (`#48C6EF`), White (`#FFFFFF`), Secondary Text (`#A7AEC8`), Muted Text (`#747D9E`), Success (`#35D6A0`), Warning (`#FFB84D`), Error (`#FF5F7E`), Border (`#293252`).
- **Typography**: `Plus Jakarta Sans` bold geometric headings paired with `Inter` for clean UI copy & metadata.
- **3D, Gradients & Glassmorphism**: Multi-stop purple/blue/indigo/cyan gradients (`primaryGradient`, `purpleGlowGradient`, `darkBackgroundGradient`, `cardGradient`, `accentGradient`), frosted `BackdropFilter` glass panels (`rgba(25, 32, 65, 0.72)`, `blur(20px)`, `1px solid rgba(255,255,255,0.09)`), radial purple/blue ambient glow canvas (`DarkLuxuryCanvas`), interactive `Matrix4` perspective-tilt cards, glowing floating AI Assistant orb, animated cyan/violet laser-scan AI verification overlay, and booking confirmation confetti.

---

## Project Structure

```text
lib/
  core/
    animations/       # Custom page transitions, AI laser scanner, orbital & depth painters
    constants/        # ApiConfig (environment flags, salon metadata, placeholder base URL)
    routing/          # GoRouter configuration covering all 32 screens + 5-tab shell
    theme/            # AppColors & Material 3 Light/Dark themes (Playfair Display + Inter)
    utils/            # Dio SalonApiClient, ApiResponse<T> & ApiException (ready for backend)
    widgets/          # Perspective3DCard, GlassPanel, BeforeAfterComparisonSlider, FloatingAiAssistantButton
  data/
    mock_data/        # 3 demo beauticians, 16 services (8 categories), 12 gallery items, promos, rewards
    models/           # Strongly-typed domain models
    repositories/     # 8 repository interfaces + local mock implementations
  features/
    onboarding/       # Splash Screen + 3-page full-screen Onboarding
    authentication/   # Login, Registration, Forgot & Reset Password
    home/             # 3D Parallax Hero, Quick Actions, Popular Services, 3 Beauticians, Promos
    services/         # Search & 8-category filter + Hero Service Details
    beauticians/      # 3 Specialists + "Any Available" + Beautician Details
    booking/          # 10-step guided booking, TableCalendar, conflict prevention, AI Scan & Confetti
    appointments/     # Upcoming/Completed/Cancelled + Details + Reschedule & Cancel
    ai_studio/        # Hub, Hairstyle Try-On, Hair Colour, Makeup Preview, Hair Analysis, Saved Looks
    beauty_assistant/ # Grounded Beauty Assistant chat interface
    gallery/          # 2-column Masonry visual gallery + full-screen zoom viewer
    favourites/       # Saved favourite services & beauticians
    notifications/    # 6-type Notification Centre
    loyalty/          # 3D Champagne membership card, rewards redemption & points history
    profile/          # Customer Profile hub + edit profile & payment history
    settings/         # Theme, language, password, notification toggles & salon policies
  shared/
    providers/        # Riverpod repository & state providers
    widgets/          # Floating glassmorphic 5-tab navigation shell + Floating AI Orb
```

---

## Package Dependencies

- `flutter_riverpod` — State management & dependency injection
- `go_router` — Declarative routing & `StatefulShellRoute` tab preservation
- `google_fonts` — Playfair Display & Inter typography
- `cached_network_image` & `shimmer` — Smooth cached photography with skeleton loading
- `flutter_animate` — 60-FPS micro-interactions, staggered fades & slides
- `table_calendar` — Interactive booking calendar
- `smooth_page_indicator` — Onboarding & promotion banner indicators
- `confetti` — Booking confirmation celebration
- `image_picker` — Camera & gallery photo capture for booking verification & AI Studio
- `dio` — Pre-configured HTTP client prepared for future REST backend integration
- `shared_preferences`, `intl`, `flutter_svg`

---

## Installation & Running

```bash
# 1. Install packages
flutter pub get

# 2. Run static analysis
flutter analyze

# 3. Run automated tests
flutter test

# 4. Launch on Android emulator, iOS simulator, or Chrome
flutter run
```

---

## Mock Data & Transparent Demo Behaviour

All salon data resides in `lib/data/mock_data/salon_mock_data.dart` and is served strictly through the 8 repository interfaces (`lib/data/repositories/repository_interfaces.dart`):
- **3 Beauticians** (clearly labelled as Demo Profiles), **16 Services** across all 8 categories, **12 Gallery Photos**, **Promotions**, **Appointments** (with real local overlap & lunch-break conflict checks), **Notifications**, and **Loyalty Rewards**.
- **AI Image Verification** uses **deterministic demo scenarios** (`Approved`, `Review Required`, `Rejected`)—never random results and clearly labelled as a local demo until a real backend vision API is connected.
- **AI Beauty Studio & Hair Analysis** are clearly labelled as local preview demonstrations ready for real generative/vision AI integration.
- **Beauty Assistant** answers strictly using the salon's catalog prices, beauticians, and hours without inventing figures.

---

## Future Backend & AI Integration Guide

Zero UI screens contain business logic or hardcoded API calls. To connect your real backend later:

1. Pass your live server URL via `--dart-define=API_BASE_URL=https://api.yourdomain.com/api/v1` and `--dart-define=USE_MOCK_REPOSITORIES=false`.
2. Implement `ApiAuthenticationRepository`, `ApiServiceRepository`, `ApiBeauticianRepository`, `ApiAppointmentRepository`, `ApiAIRepository`, `ApiGalleryRepository`, `ApiNotificationRepository`, and `ApiLoyaltyRepository` using `SalonApiClient` (`lib/core/utils/api_client.dart`).
3. Swap the 8 provider bindings in `lib/shared/providers/app_providers.dart`.
4. Connect real Vision AI (`POST /api/ai/verify-image`), generative virtual try-on models (e.g. Google Gemini Image / OpenAI Image / Replicate), LLM chatbot backend, and Firebase Cloud Messaging (FCM) on the server side—never embed third-party AI API keys inside the Flutter app.
