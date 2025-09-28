/// Enhanced Email Confirmation Error Component
/// Molecule component mejorado para errores en confirmación de email
/// Mejoras en UX y micro-interacciones
library;

import 'package:flutter/material.dart';
import '../../atoms/buttons/primary_button.dart';
import '../../atoms/buttons/secondary_button.dart';
import '../../atoms/feedback/message_display.dart';
import '../../tokens/colors.dart';
import '../../tokens/typography.dart';
import '../../tokens/spacing.dart';
import '../../tokens/breakpoints.dart';

enum EmailConfirmationErrorType {
  invalidToken,
  expiredToken,
  alreadyConfirmed,
  networkError,
  unknownError,
}

class EnhancedEmailConfirmationError extends StatefulWidget {
  final EmailConfirmationErrorType errorType;
  final String? customMessage;
  final VoidCallback? onResendEmail;
  final VoidCallback? onGoToRegister;
  final VoidCallback? onGoHome;
  final bool isResendingEmail;
  final String? email;

  const EnhancedEmailConfirmationError({
    Key? key,
    required this.errorType,
    this.customMessage,
    this.onResendEmail,
    this.onGoToRegister,
    this.onGoHome,
    this.isResendingEmail = false,
    this.email,
  }) : super(key: key);

  @override
  State<EnhancedEmailConfirmationError> createState() => _EnhancedEmailConfirmationErrorState();
}

class _EnhancedEmailConfirmationErrorState extends State<EnhancedEmailConfirmationError>
    with TickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _shakeController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _shakeController,
      curve: Curves.easeInOut,
    ));

    _slideController = AnimationController(
      duration: Duration(milliseconds: 500),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOut,
    ));

    _fadeController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    ));

    _startAnimations();
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _slideController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _startAnimations() async {
    _slideController.forward();
    await Future.delayed(Duration(milliseconds: 200));
    _shakeController.forward();
    await Future.delayed(Duration(milliseconds: 200));
    _fadeController.forward();
  }

  String get _title {
    switch (widget.errorType) {
      case EmailConfirmationErrorType.invalidToken:
        return 'Enlace Inválido';
      case EmailConfirmationErrorType.expiredToken:
        return 'Enlace Expirado';
      case EmailConfirmationErrorType.alreadyConfirmed:
        return 'Email Ya Confirmado';
      case EmailConfirmationErrorType.networkError:
        return 'Error de Conexión';
      case EmailConfirmationErrorType.unknownError:
        return 'Error Inesperado';
    }
  }

  String get _message {
    if (widget.customMessage != null) return widget.customMessage!;

    switch (widget.errorType) {
      case EmailConfirmationErrorType.invalidToken:
        return 'El enlace de confirmación no es válido. Por favor, solicita un nuevo enlace.';
      case EmailConfirmationErrorType.expiredToken:
        return 'El enlace de confirmación ha expirado. Los enlaces son válidos por 24 horas.';
      case EmailConfirmationErrorType.alreadyConfirmed:
        return 'Este email ya ha sido confirmado anteriormente. Puedes iniciar sesión directamente.';
      case EmailConfirmationErrorType.networkError:
        return 'No se pudo conectar al servidor. Verifica tu conexión a internet e intenta nuevamente.';
      case EmailConfirmationErrorType.unknownError:
        return 'Ocurrió un error inesperado. Por favor, intenta nuevamente más tarde.';
    }
  }

  IconData get _icon {
    switch (widget.errorType) {
      case EmailConfirmationErrorType.invalidToken:
      case EmailConfirmationErrorType.expiredToken:
        return Icons.link_off_outlined;
      case EmailConfirmationErrorType.alreadyConfirmed:
        return Icons.check_circle_outline;
      case EmailConfirmationErrorType.networkError:
        return Icons.wifi_off_outlined;
      case EmailConfirmationErrorType.unknownError:
        return Icons.error_outline;
    }
  }

  Color get _iconColor {
    switch (widget.errorType) {
      case EmailConfirmationErrorType.alreadyConfirmed:
        return DesignColors.success;
      case EmailConfirmationErrorType.networkError:
        return DesignColors.warning;
      default:
        return DesignColors.error;
    }
  }

  bool get _canResendEmail {
    return widget.errorType == EmailConfirmationErrorType.invalidToken ||
        widget.errorType == EmailConfirmationErrorType.expiredToken;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = MediaQuery.of(context).size.width;
        final contentWidth = DesignBreakpoints.getFormWidth(screenWidth);

        return SlideTransition(
          position: _slideAnimation,
          child: Center(
            child: Container(
              width: contentWidth,
              padding: EdgeInsets.all(DesignSpacing.lg),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildErrorIcon(),
                  SizedBox(height: DesignSpacing.xl),
                  _buildTitle(),
                  SizedBox(height: DesignSpacing.md),
                  _buildMessage(),
                  if (widget.email != null) ...[
                    SizedBox(height: DesignSpacing.md),
                    _buildEmailInfo(),
                  ],
                  SizedBox(height: DesignSpacing.xxl),
                  _buildActions(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorIcon() {
    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        final shakeValue = _shakeAnimation.value;
        double shakeOffset = 0;
        if (shakeValue < 0.5) {
          shakeOffset = shakeValue * 10;
        } else {
          shakeOffset = (1 - shakeValue) * 10;
        }

        return Transform.translate(
          offset: Offset(shakeOffset, 0),
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  _iconColor.withOpacity(0.2),
                  _iconColor.withOpacity(0.1),
                ],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _iconColor.withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Icon(
              _icon,
              size: 50,
              color: _iconColor,
            ),
          ),
        );
      },
    );
  }

  Widget _buildTitle() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Text(
        _title,
        style: DesignTypography.h3.copyWith(
          color: _iconColor,
          fontWeight: FontWeight.bold,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildMessage() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        padding: EdgeInsets.all(DesignSpacing.md),
        decoration: BoxDecoration(
          color: _iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _iconColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Text(
          _message,
          style: DesignTypography.body1.copyWith(
            color: DesignColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildEmailInfo() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        padding: EdgeInsets.all(DesignSpacing.sm),
        decoration: BoxDecoration(
          color: DesignColors.surfaceVariant,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: DesignColors.outline.withOpacity(0.5),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.email_outlined,
              size: 16,
              color: DesignColors.textSecondary,
            ),
            SizedBox(width: DesignSpacing.xs),
            Flexible(
              child: Text(
                widget.email!,
                style: DesignTypography.body2.copyWith(
                  color: DesignColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActions() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: TweenAnimationBuilder<double>(
        duration: Duration(milliseconds: 1000),
        tween: Tween(begin: 0.0, end: 1.0),
        builder: (context, value, child) {
          return Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: Opacity(
              opacity: value,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_canResendEmail && widget.onResendEmail != null) ...[
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: DesignColors.primary.withOpacity(0.2),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: PrimaryButton(
                        text: 'Reenviar Email de Confirmación',
                        onPressed: widget.isResendingEmail ? null : widget.onResendEmail,
                        isLoading: widget.isResendingEmail,
                        isFullWidth: true,
                        icon: Icon(Icons.email_outlined),
                      ),
                    ),
                    SizedBox(height: DesignSpacing.md),
                  ],
                  if (widget.errorType == EmailConfirmationErrorType.alreadyConfirmed && widget.onGoToRegister != null) ...[
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: DesignColors.success.withOpacity(0.2),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: PrimaryButton(
                        text: 'Ir al Login',
                        onPressed: widget.onGoToRegister,
                        isFullWidth: true,
                        icon: Icon(Icons.login),
                      ),
                    ),
                    SizedBox(height: DesignSpacing.md),
                  ],
                  Row(
                    children: [
                      if (widget.onGoToRegister != null && widget.errorType != EmailConfirmationErrorType.alreadyConfirmed) ...[
                        Expanded(
                          child: SecondaryButton(
                            text: 'Volver al Registro',
                            onPressed: widget.onGoToRegister,
                            icon: Icon(Icons.person_add_outlined),
                          ),
                        ),
                        if (widget.onGoHome != null) SizedBox(width: DesignSpacing.md),
                      ],
                      if (widget.onGoHome != null)
                        Expanded(
                          child: SecondaryButton(
                            text: 'Ir al Inicio',
                            onPressed: widget.onGoHome,
                            icon: Icon(Icons.home_outlined),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}