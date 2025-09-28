import 'package:flutter/services.dart';

class AppFormatters {
  // Formateador para email (convertir a minúsculas)
  static final emailFormatter = FilteringTextInputFormatter.allow(
    RegExp(r'[a-zA-Z0-9@._-]'),
  );

  // Formateador para nombres (solo letras y espacios)
  static final nameFormatter = FilteringTextInputFormatter.allow(
    RegExp(r'[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ\s]'),
  );

  // Formateador para contraseñas (excluir espacios)
  static final passwordFormatter = FilteringTextInputFormatter.deny(
    RegExp(r'\s'),
  );

  // Formateador que limita la longitud
  static LengthLimitingTextInputFormatter lengthLimiter(int maxLength) {
    return LengthLimitingTextInputFormatter(maxLength);
  }

  // Formateador personalizado para email
  static TextInputFormatter emailInputFormatter() {
    return TextInputFormatter.withFunction((oldValue, newValue) {
      // Convertir a minúsculas automáticamente
      final newText = newValue.text.toLowerCase();
      return newValue.copyWith(text: newText);
    });
  }

  // Formateador para nombres propios
  static TextInputFormatter nameInputFormatter() {
    return TextInputFormatter.withFunction((oldValue, newValue) {
      // Capitalizar primera letra de cada palabra
      final words = newValue.text.split(' ');
      final capitalizedWords = words.map((word) {
        if (word.isEmpty) return word;
        return word[0].toUpperCase() + word.substring(1).toLowerCase();
      });

      final newText = capitalizedWords.join(' ');
      return newValue.copyWith(text: newText);
    });
  }

  // Lista de formateadores comunes para email
  static List<TextInputFormatter> get emailFormatters => [
    emailFormatter,
    emailInputFormatter(),
    lengthLimiter(254), // RFC 5321 limit
  ];

  // Lista de formateadores comunes para nombres
  static List<TextInputFormatter> get nameFormatters => [
    nameFormatter,
    nameInputFormatter(),
    lengthLimiter(100),
  ];

  // Lista de formateadores comunes para contraseñas
  static List<TextInputFormatter> get passwordFormatters => [
    passwordFormatter,
    lengthLimiter(128),
  ];
}