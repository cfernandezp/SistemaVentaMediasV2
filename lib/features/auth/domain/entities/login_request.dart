import 'package:equatable/equatable.dart';

/// Entidad para representar la solicitud de login según CA-001
class LoginRequest extends Equatable {
  const LoginRequest({
    required this.email,
    required this.password,
    required this.rememberMe,
  });

  final String email;
  final String password;
  final bool rememberMe;

  @override
  List<Object> get props => [email, password, rememberMe];

  /// Valida los datos del login request según CA-002
  LoginValidationResult validate() {
    final List<String> errors = [];

    // Validar email requerido
    if (email.trim().isEmpty) {
      errors.add('Email es requerido');
    } else if (!_isValidEmail(email)) {
      errors.add('Formato de email inválido');
    }

    // Validar contraseña requerida
    if (password.isEmpty) {
      errors.add('Contraseña es requerida');
    }

    return LoginValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
    );
  }

  /// Valida formato de email con regex
  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email.trim());
  }

  /// Convierte a Map para envío a API
  Map<String, dynamic> toJson() {
    return {
      'email': email.trim().toLowerCase(),
      'password': password,
      'rememberMe': rememberMe,
    };
  }

  LoginRequest copyWith({
    String? email,
    String? password,
    bool? rememberMe,
  }) {
    return LoginRequest(
      email: email ?? this.email,
      password: password ?? this.password,
      rememberMe: rememberMe ?? this.rememberMe,
    );
  }

  @override
  String toString() {
    return 'LoginRequest(email: $email, rememberMe: $rememberMe)';
  }
}

/// Resultado de validación del login
class LoginValidationResult extends Equatable {
  const LoginValidationResult({
    required this.isValid,
    required this.errors,
  });

  final bool isValid;
  final List<String> errors;

  /// Primer error para mostrar en UI
  String? get firstError => errors.isNotEmpty ? errors.first : null;

  @override
  List<Object> get props => [isValid, errors];
}