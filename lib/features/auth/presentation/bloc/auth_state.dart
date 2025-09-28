import 'package:equatable/equatable.dart';

import '../../domain/entities/user.dart';

/// Estados de autenticación para el AuthBloc
/// Representan los diferentes estados en los que puede estar el sistema de autenticación
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

// ========== ESTADOS INICIALES ==========

/// Estado inicial del bloc de autenticación
class AuthInitial extends AuthState {
  const AuthInitial();

  @override
  String toString() => 'AuthInitial()';
}

/// Estado cuando se está verificando si hay una sesión existente
class AuthCheckingSession extends AuthState {
  const AuthCheckingSession();

  @override
  String toString() => 'AuthCheckingSession()';
}

// ========== ESTADOS DE CARGA ==========

/// Estado de carga para operaciones de autenticación
class AuthLoading extends AuthState {
  final String? operation;
  final double? progress;

  const AuthLoading({this.operation, this.progress});

  @override
  List<Object?> get props => [operation, progress];

  @override
  String toString() {
    return 'AuthLoading(operation: $operation, progress: $progress)';
  }
}

/// Estados específicos de carga para diferentes operaciones
class AuthRegisterLoading extends AuthLoading {
  const AuthRegisterLoading() : super(operation: 'Registrando usuario...');
}

class AuthLoginLoading extends AuthLoading {
  const AuthLoginLoading() : super(operation: 'Iniciando sesión...');
}

class AuthEmailConfirmationLoading extends AuthLoading {
  const AuthEmailConfirmationLoading() : super(operation: 'Confirmando email...');
}

class AuthResendConfirmationLoading extends AuthLoading {
  const AuthResendConfirmationLoading() : super(operation: 'Reenviando confirmación...');
}

class AuthPasswordResetLoading extends AuthLoading {
  const AuthPasswordResetLoading() : super(operation: 'Enviando enlace de recuperación...');
}

class AuthLogoutLoading extends AuthLoading {
  const AuthLogoutLoading() : super(operation: 'Cerrando sesión...');
}

// ========== ESTADOS DE ÉXITO ==========

/// Estado cuando el usuario está autenticado exitosamente
class AuthAuthenticated extends AuthState {
  final User user;
  final String? successMessage;

  const AuthAuthenticated({
    required this.user,
    this.successMessage,
  });

  @override
  List<Object?> get props => [user, successMessage];

  @override
  String toString() {
    return 'AuthAuthenticated(user: ${user.email}, message: $successMessage)';
  }
}

/// Estado cuando el usuario no está autenticado
class AuthUnauthenticated extends AuthState {
  final String? reason;

  const AuthUnauthenticated({this.reason});

  @override
  List<Object?> get props => [reason];

  @override
  String toString() {
    return 'AuthUnauthenticated(reason: $reason)';
  }
}

/// Estado cuando el registro fue exitoso pero necesita confirmación de email
/// Implementa CA-003 de HU-001
class AuthRegistrationSuccess extends AuthState {
  final String email;
  final String message;

  const AuthRegistrationSuccess({
    required this.email,
    this.message = 'Registro exitoso. Revisa tu email para confirmar tu cuenta',
  });

  @override
  List<Object> get props => [email, message];

  @override
  String toString() {
    return 'AuthRegistrationSuccess(email: $email, message: $message)';
  }
}

/// Estado cuando el email fue confirmado exitosamente
/// Implementa CA-005 de HU-001
class AuthEmailConfirmed extends AuthState {
  final String message;
  final bool needsApproval;

  const AuthEmailConfirmed({
    this.message = 'Email confirmado exitosamente',
    this.needsApproval = true,
  });

  @override
  List<Object> get props => [message, needsApproval];

  @override
  String toString() {
    return 'AuthEmailConfirmed(message: $message, needsApproval: $needsApproval)';
  }
}

/// Estado cuando el email de confirmación fue reenviado
/// Implementa CA-007 de HU-001
class AuthConfirmationResent extends AuthState {
  final String email;
  final String message;

  const AuthConfirmationResent({
    required this.email,
    this.message = 'Email de confirmación reenviado',
  });

  @override
  List<Object> get props => [email, message];

  @override
  String toString() {
    return 'AuthConfirmationResent(email: $email, message: $message)';
  }
}

/// Estado cuando se envió el enlace de recuperación de contraseña
class AuthPasswordResetSent extends AuthState {
  final String email;
  final String message;

  const AuthPasswordResetSent({
    required this.email,
    this.message = 'Enlace de recuperación enviado a tu email',
  });

  @override
  List<Object> get props => [email, message];

  @override
  String toString() {
    return 'AuthPasswordResetSent(email: $email, message: $message)';
  }
}

/// Estado cuando la contraseña fue restablecida exitosamente
class AuthPasswordResetSuccess extends AuthState {
  final String message;

  const AuthPasswordResetSuccess({
    this.message = 'Contraseña restablecida exitosamente',
  });

  @override
  List<Object> get props => [message];

  @override
  String toString() {
    return 'AuthPasswordResetSuccess(message: $message)';
  }
}

/// Estado cuando el logout fue exitoso
class AuthLogoutSuccess extends AuthState {
  final String message;

  const AuthLogoutSuccess({
    this.message = 'Sesión cerrada exitosamente',
  });

  @override
  List<Object> get props => [message];

  @override
  String toString() {
    return 'AuthLogoutSuccess(message: $message)';
  }
}

// ========== ESTADOS DE ERROR ==========

/// Estado de error general de autenticación
class AuthError extends AuthState {
  final String message;
  final String? code;
  final Map<String, String>? fieldErrors;
  final bool isRetryable;

  const AuthError({
    required this.message,
    this.code,
    this.fieldErrors,
    this.isRetryable = true,
  });

  @override
  List<Object?> get props => [message, code, fieldErrors, isRetryable];

  @override
  String toString() {
    return 'AuthError(message: $message, code: $code, fieldErrors: $fieldErrors, isRetryable: $isRetryable)';
  }
}

/// Estados específicos de error para diferentes operaciones

/// Error durante el registro
/// Implementa CA-004 de HU-001
class AuthRegistrationError extends AuthError {
  const AuthRegistrationError({
    required super.message,
    super.code,
    super.fieldErrors,
    super.isRetryable = true,
  });
}

/// Error durante el login
/// Implementa casos de error de HU-002
class AuthLoginError extends AuthError {
  const AuthLoginError({
    required super.message,
    super.code,
    super.isRetryable = true,
  });
}

/// Error durante la confirmación de email
/// Implementa CA-006 de HU-001
class AuthEmailConfirmationError extends AuthError {
  const AuthEmailConfirmationError({
    required super.message,
    super.code,
    super.isRetryable = true,
  });
}

/// Error durante el reenvío de confirmación
class AuthResendConfirmationError extends AuthError {
  const AuthResendConfirmationError({
    required super.message,
    super.code,
    super.isRetryable = true,
  });
}

/// Error durante la recuperación de contraseña
class AuthPasswordResetError extends AuthError {
  const AuthPasswordResetError({
    required super.message,
    super.code,
    super.isRetryable = true,
  });
}

/// Error de conexión
class AuthConnectionError extends AuthError {
  const AuthConnectionError({
    super.message = 'No hay conexión a internet. Verifica tu conectividad e intenta nuevamente.',
    super.isRetryable = true,
  });
}

/// Error de token expirado
class AuthTokenExpiredError extends AuthError {
  const AuthTokenExpiredError({
    super.message = 'Tu sesión ha expirado. Por favor, inicia sesión nuevamente.',
    super.isRetryable = false,
  });
}

/// Error de validación de campos
class AuthValidationError extends AuthError {
  const AuthValidationError({
    required super.message,
    super.fieldErrors,
    super.isRetryable = false,
  });
}

// ========== ESTADOS DE VALIDACIÓN ==========

/// Estado para validaciones en tiempo real
class AuthFieldValidation extends AuthState {
  final Map<String, String?> fieldErrors;
  final Map<String, bool> fieldValidations;

  const AuthFieldValidation({
    this.fieldErrors = const {},
    this.fieldValidations = const {},
  });

  @override
  List<Object> get props => [fieldErrors, fieldValidations];

  /// Verifica si un campo específico es válido
  bool isFieldValid(String field) {
    return fieldValidations[field] == true;
  }

  /// Obtiene el error de un campo específico
  String? getFieldError(String field) {
    return fieldErrors[field];
  }

  /// Verifica si todos los campos son válidos
  bool get isFormValid {
    return fieldValidations.values.every((isValid) => isValid == true) &&
           fieldErrors.values.every((error) => error == null);
  }

  /// Crea una copia con validaciones actualizadas
  AuthFieldValidation copyWith({
    Map<String, String?>? fieldErrors,
    Map<String, bool>? fieldValidations,
  }) {
    return AuthFieldValidation(
      fieldErrors: fieldErrors ?? this.fieldErrors,
      fieldValidations: fieldValidations ?? this.fieldValidations,
    );
  }

  @override
  String toString() {
    return 'AuthFieldValidation(fieldErrors: $fieldErrors, fieldValidations: $fieldValidations)';
  }
}

// ========== ESTADOS ESPECIALES ==========

/// Estado para verificación de disponibilidad de email
class AuthEmailAvailability extends AuthState {
  final String email;
  final bool isAvailable;
  final bool isChecking;

  const AuthEmailAvailability({
    required this.email,
    required this.isAvailable,
    this.isChecking = false,
  });

  @override
  List<Object> get props => [email, isAvailable, isChecking];

  @override
  String toString() {
    return 'AuthEmailAvailability(email: $email, isAvailable: $isAvailable, isChecking: $isChecking)';
  }
}

/// Estado cuando el usuario necesita aprobación del administrador
/// Implementa CA-008 de HU-001
class AuthAwaitingApproval extends AuthState {
  final String message;
  final User user;

  const AuthAwaitingApproval({
    required this.user,
    this.message = 'Tu cuenta está esperando aprobación del administrador',
  });

  @override
  List<Object> get props => [message, user];

  @override
  String toString() {
    return 'AuthAwaitingApproval(message: $message, user: ${user.email})';
  }
}

/// Estado cuando la cuenta del usuario fue rechazada
class AuthAccountRejected extends AuthState {
  final String message;
  final String? reason;

  const AuthAccountRejected({
    this.message = 'Tu cuenta ha sido rechazada. Contacta al administrador',
    this.reason,
  });

  @override
  List<Object?> get props => [message, reason];

  @override
  String toString() {
    return 'AuthAccountRejected(message: $message, reason: $reason)';
  }
}

/// Estado cuando la cuenta del usuario está suspendida
class AuthAccountSuspended extends AuthState {
  final String message;
  final String? reason;
  final DateTime? suspensionEnd;

  const AuthAccountSuspended({
    this.message = 'Tu cuenta está suspendida temporalmente',
    this.reason,
    this.suspensionEnd,
  });

  @override
  List<Object?> get props => [message, reason, suspensionEnd];

  @override
  String toString() {
    return 'AuthAccountSuspended(message: $message, reason: $reason, suspensionEnd: $suspensionEnd)';
  }
}