/// Environment-based API configuration prepared for future backend integration.
/// Currently the app runs purely on local mock repositories (`useMockRepositories = true`).
class ApiConfig {
  static const bool useMockRepositories = bool.fromEnvironment(
    'USE_MOCK_REPOSITORIES',
    defaultValue: true,
  );

  /// Placeholder backend base URL for future Phase 2 backend integration.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.lumiereatelier.example.com/api/v1',
  );

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 45);

  static const String salonName = 'Lumière Atelier';
  static const String salonTagline = 'Bespoke Beauty & Intelligent Styling';
  static const String salonAddress = '42 Flower Road, Colombo 07';
  static const String salonPhone = '+94 11 269 4800';
  static const String salonEmail = 'concierge@lumiereatelier.lk';
  static const String salonHours = 'Tue – Sun · 9:00 AM – 7:00 PM (Mon Closed)';
  static const String currencySymbol = 'Rs.';
}
