import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/auth_token.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/confirm_email.dart';
import '../../domain/usecases/register.dart';
import '../../domain/usecases/resend_confirmation_email.dart';
import 'auth_event.dart';
import 'auth_state.dart';

/// Bloc para manejar toda la lógica de autenticación
/// Implementa los flujos completos de HU-001, HU-002, HU-003 y HU-004
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  // Use cases para HU-001: Registro
  final Register _register;
  final ConfirmEmail _confirmEmail;
  final ResendConfirmationEmail _resendConfirmationEmail;

  // TODO: Agregar use cases para login, logout y password reset cuando se implementen
  // final Login _login;
  // final Logout _logout;
  // final RequestPasswordReset _requestPasswordReset;
  // final ResetPassword _resetPassword;
  // final VerifyToken _verifyToken;
  // final GetCurrentUser _getCurrentUser;

  AuthBloc({
    required Register register,
    required ConfirmEmail confirmEmail,
    required ResendConfirmationEmail resendConfirmationEmail,
    // TODO: Agregar parámetros para otros use cases
  })  : _register = register,
        _confirmEmail = confirmEmail,
        _resendConfirmationEmail = resendConfirmationEmail,
        super(const AuthInitial()) {
    // Registrar handlers para eventos de HU-001: Registro
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthEmailConfirmationRequested>(_onEmailConfirmationRequested);
    on<AuthResendConfirmationRequested>(_onResendConfirmationRequested);

    // TODO: Registrar handlers para otros eventos cuando se implementen los use cases
    // on<AuthLoginRequested>(_onLoginRequested);
    // on<AuthLogoutRequested>(_onLogoutRequested);
    // on<AuthPasswordResetRequested>(_onPasswordResetRequested);
    // on<AuthPasswordResetWithTokenRequested>(_onPasswordResetWithTokenRequested);
    // on<AuthTokenVerificationRequested>(_onTokenVerificationRequested);
    // on<AuthCurrentUserRequested>(_onCurrentUserRequested);

    // Eventos de validación
    on<AuthEmailValidationRequested>(_onEmailValidationRequested);
    on<AuthPasswordValidationRequested>(_onPasswordValidationRequested);
    on<AuthConfirmPasswordValidationRequested>(_onConfirmPasswordValidationRequested);
    on<AuthFullNameValidationRequested>(_onFullNameValidationRequested);

    // Eventos de gestión de estado
    on<AuthStateResetRequested>(_onStateResetRequested);
    // on<AuthEmailAvailabilityCheckRequested>(_onEmailAvailabilityCheckRequested);
  }

  // ========== HANDLERS PARA HU-001: REGISTRO ==========

  /// Maneja el evento de registro de usuario
  /// Implementa CA-001, CA-002, CA-003, CA-004 de HU-001
  Future<void> _onRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthRegisterLoading());

      // Validar que las contraseñas coincidan antes de proceder
      if (event.password != event.confirmPassword) {
        emit(const AuthRegistrationError(
          message: 'Las contraseñas no coinciden',
          fieldErrors: {'confirmPassword': 'Las contraseñas no coinciden'},
        ));
        return;
      }

      // Ejecutar use case de registro
      final result = await _register(RegisterParams(
        email: event.email,
        password: event.password,
        nombreCompleto: event.nombreCompleto,
      ));

      result.fold(
        (failure) {
          // Mapear diferentes tipos de failure a estados específicos
          switch (failure.runtimeType.toString()) {
            case 'ValidationFailure':
              emit(AuthRegistrationError(
                message: failure.message,
                fieldErrors: failure is ValidationFailure ? failure.fieldErrors : null,
              ));
              break;
            case 'AuthFailure':
              if (failure.message.contains('email ya está registrado')) {
                emit(const AuthRegistrationError(
                  message: 'Este email ya está registrado',
                  fieldErrors: {'email': 'Este email ya está registrado'},
                ));
              } else {
                emit(AuthRegistrationError(message: failure.message));
              }
              break;
            case 'ConnectionFailure':
              emit(const AuthConnectionError());
              break;
            default:
              emit(AuthRegistrationError(message: failure.message));
          }
        },
        (user) {
          // Registro exitoso - usuario necesita confirmar email
          emit(AuthRegistrationSuccess(
            email: user.email,
            message: 'Registro exitoso. Revisa tu email para confirmar tu cuenta',
          ));
        },
      );
    } catch (e) {
      emit(AuthRegistrationError(
        message: 'Error inesperado durante el registro: ${e.toString()}',
      ));
    }
  }

  /// Maneja el evento de confirmación de email
  /// Implementa CA-005, CA-006 de HU-001
  Future<void> _onEmailConfirmationRequested(
    AuthEmailConfirmationRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthEmailConfirmationLoading());

      // Ejecutar use case de confirmación de email
      final result = await _confirmEmail(ConfirmEmailParams(token: event.token));

      result.fold(
        (failure) {
          // Mapear diferentes tipos de failure
          switch (failure.runtimeType.toString()) {
            case 'AuthFailure':
              if (failure.message.contains('inválido') || failure.message.contains('expirado')) {
                emit(const AuthEmailConfirmationError(
                  message: 'Enlace de confirmación inválido o expirado',
                  code: 'INVALID_TOKEN',
                ));
              } else if (failure.message.contains('ya confirmado')) {
                emit(const AuthEmailConfirmationError(
                  message: 'Este email ya fue confirmado anteriormente',
                  code: 'ALREADY_CONFIRMED',
                ));
              } else {
                emit(AuthEmailConfirmationError(message: failure.message));
              }
              break;
            case 'ConnectionFailure':
              emit(const AuthConnectionError());
              break;
            default:
              emit(AuthEmailConfirmationError(message: failure.message));
          }
        },
        (user) {
          // Email confirmado exitosamente
          // Verificar si el usuario necesita aprobación del administrador
          if (user.isWaitingApproval) {
            emit(AuthAwaitingApproval(
              user: user,
              message: 'Email confirmado exitosamente. Tu cuenta está esperando aprobación del administrador',
            ));
          } else if (user.canLogin) {
            // Si ya puede hacer login, ir a estado autenticado
            emit(AuthAuthenticated(
              user: user,
              successMessage: 'Email confirmado exitosamente',
            ));
          } else {
            // Estado genérico de confirmación exitosa
            emit(const AuthEmailConfirmed());
          }
        },
      );
    } catch (e) {
      emit(AuthEmailConfirmationError(
        message: 'Error inesperado durante la confirmación: ${e.toString()}',
      ));
    }
  }

  /// Maneja el evento de reenvío de confirmación de email
  /// Implementa CA-007 de HU-001
  Future<void> _onResendConfirmationRequested(
    AuthResendConfirmationRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthResendConfirmationLoading());

      // Ejecutar use case de reenvío de confirmación
      final result = await _resendConfirmationEmail(
        ResendConfirmationEmailParams(email: event.email),
      );

      result.fold(
        (failure) {
          // Mapear diferentes tipos de failure
          switch (failure.runtimeType.toString()) {
            case 'AuthFailure':
              if (failure.message.contains('no se encontró')) {
                emit(const AuthResendConfirmationError(
                  message: 'No se encontró una cuenta con este email',
                  code: 'EMAIL_NOT_FOUND',
                ));
              } else if (failure.message.contains('ya confirmado')) {
                emit(const AuthResendConfirmationError(
                  message: 'Este email ya fue confirmado',
                  code: 'ALREADY_CONFIRMED',
                ));
              } else if (failure.message.contains('demasiados')) {
                emit(const AuthResendConfirmationError(
                  message: 'Demasiados reenvíos. Intenta nuevamente en unos minutos',
                  code: 'TOO_MANY_REQUESTS',
                ));
              } else {
                emit(AuthResendConfirmationError(message: failure.message));
              }
              break;
            case 'ConnectionFailure':
              emit(const AuthConnectionError());
              break;
            default:
              emit(AuthResendConfirmationError(message: failure.message));
          }
        },
        (_) {
          // Reenvío exitoso
          emit(AuthConfirmationResent(
            email: event.email,
            message: 'Email de confirmación reenviado',
          ));
        },
      );
    } catch (e) {
      emit(AuthResendConfirmationError(
        message: 'Error inesperado durante el reenvío: ${e.toString()}',
      ));
    }
  }

  // ========== HANDLERS PARA VALIDACIONES EN TIEMPO REAL ==========

  /// Valida email en tiempo real
  /// Implementa CA-002 de HU-001
  void _onEmailValidationRequested(
    AuthEmailValidationRequested event,
    Emitter<AuthState> emit,
  ) {
    final currentState = state;
    Map<String, String?> fieldErrors = {};
    Map<String, bool> fieldValidations = {};

    // Preservar errores y validaciones existentes si es un estado de validación
    if (currentState is AuthFieldValidation) {
      fieldErrors = Map.from(currentState.fieldErrors);
      fieldValidations = Map.from(currentState.fieldValidations);
    }

    // Validar email
    String? emailError;
    if (event.email.isEmpty) {
      emailError = 'Email es requerido';
    } else if (!_isValidEmail(event.email)) {
      emailError = 'Formato de email inválido';
    }

    // Actualizar estado de validación
    fieldErrors['email'] = emailError;
    fieldValidations['email'] = emailError == null;

    emit(AuthFieldValidation(
      fieldErrors: fieldErrors,
      fieldValidations: fieldValidations,
    ));
  }

  /// Valida contraseña en tiempo real
  /// Implementa CA-002 de HU-001
  void _onPasswordValidationRequested(
    AuthPasswordValidationRequested event,
    Emitter<AuthState> emit,
  ) {
    final currentState = state;
    Map<String, String?> fieldErrors = {};
    Map<String, bool> fieldValidations = {};

    // Preservar errores y validaciones existentes
    if (currentState is AuthFieldValidation) {
      fieldErrors = Map.from(currentState.fieldErrors);
      fieldValidations = Map.from(currentState.fieldValidations);
    }

    // Validar contraseña
    String? passwordError;
    if (event.password.isEmpty) {
      passwordError = 'Contraseña es requerida';
    } else if (event.password.length < 8) {
      passwordError = 'Contraseña debe tener al menos 8 caracteres';
    }

    // Actualizar estado de validación
    fieldErrors['password'] = passwordError;
    fieldValidations['password'] = passwordError == null;

    emit(AuthFieldValidation(
      fieldErrors: fieldErrors,
      fieldValidations: fieldValidations,
    ));
  }

  /// Valida confirmación de contraseña en tiempo real
  /// Implementa CA-002 de HU-001
  void _onConfirmPasswordValidationRequested(
    AuthConfirmPasswordValidationRequested event,
    Emitter<AuthState> emit,
  ) {
    final currentState = state;
    Map<String, String?> fieldErrors = {};
    Map<String, bool> fieldValidations = {};

    // Preservar errores y validaciones existentes
    if (currentState is AuthFieldValidation) {
      fieldErrors = Map.from(currentState.fieldErrors);
      fieldValidations = Map.from(currentState.fieldValidations);
    }

    // Validar confirmación de contraseña
    String? confirmPasswordError;
    if (event.confirmPassword.isEmpty) {
      confirmPasswordError = 'Confirmar contraseña es requerido';
    } else if (event.confirmPassword != event.password) {
      confirmPasswordError = 'Las contraseñas no coinciden';
    }

    // Actualizar estado de validación
    fieldErrors['confirmPassword'] = confirmPasswordError;
    fieldValidations['confirmPassword'] = confirmPasswordError == null;

    emit(AuthFieldValidation(
      fieldErrors: fieldErrors,
      fieldValidations: fieldValidations,
    ));
  }

  /// Valida nombre completo en tiempo real
  /// Implementa CA-002 de HU-001
  void _onFullNameValidationRequested(
    AuthFullNameValidationRequested event,
    Emitter<AuthState> emit,
  ) {
    final currentState = state;
    Map<String, String?> fieldErrors = {};
    Map<String, bool> fieldValidations = {};

    // Preservar errores y validaciones existentes
    if (currentState is AuthFieldValidation) {
      fieldErrors = Map.from(currentState.fieldErrors);
      fieldValidations = Map.from(currentState.fieldValidations);
    }

    // Validar nombre completo
    String? fullNameError;
    if (event.fullName.isEmpty) {
      fullNameError = 'Nombre completo es requerido';
    } else if (event.fullName.trim().length < 2) {
      fullNameError = 'Nombre completo debe tener al menos 2 caracteres';
    } else if (!event.fullName.trim().contains(' ')) {
      fullNameError = 'Ingresa nombre y apellido';
    } else if (!_isValidName(event.fullName)) {
      fullNameError = 'Nombre completo solo puede contener letras';
    }

    // Actualizar estado de validación
    fieldErrors['fullName'] = fullNameError;
    fieldValidations['fullName'] = fullNameError == null;

    emit(AuthFieldValidation(
      fieldErrors: fieldErrors,
      fieldValidations: fieldValidations,
    ));
  }

  // ========== HANDLERS DE GESTIÓN DE ESTADO ==========

  /// Resetea el estado del bloc
  void _onStateResetRequested(
    AuthStateResetRequested event,
    Emitter<AuthState> emit,
  ) {
    emit(const AuthInitial());
  }

  // ========== MÉTODOS DE UTILIDAD ==========

  /// Valida formato de email
  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email.trim());
  }

  /// Valida formato de nombre
  bool _isValidName(String name) {
    final nameRegex = RegExp(r'^[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ\s]+$');
    return nameRegex.hasMatch(name.trim());
  }

  /// Obtiene el estado de validación actual o crea uno nuevo
  AuthFieldValidation _getCurrentValidationState() {
    final currentState = state;
    if (currentState is AuthFieldValidation) {
      return currentState;
    }
    return const AuthFieldValidation();
  }

  // ========== MÉTODOS PÚBLICOS DE UTILIDAD ==========

  /// Verifica si todos los campos del formulario de registro son válidos
  bool get isRegistrationFormValid {
    final currentState = state;
    if (currentState is AuthFieldValidation) {
      return currentState.isFieldValid('email') &&
             currentState.isFieldValid('password') &&
             currentState.isFieldValid('confirmPassword') &&
             currentState.isFieldValid('fullName');
    }
    return false;
  }

  /// Obtiene todos los errores de validación actuales
  Map<String, String?> get currentFieldErrors {
    final currentState = state;
    if (currentState is AuthFieldValidation) {
      return currentState.fieldErrors;
    }
    return {};
  }

  /// Verifica si un campo específico es válido
  bool isFieldValid(String field) {
    final currentState = state;
    if (currentState is AuthFieldValidation) {
      return currentState.isFieldValid(field);
    }
    return false;
  }

  /// Obtiene el error de un campo específico
  String? getFieldError(String field) {
    final currentState = state;
    if (currentState is AuthFieldValidation) {
      return currentState.getFieldError(field);
    }
    return null;
  }

  /// Obtiene la sesión actual del usuario autenticado
  AuthSession? get currentSession {
    final currentState = state;
    if (currentState is AuthAuthenticated) {
      // TODO: Implementar AuthSession cuando se complete el sistema de login
      // Por ahora retornamos null ya que solo tenemos registro implementado
      return null;
    }
    return null;
  }
}
