/// Email Confirmation Success Component
/// Molecule component para mostrar confirmación exitosa de email
library;

import 'package:flutter/material.dart';
import '../../atoms/buttons/primary_button.dart';
import '../../atoms/buttons/secondary_button.dart';
import '../../atoms/feedback/message_display.dart';
import '../../tokens/colors.dart';
import '../../tokens/typography.dart';
import '../../tokens/spacing.dart';
import '../../tokens/breakpoints.dart';

class EmailConfirmationSuccess extends StatelessWidget {
  final String email;
  final VoidCallback? onGoToLogin;
  final VoidCallback? onGoHome;
  final bool showAdminApprovalMessage;

  const EmailConfirmationSuccess({
    Key? key,
    required this.email,
    this.onGoToLogin,
    this.onGoHome,
    this.showAdminApprovalMessage = true,
  }) : super(key: key);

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
                _buildSuccessIcon(),
                SizedBox(height: DesignSpacing.xl),
                _buildTitle(),
                SizedBox(height: DesignSpacing.md),
                _buildDescription(),
                if (showAdminApprovalMessage) ...[
                  SizedBox(height: DesignSpacing.xl),
                  _buildAdminApprovalMessage(),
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

  Widget _buildSuccessIcon() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: DesignColors.success.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.mark_email_read_outlined,
        size: 40,
        color: DesignColors.success,
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      'Email Confirmado',
      style: DesignTypography.h3,
      textAlign: TextAlign.center,
    );
  }

  Widget _buildDescription() {
    return Column(
      children: [
        Text(
          'Tu email ha sido confirmado exitosamente.',
          style: DesignTypography.body1,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: DesignSpacing.sm),
        Text(
          email,
          style: DesignTypography.body1.copyWith(
            fontWeight: FontWeight.w600,
            color: DesignColors.primary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildAdminApprovalMessage() {
    return MessageDisplay(
      message: 'Tu cuenta está esperando aprobación del administrador. Te notificaremos cuando esté lista.',
      type: MessageType.info,
      showIcon: true,
    );
  }

  Widget _buildActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onGoToLogin != null) ...[
          PrimaryButton(
            text: 'Ir al Login',
            onPressed: onGoToLogin,
            isFullWidth: true,
            icon: Icon(Icons.login),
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