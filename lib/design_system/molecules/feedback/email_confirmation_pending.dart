/// Email Confirmation Pending Component
/// Molecule component para mostrar estado de espera de confirmación
library;

import 'package:flutter/material.dart';
import '../../atoms/buttons/primary_button.dart';
import '../../atoms/buttons/secondary_button.dart';
import '../../atoms/feedback/message_display.dart';
import '../../atoms/feedback/loading_indicator.dart';
import '../../tokens/colors.dart';
import '../../tokens/typography.dart';
import '../../tokens/spacing.dart';
import '../../tokens/breakpoints.dart';

class EmailConfirmationPending extends StatelessWidget {
  final String email;
  final VoidCallback? onResendEmail;
  final VoidCallback? onChangeEmail;
  final VoidCallback? onGoHome;
  final bool isResendingEmail;
  final String? resendMessage;
  final int? resendCooldownSeconds;

  const EmailConfirmationPending({
    Key? key,
    required this.email,
    this.onResendEmail,
    this.onChangeEmail,
    this.onGoHome,
    this.isResendingEmail = false,
    this.resendMessage,
    this.resendCooldownSeconds,
  }) : super(key: key);

  bool get _canResend => resendCooldownSeconds == null || resendCooldownSeconds! <= 0;

  String get _resendButtonText {
    if (resendCooldownSeconds != null && resendCooldownSeconds! > 0) {
      return 'Reenviar en ${resendCooldownSeconds}s';
    }
    return 'Reenviar Email';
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
                _buildPendingIcon(),
                SizedBox(height: DesignSpacing.xl),
                _buildTitle(),
                SizedBox(height: DesignSpacing.md),
                _buildDescription(),
                SizedBox(height: DesignSpacing.lg),
                _buildEmailInfo(),
                SizedBox(height: DesignSpacing.xl),
                _buildInstructions(),
                if (resendMessage != null) ...[
                  SizedBox(height: DesignSpacing.lg),
                  _buildResendMessage(),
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

  Widget _buildPendingIcon() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: DesignColors.warning.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.mark_email_unread_outlined,
        size: 40,
        color: DesignColors.warning,
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      'Confirma tu Email',
      style: DesignTypography.h3,
      textAlign: TextAlign.center,
    );
  }

  Widget _buildDescription() {
    return Text(
      'Te hemos enviado un email de confirmación. Haz clic en el enlace para verificar tu cuenta.',
      style: DesignTypography.body1,
      textAlign: TextAlign.center,
    );
  }

  Widget _buildEmailInfo() {
    return Container(
      padding: EdgeInsets.all(DesignSpacing.md),
      decoration: BoxDecoration(
        color: DesignColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: DesignColors.outline.withOpacity(0.5),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(DesignSpacing.sm),
            decoration: BoxDecoration(
              color: DesignColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.email_outlined,
              size: 20,
              color: DesignColors.primary,
            ),
          ),
          SizedBox(width: DesignSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Email enviado a:',
                  style: DesignTypography.caption.copyWith(
                    color: DesignColors.textSecondary,
                  ),
                ),
                SizedBox(height: DesignSpacing.xs / 2),
                Text(
                  email,
                  style: DesignTypography.body2.copyWith(
                    fontWeight: FontWeight.w600,
                    color: DesignColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructions() {
    return MessageDisplay(
      message: 'Revisa tu bandeja de entrada y la carpeta de spam. El enlace es válido por 24 horas.',
      type: MessageType.info,
      showIcon: true,
    );
  }

  Widget _buildResendMessage() {
    return MessageDisplay(
      message: resendMessage!,
      type: MessageType.success,
      showIcon: true,
    );
  }

  Widget _buildActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onResendEmail != null) ...[
          PrimaryButton(
            text: _resendButtonText,
            onPressed: _canResend && !isResendingEmail ? onResendEmail : null,
            isLoading: isResendingEmail,
            isDisabled: !_canResend,
            isFullWidth: true,
            icon: resendCooldownSeconds != null && resendCooldownSeconds! > 0
                ? Icon(Icons.timer_outlined)
                : Icon(Icons.refresh),
          ),
          SizedBox(height: DesignSpacing.md),
        ],
        Row(
          children: [
            if (onChangeEmail != null) ...[
              Expanded(
                child: SecondaryButton(
                  text: 'Cambiar Email',
                  onPressed: onChangeEmail,
                  icon: Icon(Icons.edit_outlined),
                ),
              ),
              if (onGoHome != null) SizedBox(width: DesignSpacing.md),
            ],
            if (onGoHome != null)
              Expanded(
                child: SecondaryButton(
                  text: 'Ir al Inicio',
                  onPressed: onGoHome,
                  icon: Icon(Icons.home_outlined),
                ),
              ),
          ],
        ),
      ],
    );
  }
}