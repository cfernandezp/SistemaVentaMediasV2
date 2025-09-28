/// Email Confirmation Error Component
/// Molecule component para mostrar error en confirmación de email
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

class EmailConfirmationError extends StatelessWidget {
  final EmailConfirmationErrorType errorType;
  final String? customMessage;
  final VoidCallback? onResendEmail;
  final VoidCallback? onGoToRegister;
  final VoidCallback? onGoHome;
  final bool isResendingEmail;
  final String? email;

  const EmailConfirmationError({
    Key? key,
    required this.errorType,
    this.customMessage,
    this.onResendEmail,
    this.onGoToRegister,
    this.onGoHome,
    this.isResendingEmail = false,
    this.email,
  }) : super(key: key);

  String get _title {
    switch (errorType) {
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
    if (customMessage != null) return customMessage!;

    switch (errorType) {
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
    switch (errorType) {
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
    switch (errorType) {
      case EmailConfirmationErrorType.alreadyConfirmed:
        return DesignColors.success;
      case EmailConfirmationErrorType.networkError:
        return DesignColors.warning;
      default:
        return DesignColors.error;
    }
  }

  bool get _canResendEmail {
    return errorType == EmailConfirmationErrorType.invalidToken ||
        errorType == EmailConfirmationErrorType.expiredToken;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = MediaQuery.of(context).size.width;
        final contentWidth = DesignBreakpoints.getFormWidth(screenWidth);

        return Center(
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
                if (email != null) ...[
                  SizedBox(height: DesignSpacing.md),
                  _buildEmailInfo(),
                ],
                SizedBox(height: DesignSpacing.xxl),
                _buildActions(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorIcon() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: _iconColor.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        _icon,
        size: 40,
        color: _iconColor,
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      _title,
      style: DesignTypography.h3,
      textAlign: TextAlign.center,
    );
  }

  Widget _buildMessage() {
    return Text(
      _message,
      style: DesignTypography.body1,
      textAlign: TextAlign.center,
    );
  }

  Widget _buildEmailInfo() {
    return Container(
      padding: EdgeInsets.all(DesignSpacing.sm),
      decoration: BoxDecoration(
        color: DesignColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.email_outlined,
            size: 16,
            color: DesignColors.textSecondary,
          ),
          SizedBox(width: DesignSpacing.xs),
          Expanded(
            child: Text(
              email!,
              style: DesignTypography.body2.copyWith(
                color: DesignColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_canResendEmail && onResendEmail != null) ...[
          PrimaryButton(
            text: 'Reenviar Email de Confirmación',
            onPressed: isResendingEmail ? null : onResendEmail,
            isLoading: isResendingEmail,
            isFullWidth: true,
            icon: Icon(Icons.email_outlined),
          ),
          SizedBox(height: DesignSpacing.md),
        ],
        if (errorType == EmailConfirmationErrorType.alreadyConfirmed && onGoToRegister != null) ...[
          PrimaryButton(
            text: 'Ir al Login',
            onPressed: onGoToRegister,
            isFullWidth: true,
            icon: Icon(Icons.login),
          ),
          SizedBox(height: DesignSpacing.md),
        ],
        if (onGoToRegister != null && errorType != EmailConfirmationErrorType.alreadyConfirmed) ...[
          SecondaryButton(
            text: 'Volver al Registro',
            onPressed: onGoToRegister,
            isFullWidth: true,
            icon: Icon(Icons.person_add_outlined),
          ),
          if (onGoHome != null) SizedBox(height: DesignSpacing.md),
        ],
        if (onGoHome != null)
          SecondaryButton(
            text: 'Ir al Inicio',
            onPressed: onGoHome,
            isFullWidth: true,
            icon: Icon(Icons.home_outlined),
          ),
      ],
    );
  }
}