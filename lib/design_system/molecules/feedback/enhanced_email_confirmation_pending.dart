/// Enhanced Email Confirmation Pending Component
/// Molecule component mejorado para estado de espera de confirmación
/// Mejoras en UX y micro-interacciones
library;

import 'package:flutter/material.dart';
import 'dart:async';
import '../../atoms/buttons/primary_button.dart';
import '../../atoms/buttons/secondary_button.dart';
import '../../atoms/feedback/message_display.dart';
import '../../atoms/feedback/loading_indicator.dart';
import '../../tokens/colors.dart';
import '../../tokens/typography.dart';
import '../../tokens/spacing.dart';
import '../../tokens/breakpoints.dart';

class EnhancedEmailConfirmationPending extends StatefulWidget {
  final String email;
  final VoidCallback? onResendEmail;
  final VoidCallback? onChangeEmail;
  final VoidCallback? onGoHome;
  final bool isResendingEmail;
  final String? resendMessage;
  final int? resendCooldownSeconds;
  final bool autoCheckEmail;

  const EnhancedEmailConfirmationPending({
    Key? key,
    required this.email,
    this.onResendEmail,
    this.onChangeEmail,
    this.onGoHome,
    this.isResendingEmail = false,
    this.resendMessage,
    this.resendCooldownSeconds,
    this.autoCheckEmail = true,
  }) : super(key: key);

  @override
  State<EnhancedEmailConfirmationPending> createState() => _EnhancedEmailConfirmationPendingState();
}

class _EnhancedEmailConfirmationPendingState extends State<EnhancedEmailConfirmationPending>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  Timer? _cooldownTimer;
  int _remainingSeconds = 0;
  bool _showSuccessMessage = false;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      duration: Duration(milliseconds: 2000),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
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

    _pulseController.repeat(reverse: true);
    _slideController.forward();

    if (widget.resendCooldownSeconds != null) {
      _startCooldown(widget.resendCooldownSeconds!);
    }

    // Mostrar mensaje de éxito si se reenvió
    if (widget.resendMessage != null) {
      _showSuccessMessage = true;
      Timer(Duration(seconds: 5), () {
        if (mounted) {
          setState(() => _showSuccessMessage = false);
        }
      });
    }
  }

  @override
  void didUpdateWidget(EnhancedEmailConfirmationPending oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.resendCooldownSeconds != oldWidget.resendCooldownSeconds &&
        widget.resendCooldownSeconds != null) {
      _startCooldown(widget.resendCooldownSeconds!);
    }

    if (widget.resendMessage != null && widget.resendMessage != oldWidget.resendMessage) {
      setState(() => _showSuccessMessage = true);
      Timer(Duration(seconds: 5), () {
        if (mounted) {
          setState(() => _showSuccessMessage = false);
        }
      });
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _slideController.dispose();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  void _startCooldown(int seconds) {
    _cooldownTimer?.cancel();
    setState(() => _remainingSeconds = seconds);

    _cooldownTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() => _remainingSeconds--);
      if (_remainingSeconds <= 0) {
        timer.cancel();
      }
    });
  }

  bool get _canResend => _remainingSeconds <= 0;

  String get _resendButtonText {
    if (_remainingSeconds > 0) {
      return 'Reenviar en ${_remainingSeconds}s';
    }
    return 'Reenviar Email';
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
                  _buildPendingIcon(),
                  SizedBox(height: DesignSpacing.xl),
                  _buildTitle(),
                  SizedBox(height: DesignSpacing.md),
                  _buildDescription(),
                  SizedBox(height: DesignSpacing.lg),
                  _buildEmailInfo(),
                  SizedBox(height: DesignSpacing.xl),
                  _buildInstructions(),
                  if (_showSuccessMessage && widget.resendMessage != null) ...[
                    SizedBox(height: DesignSpacing.lg),
                    _buildResendMessage(),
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

  Widget _buildPendingIcon() {
    return ScaleTransition(
      scale: _pulseAnimation,
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: DesignColors.warning.withOpacity(0.1),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: DesignColors.warning.withOpacity(0.2),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Icon(
          Icons.mark_email_unread_outlined,
          size: 40,
          color: DesignColors.warning,
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 800),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Text(
            'Confirma tu Email',
            style: DesignTypography.h3,
            textAlign: TextAlign.center,
          ),
        );
      },
    );
  }

  Widget _buildDescription() {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 1000),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Text(
            'Te hemos enviado un email de confirmación. Haz clic en el enlace para verificar tu cuenta.',
            style: DesignTypography.body1,
            textAlign: TextAlign.center,
          ),
        );
      },
    );
  }

  Widget _buildEmailInfo() {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 1200),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: Container(
              padding: EdgeInsets.all(DesignSpacing.md),
              decoration: BoxDecoration(
                color: DesignColors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: DesignColors.outline.withOpacity(0.5),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: DesignColors.shadow.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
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
                          widget.email,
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
            ),
          ),
        );
      },
    );
  }

  Widget _buildInstructions() {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 1400),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: MessageDisplay(
            message: 'Revisa tu bandeja de entrada y la carpeta de spam. El enlace es válido por 24 horas.',
            type: MessageType.info,
            showIcon: true,
          ),
        );
      },
    );
  }

  Widget _buildResendMessage() {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      child: MessageDisplay(
        message: widget.resendMessage!,
        type: MessageType.success,
        showIcon: true,
      ),
    );
  }

  Widget _buildActions() {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 1600),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.onResendEmail != null) ...[
                  AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    child: PrimaryButton(
                      text: _resendButtonText,
                      onPressed: _canResend && !widget.isResendingEmail ? widget.onResendEmail : null,
                      isLoading: widget.isResendingEmail,
                      isDisabled: !_canResend,
                      isFullWidth: true,
                      icon: _remainingSeconds > 0
                          ? Icon(Icons.timer_outlined)
                          : Icon(Icons.refresh),
                    ),
                  ),
                  SizedBox(height: DesignSpacing.md),
                ],
                Row(
                  children: [
                    if (widget.onChangeEmail != null) ...[
                      Expanded(
                        child: SecondaryButton(
                          text: 'Cambiar Email',
                          onPressed: widget.onChangeEmail,
                          icon: Icon(Icons.edit_outlined),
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
    );
  }
}