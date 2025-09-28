/// Auth Layout Template
/// Template responsivo optimizado para páginas de autenticación
/// Cumple WCAG 2.1 AA y optimizado para HU-001
library;

import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/typography.dart';
import '../../tokens/spacing.dart';
import '../../tokens/breakpoints.dart';
import '../../tokens/shadows.dart';

/// Layout template para todas las páginas de autenticación
/// Proporciona estructura consistente y responsive
class AuthLayoutTemplate extends StatelessWidget {
  final Widget child;
  final String? title;
  final String? subtitle;
  final bool showHeader;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final bool isLoading;
  final Color? backgroundColor;
  final bool centerContent;
  final EdgeInsets? contentPadding;

  const AuthLayoutTemplate({
    Key? key,
    required this.child,
    this.title,
    this.subtitle,
    this.showHeader = true,
    this.showBackButton = false,
    this.onBackPressed,
    this.isLoading = false,
    this.backgroundColor,
    this.centerContent = true,
    this.contentPadding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor ?? DesignColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = MediaQuery.of(context).size.width;
          final screenHeight = MediaQuery.of(context).size.height;
          final isMobile = DesignBreakpoints.isMobile(screenWidth);
          final isTablet = DesignBreakpoints.isTablet(screenWidth);
          final isDesktop = DesignBreakpoints.isDesktop(screenWidth);

          return Stack(
            children: [
              _buildBackground(screenWidth, screenHeight),
              _buildContent(context, screenWidth, screenHeight, isMobile, isTablet, isDesktop),
              if (isLoading) _buildLoadingOverlay(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBackground(double screenWidth, double screenHeight) {
    if (DesignBreakpoints.isDesktop(screenWidth)) {
      return _buildDesktopBackground();
    }
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            DesignColors.background,
            DesignColors.surfaceVariant,
          ],
          stops: [0.0, 1.0],
        ),
      ),
    );
  }

  Widget _buildDesktopBackground() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            DesignColors.primary.withOpacity(0.05),
            DesignColors.background,
            DesignColors.surfaceVariant,
          ],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      child: CustomPaint(
        painter: _GridPatternPainter(),
        size: Size.infinite,
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    double screenWidth,
    double screenHeight,
    bool isMobile,
    bool isTablet,
    bool isDesktop,
  ) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: contentPadding ?? EdgeInsets.symmetric(
          horizontal: DesignBreakpoints.getHorizontalMargin(screenWidth),
          vertical: DesignBreakpoints.getVerticalMargin(screenWidth),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: screenHeight -
                MediaQuery.of(context).padding.top -
                MediaQuery.of(context).padding.bottom -
                (DesignBreakpoints.getVerticalMargin(screenWidth) * 2),
          ),
          child: Column(
            children: [
              if (showBackButton) ...[
                _buildBackButton(),
                SizedBox(height: DesignSpacing.lg),
              ],
              if (showHeader && !isMobile) ...[
                _buildHeader(isDesktop),
                SizedBox(height: DesignSpacing.xxl),
              ],
              if (centerContent) Expanded(child: Center(child: _buildMainContent(screenWidth))),
              if (!centerContent) _buildMainContent(screenWidth),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackButton() {
    return Align(
      alignment: Alignment.centerLeft,
      child: IconButton(
        onPressed: onBackPressed,
        icon: Icon(
          Icons.arrow_back,
          color: DesignColors.textPrimary,
        ),
        tooltip: 'Volver',
      ),
    );
  }

  Widget _buildHeader(bool isDesktop) {
    return Column(
      children: [
        _buildBrandIcon(isDesktop),
        SizedBox(height: DesignSpacing.md),
        Text(
          'Sistema de Medias',
          style: isDesktop ? DesignTypography.h3 : DesignTypography.h4,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: DesignSpacing.xs),
        Text(
          'Gestión integral de inventario y ventas',
          style: DesignTypography.body2.copyWith(
            color: DesignColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildBrandIcon(bool isDesktop) {
    final size = isDesktop ? 48.0 : 40.0;
    final padding = isDesktop ? DesignSpacing.lg : DesignSpacing.md;

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            DesignColors.primary,
            DesignColors.primaryLight,
          ],
        ),
        shape: BoxShape.circle,
        boxShadow: DesignShadows.medium,
      ),
      child: Icon(
        Icons.store_outlined,
        size: size,
        color: Colors.white,
      ),
    );
  }

  Widget _buildMainContent(double screenWidth) {
    final maxWidth = DesignBreakpoints.getFormWidth(screenWidth);
    final isDesktop = DesignBreakpoints.isDesktop(screenWidth);

    return Container(
      width: maxWidth,
      constraints: BoxConstraints(
        maxWidth: isDesktop ? 450 : maxWidth,
      ),
      decoration: isDesktop ? BoxDecoration(
        color: DesignColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: DesignShadows.large,
        border: Border.all(
          color: DesignColors.outline.withOpacity(0.1),
          width: 1,
        ),
      ) : null,
      padding: isDesktop ? EdgeInsets.all(DesignSpacing.xxl) : null,
      child: child,
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.3),
      child: Center(
        child: Container(
          padding: EdgeInsets.all(DesignSpacing.xl),
          decoration: BoxDecoration(
            color: DesignColors.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: DesignShadows.modal,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(DesignColors.primary),
              ),
              SizedBox(height: DesignSpacing.md),
              Text(
                'Procesando...',
                style: DesignTypography.body1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Responsive Auth Page Layout específico para páginas del flow de registro
class ResponsiveAuthPageLayout extends StatelessWidget {
  final Widget content;
  final String pageTitle;
  final String? pageSubtitle;
  final bool showProgress;
  final int currentStep;
  final int totalSteps;
  final VoidCallback? onBackPressed;
  final bool isLoading;

  const ResponsiveAuthPageLayout({
    Key? key,
    required this.content,
    required this.pageTitle,
    this.pageSubtitle,
    this.showProgress = false,
    this.currentStep = 1,
    this.totalSteps = 3,
    this.onBackPressed,
    this.isLoading = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AuthLayoutTemplate(
      showBackButton: onBackPressed != null,
      onBackPressed: onBackPressed,
      isLoading: isLoading,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildPageHeader(),
          if (showProgress) ...[
            SizedBox(height: DesignSpacing.lg),
            _buildProgressIndicator(),
          ],
          SizedBox(height: DesignSpacing.xxl),
          content,
        ],
      ),
    );
  }

  Widget _buildPageHeader() {
    return Column(
      children: [
        Text(
          pageTitle,
          style: DesignTypography.h2,
          textAlign: TextAlign.center,
          // Accessibility
          semanticsLabel: 'Título de página: $pageTitle',
        ),
        if (pageSubtitle != null) ...[
          SizedBox(height: DesignSpacing.sm),
          Text(
            pageSubtitle!,
            style: DesignTypography.body1.copyWith(
              color: DesignColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  Widget _buildProgressIndicator() {
    return Column(
      children: [
        Row(
          children: List.generate(totalSteps, (index) {
            final isActive = index < currentStep;
            final isCurrent = index == currentStep - 1;

            return Expanded(
              child: Container(
                height: 4,
                margin: EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: isActive
                      ? DesignColors.primary
                      : DesignColors.outline.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }),
        ),
        SizedBox(height: DesignSpacing.sm),
        Text(
          'Paso $currentStep de $totalSteps',
          style: DesignTypography.caption.copyWith(
            color: DesignColors.textSecondary,
          ),
          // Accessibility
          semanticsLabel: 'Progreso: paso $currentStep de $totalSteps',
        ),
      ],
    );
  }
}

/// Painter para el patrón de grid sutil en desktop
class _GridPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = DesignColors.outline.withOpacity(0.03)
      ..strokeWidth = 1;

    const gridSize = 50.0;

    // Líneas verticales
    for (double x = 0; x < size.width; x += gridSize) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }

    // Líneas horizontales
    for (double y = 0; y < size.height; y += gridSize) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

/// Layout específico para páginas de confirmación de email
class EmailConfirmationLayout extends StatelessWidget {
  final Widget child;
  final bool showHeader;

  const EmailConfirmationLayout({
    Key? key,
    required this.child,
    this.showHeader = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AuthLayoutTemplate(
      showHeader: showHeader,
      centerContent: true,
      child: child,
    );
  }
}