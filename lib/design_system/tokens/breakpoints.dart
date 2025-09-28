/// Design Tokens - Breakpoints
/// Sistema de breakpoints responsive para diferentes dispositivos
library;

class DesignBreakpoints {
  // Breakpoints estándar
  static const double mobile = 375;     // iPhone SE y arriba
  static const double mobileLarge = 425; // iPhone 12 Pro y arriba
  static const double tablet = 768;     // iPad portrait y arriba
  static const double desktop = 1024;   // iPad landscape y arriba
  static const double desktopLarge = 1440; // Laptops estándar
  static const double desktopXLarge = 1920; // Monitores HD

  // Helpers para determinar el tipo de dispositivo
  static bool isMobile(double width) => width < tablet;
  static bool isTablet(double width) => width >= tablet && width < desktop;
  static bool isDesktop(double width) => width >= desktop;

  // Container max widths para centrar contenido
  static const double maxWidthMobile = double.infinity;
  static const double maxWidthTablet = 768;
  static const double maxWidthDesktop = 1200;
  static const double maxWidthContent = 1400; // Para contenido muy ancho

  // Grid columns para responsive layout
  static const int gridColumnsMobile = 4;
  static const int gridColumnsTablet = 8;
  static const int gridColumnsDesktop = 12;

  // Responsive spacing multipliers
  static const double spacingMultiplierMobile = 1.0;
  static const double spacingMultiplierTablet = 1.25;
  static const double spacingMultiplierDesktop = 1.5;

  // Responsive font size multipliers
  static const double fontMultiplierMobile = 1.0;
  static const double fontMultiplierTablet = 1.0;
  static const double fontMultiplierDesktop = 1.0;

  // Responsive margins
  static double getHorizontalMargin(double screenWidth) {
    if (isMobile(screenWidth)) return 16.0;
    if (isTablet(screenWidth)) return 24.0;
    return 32.0; // Desktop
  }

  static double getVerticalMargin(double screenWidth) {
    if (isMobile(screenWidth)) return 16.0;
    if (isTablet(screenWidth)) return 24.0;
    return 32.0; // Desktop
  }

  // Form widths responsive
  static double getFormWidth(double screenWidth) {
    if (isMobile(screenWidth)) return screenWidth - 32; // Full width minus margins
    if (isTablet(screenWidth)) return 400;
    return 400; // Desktop form width
  }

  // Card widths responsive
  static double getCardWidth(double screenWidth) {
    if (isMobile(screenWidth)) return screenWidth - 32;
    if (isTablet(screenWidth)) return 320;
    return 320; // Desktop card width
  }

  // Grid responsive
  static int getGridColumns(double screenWidth) {
    if (isMobile(screenWidth)) return gridColumnsMobile;
    if (isTablet(screenWidth)) return gridColumnsTablet;
    return gridColumnsDesktop;
  }

  // Button sizes responsive
  static double getButtonHeight(double screenWidth) {
    if (isMobile(screenWidth)) return 48.0; // Más alto para touch
    return 44.0; // Desktop
  }

  static double getButtonMinWidth(double screenWidth) {
    if (isMobile(screenWidth)) return 120.0;
    return 100.0; // Desktop
  }
}