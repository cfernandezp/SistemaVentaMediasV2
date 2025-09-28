/// Enhanced Email Confirmation Success Component
/// Molecule component mejorado para confirmación exitosa de email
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

class EnhancedEmailConfirmationSuccess extends StatefulWidget {
  final String email;
  final VoidCallback? onGoToLogin;
  final VoidCallback? onGoHome;
  final bool showAdminApprovalMessage;

  const EnhancedEmailConfirmationSuccess({
    Key? key,
    required this.email,
    this.onGoToLogin,
    this.onGoHome,
    this.showAdminApprovalMessage = true,
  }) : super(key: key);

  @override
  State<EnhancedEmailConfirmationSuccess> createState() => _EnhancedEmailConfirmationSuccessState();
}

class _EnhancedEmailConfirmationSuccessState extends State<EnhancedEmailConfirmationSuccess>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _scaleController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    ));

    _slideController = AnimationController(
      duration: Duration(milliseconds: 600),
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
      duration: Duration(milliseconds: 1000),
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
    _scaleController.dispose();
    _slideController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _startAnimations() async {
    await Future.delayed(Duration(milliseconds: 200));
    _scaleController.forward();

    await Future.delayed(Duration(milliseconds: 300));
    _slideController.forward();

    await Future.delayed(Duration(milliseconds: 200));
    _fadeController.forward();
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
                  _buildSuccessIcon(),
                  SizedBox(height: DesignSpacing.xl),
                  _buildTitle(),
                  SizedBox(height: DesignSpacing.md),
                  _buildDescription(),
                  if (widget.showAdminApprovalMessage) ...[
                    SizedBox(height: DesignSpacing.xl),
                    _buildAdminApprovalMessage(),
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

  Widget _buildSuccessIcon() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              DesignColors.success.withOpacity(0.2),
              DesignColors.success.withOpacity(0.1),
            ],
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: DesignColors.success.withOpacity(0.3),
              blurRadius: 30,
              spreadRadius: 10,
            ),
          ],
        ),
        child: Icon(
          Icons.check_circle_outline,
          size: 50,
          color: DesignColors.success,
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Text(
        'Email Confirmado',
        style: DesignTypography.h3.copyWith(
          color: DesignColors.success,
          fontWeight: FontWeight.bold,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildDescription() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Column(
        children: [
          Text(
            'Tu email ha sido confirmado exitosamente.',
            style: DesignTypography.body1,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: DesignSpacing.sm),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: DesignSpacing.md,
              vertical: DesignSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: DesignColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: DesignColors.success.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.email_outlined,
                  size: 16,
                  color: DesignColors.success,
                ),
                SizedBox(width: DesignSpacing.xs),
                Flexible(
                  child: Text(
                    widget.email,
                    style: DesignTypography.body2.copyWith(
                      fontWeight: FontWeight.w600,
                      color: DesignColors.success,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminApprovalMessage() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 500),
        child: MessageDisplay(
          message: 'Tu cuenta está esperando aprobación del administrador. Te notificaremos cuando esté lista.',
          type: MessageType.info,
          showIcon: true,
        ),
      ),
    );
  }

  Widget _buildActions() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: TweenAnimationBuilder<double>(
        duration: Duration(milliseconds: 800),
        tween: Tween(begin: 0.0, end: 1.0),
        builder: (context, value, child) {
          return Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: Opacity(
              opacity: value,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.onGoToLogin != null) ...[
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
                        text: 'Ir al Login',
                        onPressed: widget.onGoToLogin,
                        isFullWidth: true,
                        icon: Icon(Icons.login),
                      ),
                    ),
                    if (widget.onGoHome != null) SizedBox(height: DesignSpacing.md),
                  ],
                  if (widget.onGoHome != null)
                    SecondaryButton(
                      text: 'Ir al Inicio',
                      onPressed: widget.onGoHome,
                      isFullWidth: true,
                      icon: Icon(Icons.home_outlined),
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