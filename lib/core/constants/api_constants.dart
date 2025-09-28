class ApiConstants {
  // Base URL - Esta debe configurarse según el proyecto real
  static const String baseUrl = 'YOUR_SUPABASE_URL';
  static const String apiVersion = 'v1';

  // Auth Endpoints (Edge Functions)
  static const String registerEndpoint = '/auth/register';
  static const String loginEndpoint = '/auth/login';
  static const String confirmEmailEndpoint = '/auth/confirm-email';
  static const String resendConfirmationEndpoint = '/auth/resend-confirmation';
  static const String verifyTokenEndpoint = '/auth/verify-token';
  static const String logoutEndpoint = '/auth/logout';
  static const String forgotPasswordEndpoint = '/auth/forgot-password';
  static const String resetPasswordEndpoint = '/auth/reset-password';

  // Error Messages
  static const String networkErrorMessage = 'Error de conexión. Verifica tu internet.';
  static const String serverErrorMessage = 'Error del servidor. Intenta más tarde.';
  static const String unknownErrorMessage = 'Error desconocido. Intenta más tarde.';

  // Request Headers
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Status Codes
  static const int successStatusCode = 200;
  static const int createdStatusCode = 201;
  static const int badRequestStatusCode = 400;
  static const int unauthorizedStatusCode = 401;
  static const int forbiddenStatusCode = 403;
  static const int notFoundStatusCode = 404;
  static const int conflictStatusCode = 409;
  static const int serverErrorStatusCode = 500;
}