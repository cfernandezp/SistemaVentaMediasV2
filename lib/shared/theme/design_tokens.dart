import 'package:flutter/material.dart';

class DesignTokens {
  // Color Scheme basado en Material 3
  static const ColorScheme colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF6750A4),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFEADDFF),
    onPrimaryContainer: Color(0xFF21005D),
    secondary: Color(0xFF625B71),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFE8DEF8),
    onSecondaryContainer: Color(0xFF1D192B),
    tertiary: Color(0xFF7D5260),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFFD8E4),
    onTertiaryContainer: Color(0xFF31111D),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    background: Color(0xFFFFFBFE),
    onBackground: Color(0xFF1C1B1F),
    surface: Color(0xFFFFFBFE),
    onSurface: Color(0xFF1C1B1F),
    surfaceVariant: Color(0xFFE7E0EC),
    onSurfaceVariant: Color(0xFF49454F),
    outline: Color(0xFF79747E),
    outlineVariant: Color(0xFFCAC4D0),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF313033),
    onInverseSurface: Color(0xFFF4EFF4),
    inversePrimary: Color(0xFFD0BCFF),
    surfaceTint: Color(0xFF6750A4),
    surfaceContainer: Color(0xFFF3EDF7),
    surfaceContainerHigh: Color(0xFFECE6F0),
    surfaceContainerHighest: Color(0xFFE6E0E9),
    surfaceContainerLow: Color(0xFFF7F2FA),
    surfaceContainerLowest: Color(0xFFFFFFFF),
  );

  // Tipografía
  static const String fontFamily = 'Roboto';

  static const _FontSizes fontSizes = _FontSizes();
  static const _FontWeights fontWeights = _FontWeights();

  // Espaciado
  static const _Spacing spacing = _Spacing();

  // Border Radius
  static const _BorderRadius borderRadius = _BorderRadius();

  // Elevación
  static const _Elevation elevation = _Elevation();

  // Tamaños de iconos
  static const _IconSizes iconSizes = _IconSizes();

  // Duración de animaciones
  static const _AnimationDurations animationDurations = _AnimationDurations();
}

class _FontSizes {
  const _FontSizes();

  double get extraSmall => 10.0;
  double get small => 12.0;
  double get medium => 14.0;
  double get large => 16.0;
  double get extraLarge => 18.0;
  double get xxLarge => 20.0;
  double get xxxLarge => 24.0;
  double get huge => 32.0;
}

class _FontWeights {
  const _FontWeights();

  FontWeight get light => FontWeight.w300;
  FontWeight get regular => FontWeight.w400;
  FontWeight get medium => FontWeight.w500;
  FontWeight get semiBold => FontWeight.w600;
  FontWeight get bold => FontWeight.w700;
}

class _Spacing {
  const _Spacing();

  double get extraSmall => 4.0;
  double get small => 8.0;
  double get medium => 16.0;
  double get large => 24.0;
  double get extraLarge => 32.0;
  double get xxLarge => 48.0;
  double get xxxLarge => 64.0;
}

class _BorderRadius {
  const _BorderRadius();

  double get small => 4.0;
  double get medium => 8.0;
  double get large => 12.0;
  double get extraLarge => 16.0;
  double get xxLarge => 24.0;
  double get circular => 50.0;
}

class _Elevation {
  const _Elevation();

  double get level0 => 0.0;
  double get level1 => 1.0;
  double get level2 => 3.0;
  double get level3 => 6.0;
  double get level4 => 8.0;
  double get level5 => 12.0;
}

class _IconSizes {
  const _IconSizes();

  double get small => 16.0;
  double get medium => 24.0;
  double get large => 32.0;
  double get extraLarge => 48.0;
}

class _AnimationDurations {
  const _AnimationDurations();

  Duration get fast => const Duration(milliseconds: 150);
  Duration get medium => const Duration(milliseconds: 300);
  Duration get slow => const Duration(milliseconds: 500);
  Duration get extraSlow => const Duration(milliseconds: 1000);
}