import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/mock_data/salon_mock_data.dart';
import '../../data/models/salon_models.dart';
import '../../data/repositories/mock_repositories.dart';
import '../../data/repositories/repository_interfaces.dart';

// ===================== REPOSITORY PROVIDERS =====================
// Swap any provider below with an Api*Repository implementation when backend is connected.

final authRepositoryProvider = Provider<AuthenticationRepository>(
  (ref) => MockAuthenticationRepository(),
);
final serviceRepositoryProvider = Provider<ServiceRepository>(
  (ref) => MockServiceRepository(),
);
final beauticianRepositoryProvider = Provider<BeauticianRepository>(
  (ref) => MockBeauticianRepository(),
);
final appointmentRepositoryProvider = Provider<AppointmentRepository>(
  (ref) => MockAppointmentRepository(),
);
final aiRepositoryProvider = Provider<AIRepository>(
  (ref) => MockAIRepository(),
);
final galleryRepositoryProvider = Provider<GalleryRepository>(
  (ref) => MockGalleryRepository(),
);
final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => MockNotificationRepository(),
);
final loyaltyRepositoryProvider = Provider<LoyaltyRepository>(
  (ref) => MockLoyaltyRepository(),
);

// ===================== AUTH & USER SESSION =====================

class AuthState {
  final bool isAuthenticated;
  final bool hasSeenOnboarding;
  final bool isLoading;
  final CustomerProfile user;

  const AuthState({
    this.isAuthenticated = false,
    this.hasSeenOnboarding = false,
    this.isLoading = false,
    this.user = SalonMockData.defaultCustomer,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? hasSeenOnboarding,
    bool? isLoading,
    CustomerProfile? user,
  }) =>
      AuthState(
        isAuthenticated: isAuthenticated ?? this.isAuthenticated,
        hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
        isLoading: isLoading ?? this.isLoading,
        user: user ?? this.user,
      );
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthenticationRepository _repo;
  AuthNotifier(this._repo) : super(const AuthState()) {
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final seen = prefs.getBool('lumiere_onboarding_seen') ?? false;
      state = state.copyWith(hasSeenOnboarding: seen);
    } catch (_) {}
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(hasSeenOnboarding: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('lumiere_onboarding_seen', true);
    } catch (_) {}
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true);
    final profile = await _repo.login(email: email, password: password);
    state = state.copyWith(isLoading: false, isAuthenticated: true, user: profile);
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true);
    final profile = await _repo.register(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
    );
    state = state.copyWith(isLoading: false, isAuthenticated: true, user: profile);
  }

  Future<void> updateProfile(CustomerProfile updated) async {
    final saved = await _repo.updateProfile(updated);
    state = state.copyWith(user: saved);
  }

  Future<void> logout() async {
    await _repo.logout();
    state = state.copyWith(isAuthenticated: false);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(ref.watch(authRepositoryProvider)),
);

// ===================== APPOINTMENTS STATE =====================

class AppointmentsNotifier extends StateNotifier<AsyncValue<List<AppointmentRecord>>> {
  final AppointmentRepository _repo;
  AppointmentsNotifier(this._repo) : super(const AsyncValue.loading()) {
    refresh();
  }

  Future<void> refresh() async {
    state = AsyncValue.data(await _repo.getAppointments());
  }

  Future<AppointmentRecord> book({
    required SalonService service,
    required BeauticianProfile? beautician,
    required DateTime date,
    required TimeSlotItem slot,
    required String paymentMethod,
    String? localImagePath,
    required AiVerificationStatus verificationStatus,
    String notes = '',
  }) async {
    final created = await _repo.bookAppointment(
      service: service,
      beautician: beautician,
      date: date,
      slot: slot,
      paymentMethod: paymentMethod,
      localImagePath: localImagePath,
      verificationStatus: verificationStatus,
      notes: notes,
    );
    await refresh();
    return created;
  }

  Future<void> reschedule(String id, DateTime date, TimeSlotItem slot) async {
    await _repo.rescheduleAppointment(appointmentId: id, newDate: date, newSlot: slot);
    await refresh();
  }

  Future<void> cancel(String id) async {
    await _repo.cancelAppointment(id);
    await refresh();
  }
}

final appointmentsProvider =
    StateNotifierProvider<AppointmentsNotifier, AsyncValue<List<AppointmentRecord>>>(
  (ref) => AppointmentsNotifier(ref.watch(appointmentRepositoryProvider)),
);

// ===================== FAVOURITES STATE =====================

class FavouritesState {
  final Set<String> serviceIds;
  final Set<String> beauticianIds;
  final Set<String> galleryIds;

  const FavouritesState({
    this.serviceIds = const {'svc-01', 'svc-06'},
    this.beauticianIds = const {'b-amaya'},
    this.galleryIds = const {'gal-01', 'gal-03'},
  });

  FavouritesState copyWith({
    Set<String>? serviceIds,
    Set<String>? beauticianIds,
    Set<String>? galleryIds,
  }) =>
      FavouritesState(
        serviceIds: serviceIds ?? this.serviceIds,
        beauticianIds: beauticianIds ?? this.beauticianIds,
        galleryIds: galleryIds ?? this.galleryIds,
      );
}

class FavouritesNotifier extends StateNotifier<FavouritesState> {
  FavouritesNotifier() : super(const FavouritesState());

  void toggleService(String id) {
    final next = {...state.serviceIds};
    next.contains(id) ? next.remove(id) : next.add(id);
    state = state.copyWith(serviceIds: next);
  }

  void toggleBeautician(String id) {
    final next = {...state.beauticianIds};
    next.contains(id) ? next.remove(id) : next.add(id);
    state = state.copyWith(beauticianIds: next);
  }

  void toggleGallery(String id) {
    final next = {...state.galleryIds};
    next.contains(id) ? next.remove(id) : next.add(id);
    state = state.copyWith(galleryIds: next);
  }
}

final favouritesProvider = StateNotifierProvider<FavouritesNotifier, FavouritesState>(
  (ref) => FavouritesNotifier(),
);

// ===================== SAVED AI LOOKS =====================

class SavedLooksNotifier extends StateNotifier<List<AiSavedLook>> {
  SavedLooksNotifier() : super(SalonMockData.initialSavedLooks());

  void saveLook(AiSavedLook look) {
    final exists = state.any((l) => l.id == look.id);
    if (!exists) {
      state = [look.copyWith(isFavourite: true), ...state];
    }
  }

  void toggleFavourite(String id) {
    state = state.map((l) => l.id == id ? l.copyWith(isFavourite: !l.isFavourite) : l).toList();
  }

  void removeLook(String id) {
    state = state.where((l) => l.id != id).toList();
  }
}

final savedLooksProvider = StateNotifierProvider<SavedLooksNotifier, List<AiSavedLook>>(
  (ref) => SavedLooksNotifier(),
);

// ===================== NOTIFICATIONS & LOYALTY & SETTINGS =====================

class NotificationsNotifier extends StateNotifier<List<SalonNotification>> {
  final NotificationRepository _repo;
  NotificationsNotifier(this._repo) : super(SalonMockData.initialNotifications());

  Future<void> markRead(String id) async {
    await _repo.markAsRead(id);
    state = await _repo.getNotifications();
  }

  Future<void> markAllRead() async {
    await _repo.markAllAsRead();
    state = await _repo.getNotifications();
  }

  void addLocalNotification(SalonNotification n) {
    state = [n, ...state];
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<SalonNotification>>(
  (ref) => NotificationsNotifier(ref.watch(notificationRepositoryProvider)),
);

class LoyaltyState {
  final int points;
  final List<LoyaltyReward> rewards;
  final List<LoyaltyPointEvent> history;

  const LoyaltyState({
    required this.points,
    required this.rewards,
    required this.history,
  });
}

class LoyaltyNotifier extends StateNotifier<LoyaltyState> {
  final LoyaltyRepository _repo;
  LoyaltyNotifier(this._repo)
      : super(LoyaltyState(
          points: 290,
          rewards: SalonMockData.loyaltyRewards,
          history: SalonMockData.initialLoyaltyHistory(),
        ));

  Future<void> redeem(LoyaltyReward reward) async {
    final nextBalance = await _repo.redeemReward(reward);
    final nextHistory = await _repo.getHistory();
    state = LoyaltyState(points: nextBalance, rewards: state.rewards, history: nextHistory);
  }
}

final loyaltyProvider = StateNotifierProvider<LoyaltyNotifier, LoyaltyState>(
  (ref) => LoyaltyNotifier(ref.watch(loyaltyRepositoryProvider)),
);

class AppSettingsState {
  final ThemeMode themeMode;
  final String language;
  final bool bookingNotifications;
  final bool promoNotifications;
  final bool reminderNotifications;

  const AppSettingsState({
    this.themeMode = ThemeMode.light,
    this.language = 'English',
    this.bookingNotifications = true,
    this.promoNotifications = true,
    this.reminderNotifications = true,
  });

  AppSettingsState copyWith({
    ThemeMode? themeMode,
    String? language,
    bool? bookingNotifications,
    bool? promoNotifications,
    bool? reminderNotifications,
  }) =>
      AppSettingsState(
        themeMode: themeMode ?? this.themeMode,
        language: language ?? this.language,
        bookingNotifications: bookingNotifications ?? this.bookingNotifications,
        promoNotifications: promoNotifications ?? this.promoNotifications,
        reminderNotifications: reminderNotifications ?? this.reminderNotifications,
      );
}

class SettingsNotifier extends StateNotifier<AppSettingsState> {
  SettingsNotifier() : super(const AppSettingsState());

  void setTheme(ThemeMode mode) => state = state.copyWith(themeMode: mode);
  void setLanguage(String lang) => state = state.copyWith(language: lang);
  void toggleBookingNotif(bool v) => state = state.copyWith(bookingNotifications: v);
  void togglePromoNotif(bool v) => state = state.copyWith(promoNotifications: v);
  void toggleReminderNotif(bool v) => state = state.copyWith(reminderNotifications: v);
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettingsState>(
  (ref) => SettingsNotifier(),
);
