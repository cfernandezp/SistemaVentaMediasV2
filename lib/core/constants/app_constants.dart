class AppConstants {
  // App Info
  static const String appName = 'Sistema de Medias';
  static const String appVersion = '1.0.0';

  // API Timeouts
  static const int connectionTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds

  // Validation Constants
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;
  static const int maxNameLength = 100;

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String rememberMeKey = 'remember_me';

  // Route Names
  static const String registerRoute = '/register';
  static const String loginRoute = '/login';
  static const String confirmEmailRoute = '/confirm-email';
  static const String adminDashboardRoute = '/admin';
  static const String gerenteDashboardRoute = '/gerente';
  static const String vendedorDashboardRoute = '/vendedor';

  // Email Configuration
  static const int emailTokenExpirationHours = 24;
  static const int maxEmailResendAttempts = 3;

  // Session Configuration
  static const int defaultTokenExpirationHours = 8;
  static const int rememberMeTokenExpirationDays = 30;
}