/// Register Page Content Organism
/// Organism component que maneja todo el contenido de la página de registro
library;

import 'package:flutter/material.dart';
import '../../molecules/forms/register_form.dart';
import '../../atoms/feedback/loading_indicator.dart';
import '../../atoms/feedback/message_display.dart';
import '../../tokens/colors.dart';
import '../../tokens/typography.dart';
import '../../tokens/spacing.dart';
import '../../tokens/breakpoints.dart';

enum RegisterPageState { idle, loading, success, error }

class RegisterPageContent extends StatelessWidget {
  final RegisterPageState state;
  final Function(RegisterFormData) onRegister;
  final VoidCallback? onLoginTap;
  final String? errorMessage;
  final String? successMessage;
  final bool showPasswordRequirements;

  const RegisterPageContent({
    Key? key,
    required this.state,
    required this.onRegister,
    this.onLoginTap,
    this.errorMessage,
    this.successMessage,
    this.showPasswordRequirements = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = MediaQuery.of(context).size.width;
        final isDesktop = DesignBreakpoints.isDesktop(screenWidth);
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
                        SizedBox(height: DesignSpacing.xxl),
                        _buildHeader(),
                        SizedBox(height: DesignSpacing.xxl),
                      ],
                      Expanded(
                        child: Center(
                          child: _buildContent(),
                        ),
                      ),
                      if (!isMobile) SizedBox(height: DesignSpacing.xxl),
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

  Widget _buildContent() {
    switch (state) {
      case RegisterPageState.loading:
        return _buildLoadingState();
      case RegisterPageState.success:
        return _buildSuccessState();
      case RegisterPageState.error:
        return _buildErrorState();
      case RegisterPageState.idle:
      default:
        return _buildFormState();
    }
  }

  Widget _buildFormState() {
    return RegisterForm(
      onSubmit: onRegister,
      onLoginTap: onLoginTap,
      isLoading: false,
      errorMessage: errorMessage,
      showPasswordRequirements: showPasswordRequirements,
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
            'Creando tu cuenta...',
            style: DesignTypography.h6,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: DesignSpacing.sm),
          Text(
            'Esto puede tomar unos segundos',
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
    return Container(
      padding: EdgeInsets.all(DesignSpacing.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: DesignColors.success.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle_outline,
              size: 40,
              color: DesignColors.success,
            ),
          ),
          SizedBox(height: DesignSpacing.xl),
          Text(
            'Registro Exitoso',
            style: DesignTypography.h3,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: DesignSpacing.md),
          Text(
            successMessage ?? 'Tu cuenta ha sido creada exitosamente',
            style: DesignTypography.body1,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: DesignSpacing.xl),
          MessageDisplay(
            message: 'Revisa tu email para confirmar tu cuenta antes de poder iniciar sesión.',
            type: MessageType.info,
            showIcon: true,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      padding: EdgeInsets.all(DesignSpacing.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: DesignColors.error.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.error_outline,
              size: 40,
              color: DesignColors.error,
            ),
          ),
          SizedBox(height: DesignSpacing.xl),
          Text(
            'Error en el Registro',
            style: DesignTypography.h3,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: DesignSpacing.md),
          if (errorMessage != null)
            MessageDisplay(
              message: errorMessage!,
              type: MessageType.error,
              showIcon: true,
            ),
          SizedBox(height: DesignSpacing.xl),
          RegisterForm(
            onSubmit: onRegister,
            onLoginTap: onLoginTap,
            isLoading: false,
            errorMessage: null, // No mostrar error en el form
            showPasswordRequirements: showPasswordRequirements,
          ),
        ],
      ),
    );
  }
}