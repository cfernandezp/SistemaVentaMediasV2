import 'package:flutter/material.dart';
import 'design_tokens.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      colorScheme: DesignTokens.colorScheme,
      fontFamily: DesignTokens.fontFamily,
      useMaterial3: true,

      // AppBar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: DesignTokens.colorScheme.surface,
        foregroundColor: DesignTokens.colorScheme.onSurface,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: DesignTokens.fontSizes.large,
          fontWeight: DesignTokens.fontWeights.semiBold,
          color: DesignTokens.colorScheme.onSurface,
        ),
      ),

      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: DesignTokens.colorScheme.surfaceContainerHighest.withOpacity(0.3),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.borderRadius.medium),
          borderSide: BorderSide(
            color: DesignTokens.colorScheme.outline,
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.borderRadius.medium),
          borderSide: BorderSide(
            color: DesignTokens.colorScheme.outline,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.borderRadius.medium),
          borderSide: BorderSide(
            color: DesignTokens.colorScheme.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.borderRadius.medium),
          borderSide: BorderSide(
            color: DesignTokens.colorScheme.error,
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.borderRadius.medium),
          borderSide: BorderSide(
            color: DesignTokens.colorScheme.error,
            width: 2,
          ),
        ),
        contentPadding: EdgeInsets.all(DesignTokens.spacing.medium),
        labelStyle: TextStyle(
          fontSize: DesignTokens.fontSizes.medium,
          color: DesignTokens.colorScheme.onSurfaceVariant,
        ),
        errorStyle: TextStyle(
          fontSize: DesignTokens.fontSizes.small,
          color: DesignTokens.colorScheme.error,
        ),
      ),

      // Button Themes
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: DesignTokens.colorScheme.primary,
          foregroundColor: DesignTokens.colorScheme.onPrimary,
          padding: EdgeInsets.symmetric(
            horizontal: DesignTokens.spacing.large,
            vertical: DesignTokens.spacing.medium,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignTokens.borderRadius.medium),
          ),
          textStyle: TextStyle(
            fontSize: DesignTokens.fontSizes.medium,
            fontWeight: DesignTokens.fontWeights.semiBold,
          ),
          minimumSize: const Size(double.infinity, 56),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: DesignTokens.colorScheme.primary,
          textStyle: TextStyle(
            fontSize: DesignTokens.fontSizes.medium,
            fontWeight: DesignTokens.fontWeights.medium,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: DesignTokens.colorScheme.primary,
          side: BorderSide(color: DesignTokens.colorScheme.primary),
          padding: EdgeInsets.symmetric(
            horizontal: DesignTokens.spacing.large,
            vertical: DesignTokens.spacing.medium,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignTokens.borderRadius.medium),
          ),
          textStyle: TextStyle(
            fontSize: DesignTokens.fontSizes.medium,
            fontWeight: DesignTokens.fontWeights.semiBold,
          ),
          minimumSize: const Size(double.infinity, 56),
        ),
      ),

      // Card Theme
      cardTheme: CardTheme(
        color: DesignTokens.colorScheme.surface,
        elevation: 2,
        shadowColor: DesignTokens.colorScheme.shadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.borderRadius.large),
        ),
        margin: EdgeInsets.all(DesignTokens.spacing.medium),
      ),

      // Scaffold Theme
      scaffoldBackgroundColor: DesignTokens.colorScheme.background,

      // Progress Indicator Theme
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: DesignTokens.colorScheme.primary,
      ),

      // Snackbar Theme
      snackBarTheme: SnackBarThemeData(
        backgroundColor: DesignTokens.colorScheme.inverseSurface,
        contentTextStyle: TextStyle(
          color: DesignTokens.colorScheme.onInverseSurface,
          fontSize: DesignTokens.fontSizes.medium,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.borderRadius.medium),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Estilos de texto personalizados
  static TextStyle get headlineLarge => TextStyle(
    fontSize: DesignTokens.fontSizes.extraLarge,
    fontWeight: DesignTokens.fontWeights.bold,
    color: DesignTokens.colorScheme.onSurface,
  );

  static TextStyle get headlineMedium => TextStyle(
    fontSize: DesignTokens.fontSizes.large,
    fontWeight: DesignTokens.fontWeights.semiBold,
    color: DesignTokens.colorScheme.onSurface,
  );

  static TextStyle get bodyLarge => TextStyle(
    fontSize: DesignTokens.fontSizes.medium,
    fontWeight: DesignTokens.fontWeights.regular,
    color: DesignTokens.colorScheme.onSurface,
  );

  static TextStyle get bodyMedium => TextStyle(
    fontSize: DesignTokens.fontSizes.small,
    fontWeight: DesignTokens.fontWeights.regular,
    color: DesignTokens.colorScheme.onSurfaceVariant,
  );

  static TextStyle get labelLarge => TextStyle(
    fontSize: DesignTokens.fontSizes.medium,
    fontWeight: DesignTokens.fontWeights.medium,
    color: DesignTokens.colorScheme.onSurface,
  );

  static TextStyle get errorText => TextStyle(
    fontSize: DesignTokens.fontSizes.small,
    fontWeight: DesignTokens.fontWeights.regular,
    color: DesignTokens.colorScheme.error,
  );
}