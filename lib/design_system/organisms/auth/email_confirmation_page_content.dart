/// Email Confirmation Page Content Organism
/// Organism component que maneja todo el contenido de confirmación de email
library;

import 'package:flutter/material.dart';
import '../../molecules/feedback/email_confirmation_success.dart';
import '../../molecules/feedback/email_confirmation_error.dart';
import '../../molecules/feedback/email_confirmation_pending.dart';
import '../../atoms/feedback/loading_indicator.dart';
import '../../tokens/colors.dart';
import '../../tokens/typography.dart';
import '../../tokens/spacing.dart';
import '../../tokens/breakpoints.dart';

enum EmailConfirmationPageState {
  pending,
  loading,
  success,
  error
}

class EmailConfirmationPageContent extends StatelessWidget {
  final EmailConfirmationPageState state;
  final String email;
  final EmailConfirmationErrorType? errorType;
  final String? customErrorMessage;
  final VoidCallback? onResendEmail;
  final VoidCallback? onGoToLogin;
  final VoidCallback? onGoToRegister;
  final VoidCallback? onGoHome;
  final VoidCallback? onChangeEmail;
  final bool isResendingEmail;
  final String? resendMessage;
  final int? resendCooldownSeconds;
  final bool showAdminApprovalMessage;

  const EmailConfirmationPageContent({
    Key? key,
    required this.state,
    required this.email,
    this.errorType,
    this.customErrorMessage,
    this.onResendEmail,
    this.onGoToLogin,
    this.onGoToRegister,
    this.onGoHome,
    this.onChangeEmail,
    this.isResendingEmail = false,
    this.resendMessage,
    this.resendCooldownSeconds,
    this.showAdminApprovalMessage = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = MediaQuery.of(context).size.width;
        final isMobile = DesignBreakpoints.isMobile(screenWidth);

        return Container(
          width: double.infinity,
          height: double.infinity,
          color: DesignColors.background,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: DesignBreakpoints.getHorizontalMargin(screenWidth),
                vertical: DesignBreakpoints.getVerticalMargin(screenWidth),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.top -
                      MediaQuery.of(context).padding.bottom -
                      (DesignBreakpoints.getVerticalMargin(screenWidth) * 2),
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      if (!isMobile) ...[
                        SizedBox(height: DesignSpacing.xl),
                        _buildHeader(),
                        SizedBox(height: DesignSpacing.xl),
                      ],
                      Expanded(
                        child: Center(
                          child: _buildContent(),
                        ),
                      ),
                      if (!isMobile) SizedBox(height: DesignSpacing.xl),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(DesignSpacing.md),
          decoration: BoxDecoration(
            color: DesignColors.primary.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.store_outlined,
            size: 32,
            color: DesignColors.primary,
          ),
        ),
        SizedBox(height: DesignSpacing.md),
        Text(
          'Sistema de Medias',
          style: DesignTypography.h4.copyWith(
            color: DesignColors.primary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildContent() {
    switch (state) {
      case EmailConfirmationPageState.loading:
        return _buildLoadingState();
      case EmailConfirmationPageState.success:
        return _buildSuccessState();
      case EmailConfirmationPageState.error:
        return _buildErrorState();
      case EmailConfirmationPageState.pending:
      default:
        return _buildPendingState();
    }
  }

  Widget _buildPendingState() {
    return EmailConfirmationPending(
      email: email,
      onResendEmail: onResendEmail,
      onChangeEmail: onChangeEmail,
      onGoHome: onGoHome,
      isResendingEmail: isResendingEmail,
      resendMessage: resendMessage,
      resendCooldownSeconds: resendCooldownSeconds,
    );
  }

  Widget _buildLoadingState() {
    return Container(
      padding: EdgeInsets.all(DesignSpacing.xxl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LoadingIndicator(
            size: LoadingSize.large,
            type: LoadingType.circular,
          ),
          SizedBox(height: DesignSpacing.lg),
          Text(
            'Verificando enlace...',
            style: DesignTypography.h6,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: DesignSpacing.sm),
          Text(
            'Por favor espera un momento',
            style: DesignTypography.body2.copyWith(
              color: DesignColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessState() {
    return EmailConfirmationSuccess(
      email: email,
      onGoToLogin: onGoToLogin,
      onGoHome: onGoHome,
      showAdminApprovalMessage: showAdminApprovalMessage,
    );
  }

  Widget _buildErrorState() {
    return EmailConfirmationError(
      errorType: errorType ?? EmailConfirmationErrorType.unknownError,
      customMessage: customErrorMessage,
      email: email,
      onResendEmail: onResendEmail,
      onGoToRegister: onGoToRegister,
      onGoHome: onGoHome,
      isResendingEmail: isResendingEmail,
    );
  }
}