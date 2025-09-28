import '../constants/app_constants.dart';

class Validators {
  // Validación de email
  static String? validateEmail(String? email) {
    if (email == null || email.isEmpty) {
      return 'Email es requerido';
    }

    // Regex para validar formato de email
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(email)) {
      return 'Formato de email inválido';
    }

    return null;
  }

  // Validación de contraseña
  static String? validatePassword(String? password) {
    if (password == null || password.isEmpty) {
      return 'Contraseña es requerida';
    }

    if (password.length < AppConstants.minPasswordLength) {
      return 'Contraseña debe tener al menos ${AppConstants.minPasswordLength} caracteres';
    }

    if (password.length > AppConstants.maxPasswordLength) {
      return 'Contraseña debe tener máximo ${AppConstants.maxPasswordLength} caracteres';
    }

    return null;
  }

  // Validación de confirmación de contraseña
  static String? validateConfirmPassword(String? confirmPassword, String? password) {
    if (confirmPassword == null || confirmPassword.isEmpty) {
      return 'Confirmar contraseña es requerido';
    }

    if (confirmPassword != password) {
      return 'Las contraseñas no coinciden';
    }

    return null;
  }

  // Validación de nombre completo
  static String? validateFullName(String? fullName) {
    if (fullName == null || fullName.isEmpty) {
      return 'Nombre completo es requerido';
    }

    if (fullName.trim().length < 2) {
      return 'Nombre completo debe tener al menos 2 caracteres';
    }

    if (fullName.length > AppConstants.maxNameLength) {
      return 'Nombre completo debe tener máximo ${AppConstants.maxNameLength} caracteres';
    }

    // Validar que contenga al menos un espacio (nombre y apellido)
    if (!fullName.trim().contains(' ')) {
      return 'Ingresa nombre y apellido';
    }

    // Validar que no contenga números o caracteres especiales
    final nameRegex = RegExp(r'^[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ\s]+$');
    if (!nameRegex.hasMatch(fullName)) {
      return 'Nombre completo solo puede contener letras';
    }

    return null;
  }

  // Validación de campo requerido genérico
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName es requerido';
    }
    return null;
  }

  // Validación de longitud mínima
  static String? validateMinLength(String? value, int minLength, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName es requerido';
    }

    if (value.length < minLength) {
      return '$fieldName debe tener al menos $minLength caracteres';
    }

    return null;
  }

  // Validación de longitud máxima
  static String? validateMaxLength(String? value, int maxLength, String fieldName) {
    if (value != null && value.length > maxLength) {
      return '$fieldName debe tener máximo $maxLength caracteres';
    }

    return null;
  }

  // Combinar múltiples validaciones
  static String? combineValidators(String? value, List<String? Function(String?)> validators) {
    for (final validator in validators) {
      final error = validator(value);
      if (error != null) {
        return error;
      }
    }
    return null;
  }

  // Validación de token de confirmación
  static String? validateConfirmationToken(String? token) {
    if (token == null || token.isEmpty) {
      return 'Token de confirmación es requerido';
    }

    // Validar formato UUID
    final uuidRegex = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );

    if (!uuidRegex.hasMatch(token)) {
      return 'Token de confirmación inválido';
    }

    return null;
  }

  // Limpiar y formatear nombres
  static String formatFullName(String fullName) {
    return fullName
        .trim()
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) => word.toLowerCase())
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  // Limpiar email
  static String formatEmail(String email) {
    return email.trim().toLowerCase();
  }
}