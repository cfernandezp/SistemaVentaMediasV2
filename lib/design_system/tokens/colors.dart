/// Design Tokens - Colors
/// Sistema de colores consistente para la aplicación de medias
library;

import 'package:flutter/material.dart';

class DesignColors {
  // Colores primarios del negocio de medias
  static const Color primary = Color(0xFF2E7D32);        // Verde medias
  static const Color primaryLight = Color(0xFF4CAF50);
  static const Color primaryDark = Color(0xFF1B5E20);

  // Colores secundarios
  static const Color secondary = Color(0xFF795548);       // Marrón tierra
  static const Color secondaryLight = Color(0xFF8D6E63);
  static const Color secondaryDark = Color(0xFF5D4037);

  // Colores semánticos
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  // Colores neutrales
  static const Color background = Color(0xFFFAFAFA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF5F5F5);
  static const Color outline = Color(0xFFE0E0E0);
  static const Color outlineVariant = Color(0xFFEEEEEE);

  // Texto
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textDisabled = Color(0xFFBDBDBD);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSurface = Color(0xFF212121);

  // Estados de input
  static const Color inputBackground = Color(0xFFFFFFFF);
  static const Color inputBorder = Color(0xFFE0E0E0);
  static const Color inputBorderFocus = Color(0xFF2E7D32);
  static const Color inputBorderError = Color(0xFFF44336);
  static const Color inputPlaceholder = Color(0xFF9E9E9E);

  // Estados de hover y pressed
  static const Color primaryHover = Color(0xFF388E3C);
  static const Color primaryPressed = Color(0xFF2E7D32);
  static const Color surfaceHover = Color(0xFFF5F5F5);

  // Shadows
  static const Color shadow = Color(0x1A000000);  // Black with 10% opacity
  static const Color shadowLight = Color(0x0D000000);  // Black with 5% opacity
}