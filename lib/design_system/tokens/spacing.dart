/// Design Tokens - Spacing
/// Sistema de espaciado 8px base para consistencia visual
library;

class DesignSpacing {
  // Sistema base de 8px
  static const double base = 8.0;

  // Espaciados estándar
  static const double xs = 4.0;      // 0.5 * base
  static const double sm = 8.0;      // 1 * base
  static const double md = 16.0;     // 2 * base
  static const double lg = 24.0;     // 3 * base
  static const double xl = 32.0;     // 4 * base
  static const double xxl = 48.0;    // 6 * base
  static const double xxxl = 64.0;   // 8 * base

  // Espaciados específicos para componentes
  static const double buttonPaddingSmall = 8.0;
  static const double buttonPaddingMedium = 16.0;
  static const double buttonPaddingLarge = 24.0;

  static const double inputPaddingHorizontal = 16.0;
  static const double inputPaddingVertical = 12.0;

  static const double cardPadding = 16.0;
  static const double cardMargin = 8.0;

  static const double pageMargin = 16.0;
  static const double sectionSpacing = 32.0;

  // Responsive breakpoints spacing
  static const double mobilePageMargin = 16.0;
  static const double tabletPageMargin = 24.0;
  static const double desktopPageMargin = 32.0;
}