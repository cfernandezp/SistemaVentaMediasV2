import '../../domain/entities/auth_token.dart';
import '../../domain/entities/login_request.dart';
import 'user_model.dart';

/// Modelo para la respuesta de login desde la API
class AuthResponseModel {
  const AuthResponseModel({
    required this.user,
    required this.token,
    required this.message,
    this.rememberMe = false,
  });

  final UserModel user;
  final AuthTokenModel token;
  final String message;
  final bool rememberMe;

  /// Factory desde JSON de respuesta de login API
  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      token: AuthTokenModel.fromJson(json['token'] as Map<String, dynamic>),
      message: json['message'] as String? ?? 'Login exitoso',
      rememberMe: json['rememberMe'] as bool? ?? false,
    );
  }

  /// Convierte a AuthSession entity
  AuthSession toEntity() {
    return AuthSession(
      user: user,
      token: token.toEntity(),
      rememberMe: rememberMe,
      loginTimestamp: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'token': token.toJson(),
      'message': message,
      'rememberMe': rememberMe,
    };
  }
}

/// Modelo para el token JWT desde la API
class AuthTokenModel extends AuthToken {
  const AuthTokenModel({
    required super.accessToken,
    required super.tokenType,
    required super.expiresAt,
    required super.issuedAt,
    super.refreshToken,
  });

  /// Factory desde JSON de respuesta de API
  factory AuthTokenModel.fromJson(Map<String, dynamic> json) {
    return AuthTokenModel(
      accessToken: json['access_token'] as String,
      tokenType: json['token_type'] as String? ?? 'Bearer',
      expiresAt: json['expires_at'] != null
          ? DateTime.parse(json['expires_at'] as String)
          : DateTime.now().add(const Duration(hours: 8)), // Default 8 hours
      issuedAt: json['issued_at'] != null
          ? DateTime.parse(json['issued_at'] as String)
          : DateTime.now(),
      refreshToken: json['refresh_token'] as String?,
    );
  }

  /// Convierte a entity
  AuthToken toEntity() {
    return AuthToken(
      accessToken: accessToken,
      tokenType: tokenType,
      expiresAt: expiresAt,
      issuedAt: issuedAt,
      refreshToken: refreshToken,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'token_type': tokenType,
      'expires_at': expiresAt.toIso8601String(),
      'issued_at': issuedAt.toIso8601String(),
      'refresh_token': refreshToken,
    };
  }
}

/// Modelo para request de login
class LoginRequestModel {
  const LoginRequestModel({
    required this.email,
    required this.password,
    required this.rememberMe,
  });

  final String email;
  final String password;
  final bool rememberMe;

  Map<String, dynamic> toJson() {
    return {
      'email': email.trim().toLowerCase(),
      'password': password,
      'remember_me': rememberMe,
    };
  }

  factory LoginRequestModel.fromEntity(LoginRequest loginRequest) {
    return LoginRequestModel(
      email: loginRequest.email,
      password: loginRequest.password,
      rememberMe: loginRequest.rememberMe,
    );
  }
}