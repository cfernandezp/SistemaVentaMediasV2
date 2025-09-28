import 'package:equatable/equatable.dart';
import 'user.dart';

/// Entidad para representar el token de autenticación JWT
class AuthToken extends Equatable {
  const AuthToken({
    required this.accessToken,
    required this.tokenType,
    required this.expiresAt,
    required this.issuedAt,
    this.refreshToken,
  });

  final String accessToken;
  final String tokenType; // Bearer
  final DateTime expiresAt;
  final DateTime issuedAt;
  final String? refreshToken;

  /// Verifica si el token está expirado
  bool get isExpired => DateTime.now().isAfter(expiresAt);

  /// Verifica si el token es válido (no expirado)
  bool get isValid => !isExpired;

  /// Tiempo restante hasta la expiración en segundos
  int get secondsUntilExpiry {
    final now = DateTime.now();
    if (isExpired) return 0;
    return expiresAt.difference(now).inSeconds;
  }

  /// Header de autorización para requests HTTP
  String get authorizationHeader => '$tokenType $accessToken';

  @override
  List<Object?> get props => [
        accessToken,
        tokenType,
        expiresAt,
        issuedAt,
        refreshToken,
      ];

  AuthToken copyWith({
    String? accessToken,
    String? tokenType,
    DateTime? expiresAt,
    DateTime? issuedAt,
    String? refreshToken,
  }) {
    return AuthToken(
      accessToken: accessToken ?? this.accessToken,
      tokenType: tokenType ?? this.tokenType,
      expiresAt: expiresAt ?? this.expiresAt,
      issuedAt: issuedAt ?? this.issuedAt,
      refreshToken: refreshToken ?? this.refreshToken,
    );
  }

  @override
  String toString() {
    return 'AuthToken(tokenType: $tokenType, expiresAt: $expiresAt, isValid: $isValid)';
  }
}

/// Entidad para representar sesión de usuario autenticado
class AuthSession extends Equatable {
  const AuthSession({
    required this.user,
    required this.token,
    required this.rememberMe,
    required this.loginTimestamp,
  });

  final User user;
  final AuthToken token;
  final bool rememberMe;
  final DateTime loginTimestamp;

  /// Verifica si la sesión es válida
  bool get isValid => token.isValid && user.canLogin;

  /// Verifica si debe persistir la sesión según "Recordarme" (CA-010)
  bool get shouldPersist => rememberMe;

  @override
  List<Object> get props => [user, token, rememberMe, loginTimestamp];

  AuthSession copyWith({
    User? user,
    AuthToken? token,
    bool? rememberMe,
    DateTime? loginTimestamp,
  }) {
    return AuthSession(
      user: user ?? this.user,
      token: token ?? this.token,
      rememberMe: rememberMe ?? this.rememberMe,
      loginTimestamp: loginTimestamp ?? this.loginTimestamp,
    );
  }

  @override
  String toString() {
    return 'AuthSession(user: ${user.email}, rememberMe: $rememberMe, isValid: $isValid)';
  }
}