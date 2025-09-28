import 'package:equatable/equatable.dart';

/// Eventos de autenticación para el AuthBloc
/// Cada evento representa una acción específica que el usuario puede realizar
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

// ========== EVENTOS PARA HU-001: REGISTRO ==========

/// Evento para registrar un nuevo usuario
/// Implementa CA-003 de HU-001
class AuthRegisterRequested extends AuthEvent {
  final String email;
  final String password;
  final String confirmPassword;
  final String nombreCompleto;

  const AuthRegisterRequested({
    required this.email,
    required this.password,
    required this.confirmPassword,
    required this.nombreCompleto,
  });

  @override
  List<Object> get props => [email, password, confirmPassword, nombreCompleto];

  @override
  String toString() {
    return 'AuthRegisterRequested(email: $email, nombreCompleto: $nombreCompleto)';
  }
}

/// Evento para confirmar el email
/// Implementa CA-005, CA-006 de HU-001
class AuthEmailConfirmationRequested extends AuthEvent {
  final String token;

  const AuthEmailConfirmationRequested({required this.token});

  @override
  List<Object> get props => [token];

  @override
  String toString() {
    // Por seguridad, no mostrar el token completo
    final maskedToken = token.length > 8
        ? '${token.substring(0, 4)}...${token.substring(token.length - 4)}'
        : '***';
    return 'AuthEmailConfirmationRequested(token: $maskedToken)';
  }
}

/// Evento para reenviar email de confirmación
/// Implementa CA-007 de HU-001
class AuthResendConfirmationRequested extends AuthEvent {
  final String email;

  const AuthResendConfirmationRequested({required this.email});

  @override
  List<Object> get props => [email];

  @override
  String toString() {
    return 'AuthResendConfirmationRequested(email: $email)';
  }
}

// ========== EVENTOS PARA HU-002: LOGIN ==========

/// Evento para iniciar sesión
/// Implementa CA-003, CA-004, CA-005, CA-006, CA-007, CA-008, CA-009 de HU-002
class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;
  final bool rememberMe;

  const AuthLoginRequested({
    required this.email,
    required this.password,
    this.rememberMe = false,
  });

  @override
  List<Object> get props => [email, password, rememberMe];

  @override
  String toString() {
    return 'AuthLoginRequested(email: $email, rememberMe: $rememberMe)';
  }
}

/// Evento para verificar token existente
/// Implementa CA-012 de HU-002
class AuthTokenVerificationRequested extends AuthEvent {
  const AuthTokenVerificationRequested();

  @override
  String toString() => 'AuthTokenVerificationRequested()';
}

/// Evento para obtener usuario actual
/// Implementa CA-011 de HU-002
class AuthCurrentUserRequested extends AuthEvent {
  const AuthCurrentUserRequested();

  @override
  String toString() => 'AuthCurrentUserRequested()';
}

// ========== EVENTOS PARA HU-003: LOGOUT ==========

/// Evento para cerrar sesión
class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();

  @override
  String toString() => 'AuthLogoutRequested()';
}

// ========== EVENTOS PARA HU-004: RECUPERAR CONTRASEÑA ==========

/// Evento para solicitar recuperación de contraseña
class AuthPasswordResetRequested extends AuthEvent {
  final String email;

  const AuthPasswordResetRequested({required this.email});

  @override
  List<Object> get props => [email];

  @override
  String toString() {
    return 'AuthPasswordResetRequested(email: $email)';
  }
}

/// Evento para restablecer contraseña con token
class AuthPasswordResetWithTokenRequested extends AuthEvent {
  final String token;
  final String newPassword;
  final String confirmPassword;

  const AuthPasswordResetWithTokenRequested({
    required this.token,
    required this.newPassword,
    required this.confirmPassword,
  });

  @override
  List<Object> get props => [token, newPassword, confirmPassword];

  @override
  String toString() {
    // Por seguridad, no mostrar token ni contraseñas
    return 'AuthPasswordResetWithTokenRequested(hasToken: ${token.isNotEmpty})';
  }
}

// ========== EVENTOS DE GESTIÓN DE SESIÓN ==========

/// Evento para refrescar token
class AuthTokenRefreshRequested extends AuthEvent {
  const AuthTokenRefreshRequested();

  @override
  String toString() => 'AuthTokenRefreshRequested()';
}

/// Evento para limpiar datos de sesión
class AuthSessionClearRequested extends AuthEvent {
  const AuthSessionClearRequested();

  @override
  String toString() => 'AuthSessionClearRequested()';
}

/// Evento para verificar si está autenticado
class AuthAuthenticationStatusRequested extends AuthEvent {
  const AuthAuthenticationStatusRequested();

  @override
  String toString() => 'AuthAuthenticationStatusRequested()';
}

// ========== EVENTOS DE VALIDACIÓN ==========

/// Evento para validar email en tiempo real
/// Útil para validaciones en el formulario de registro
class AuthEmailValidationRequested extends AuthEvent {
  final String email;

  const AuthEmailValidationRequested({required this.email});

  @override
  List<Object> get props => [email];

  @override
  String toString() {
    return 'AuthEmailValidationRequested(email: $email)';
  }
}

/// Evento para validar contraseña en tiempo real
class AuthPasswordValidationRequested extends AuthEvent {
  final String password;

  const AuthPasswordValidationRequested({required this.password});

  @override
  List<Object> get props => [password];

  @override
  String toString() {
    return 'AuthPasswordValidationRequested(hasPassword: ${password.isNotEmpty})';
  }
}

/// Evento para validar confirmación de contraseña
class AuthConfirmPasswordValidationRequested extends AuthEvent {
  final String password;
  final String confirmPassword;

  const AuthConfirmPasswordValidationRequested({
    required this.password,
    required this.confirmPassword,
  });

  @override
  List<Object> get props => [password, confirmPassword];

  @override
  String toString() {
    return 'AuthConfirmPasswordValidationRequested(passwordsMatch: ${password == confirmPassword})';
  }
}

/// Evento para validar nombre completo
class AuthFullNameValidationRequested extends AuthEvent {
  final String fullName;

  const AuthFullNameValidationRequested({required this.fullName});

  @override
  List<Object> get props => [fullName];

  @override
  String toString() {
    return 'AuthFullNameValidationRequested(fullName: $fullName)';
  }
}

// ========== EVENTOS DE ESTADO ==========

/// Evento para resetear el estado del bloc
class AuthStateResetRequested extends AuthEvent {
  const AuthStateResetRequested();

  @override
  String toString() => 'AuthStateResetRequested()';
}

/// Evento para actualizar datos del usuario
class AuthUserDataUpdateRequested extends AuthEvent {
  final String userId;

  const AuthUserDataUpdateRequested({required this.userId});

  @override
  List<Object> get props => [userId];

  @override
  String toString() {
    return 'AuthUserDataUpdateRequested(userId: $userId)';
  }
}

/// Evento para verificar disponibilidad de email
/// Útil para mostrar feedback en tiempo real durante el registro
class AuthEmailAvailabilityCheckRequested extends AuthEvent {
  final String email;

  const AuthEmailAvailabilityCheckRequested({required this.email});

  @override
  List<Object> get props => [email];

  @override
  String toString() {
    return 'AuthEmailAvailabilityCheckRequested(email: $email)';
  }
}