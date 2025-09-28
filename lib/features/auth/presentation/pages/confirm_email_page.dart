import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../design_system/atoms/buttons/primary_button.dart';
import '../../../../design_system/atoms/buttons/text_button.dart';
import '../../../../design_system/atoms/feedback/message_display.dart';
import '../../../../design_system/molecules/feedback/email_confirmation_pending.dart';
import '../../../../design_system/molecules/feedback/email_confirmation_success.dart';
import '../../../../design_system/molecules/feedback/email_confirmation_error.dart';
import '../../../../design_system/organisms/auth/email_confirmation_page_content.dart';
import '../../../../design_system/tokens/colors.dart';
import '../../../../design_system/tokens/spacing.dart';
import '../../../../design_system/tokens/typography.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

/// Página para confirmación de email
/// Implementa HU-001: Registro de Alta al Sistema
/// CA-005: Confirmación de Email
/// CA-006: Enlace de Confirmación Inválido
/// CA-007: Reenvío de Email de Confirmación
class ConfirmEmailPage extends StatefulWidget {
  final String email;
  final String? token; // Token si viene desde URL de confirmación

  const ConfirmEmailPage({
    super.key,
    required this.email,
    this.token,
  });

  @override
  State<ConfirmEmailPage> createState() => _ConfirmEmailPageState();
}

class _ConfirmEmailPageState extends State<ConfirmEmailPage> {
  @override
  void initState() {
    super.initState();

    // Si hay un token, intentar confirmar automáticamente
    if (widget.token != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _confirmEmailWithToken(widget.token!);
      });
    }
  }

  /// Confirma el email con el token proporcionado
  /// Implementa CA-005, CA-006 de HU-001
  void _confirmEmailWithToken(String token) {
    context.read<AuthBloc>().add(
          AuthEmailConfirmationRequested(token: token),
        );
  }

  /// Reenvía el email de confirmación
  /// Implementa CA-007 de HU-001
  void _resendConfirmationEmail() {
    context.read<AuthBloc>().add(
          AuthResendConfirmationRequested(email: widget.email),
        );
  }

  /// Navega a la página de login
  void _navigateToLogin() {
    Navigator.of(context).pushNamedAndRemoveUntil(
      '/login',
      (route) => false,
    );
  }

  /// Navega de vuelta al registro
  void _navigateToRegister() {
    Navigator.of(context).pushNamedAndRemoveUntil(
      '/register',
      (route) => false,
    );
  }

  /// Maneja los cambios de estado del AuthBloc
  void _handleAuthStateChanges(BuildContext context, AuthState state) {
    if (state is AuthEmailConfirmed) {
      // Email confirmado exitosamente
      _showSuccessSnackBar(state.message);
    } else if (state is AuthAwaitingApproval) {
      // Email confirmado pero necesita aprobación
      _showInfoSnackBar(state.message);
    } else if (state is AuthEmailConfirmationError) {
      // Error en confirmación
      _showErrorSnackBar(state.message);
    } else if (state is AuthConfirmationResent) {
      // Confirmación reenviada
      _showSuccessSnackBar(state.message);
    } else if (state is AuthResendConfirmationError) {
      // Error en reenvío
      _showErrorSnackBar(state.message);
    } else if (state is AuthConnectionError) {
      // Error de conexión
      _showErrorSnackBar(state.message);
    }
  }

  /// Muestra snackbar de éxito
  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: DesignColors.success,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  /// Muestra snackbar de información
  void _showInfoSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: DesignColors.info,
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  /// Muestra snackbar de error
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: DesignColors.error,
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: 'Cerrar',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignColors.surface,
      appBar: AppBar(
        title: const Text('Confirmar Email'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: DesignColors.onSurface,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _navigateToRegister,
        ),
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: _handleAuthStateChanges,
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            return SingleChildScrollView(
              padding: EdgeInsets.all(DesignSpacing.lg),
              child: _buildContent(state),
            );
          },
        ),
      ),
    );
  }

  /// Construye el contenido principal según el estado
  Widget _buildContent(AuthState state) {
    if (state is AuthEmailConfirmationLoading) {
      return _buildLoadingContent();
    } else if (state is AuthEmailConfirmed || state is AuthAwaitingApproval) {
      return _buildSuccessContent(state);
    } else if (state is AuthEmailConfirmationError) {
      return _buildErrorContent(state);
    } else if (state is AuthResendConfirmationLoading) {
      return _buildResendLoadingContent();
    } else if (state is AuthConfirmationResent) {
      return _buildResendSuccessContent(state);
    } else if (state is AuthResendConfirmationError) {
      return _buildResendErrorContent(state);
    } else {
      return _buildPendingContent();
    }
  }

  /// Contenido cuando está cargando la confirmación
  Widget _buildLoadingContent() {
    return EmailConfirmationPageContent(
      title: 'Confirmando Email',
      subtitle: 'Por favor espera mientras verificamos tu email...',
      isLoading: true,
      primaryButtonText: null,
      onPrimaryAction: null,
      secondaryButtonText: null,
      onSecondaryAction: null,
    );
  }

  /// Contenido cuando la confirmación fue exitosa
  Widget _buildSuccessContent(AuthState state) {
    String title = 'Email Confirmado';
    String subtitle = 'Tu email ha sido confirmado exitosamente.';

    if (state is AuthAwaitingApproval) {
      title = 'Email Confirmado';
      subtitle = 'Tu email ha sido confirmado exitosamente. Tu cuenta está esperando aprobación del administrador.';
    }

    return EmailConfirmationPageContent(
      title: title,
      subtitle: subtitle,
      isLoading: false,
      icon: Icons.check_circle,
      iconColor: DesignColors.success,
      primaryButtonText: 'Ir al Login',
      onPrimaryAction: _navigateToLogin,
      secondaryButtonText: null,
      onSecondaryAction: null,
    );
  }

  /// Contenido cuando hay error en la confirmación
  Widget _buildErrorContent(AuthEmailConfirmationError state) {
    String subtitle = state.message;
    bool canResend = true;

    // Personalizar mensaje según el tipo de error
    if (state.code == 'INVALID_TOKEN') {
      subtitle = 'El enlace de confirmación es inválido o ha expirado. Puedes solicitar un nuevo enlace.';
    } else if (state.code == 'ALREADY_CONFIRMED') {
      subtitle = 'Este email ya fue confirmado anteriormente. Puedes proceder al login.';
      canResend = false;
    }

    return EmailConfirmationPageContent(
      title: 'Error en Confirmación',
      subtitle: subtitle,
      isLoading: false,
      icon: Icons.error,
      iconColor: DesignColors.error,
      primaryButtonText: canResend ? 'Reenviar Confirmación' : 'Ir al Login',
      onPrimaryAction: canResend ? _resendConfirmationEmail : _navigateToLogin,
      secondaryButtonText: canResend ? 'Ir al Login' : 'Ir al Registro',
      onSecondaryAction: canResend ? _navigateToLogin : _navigateToRegister,
    );
  }

  /// Contenido cuando está cargando el reenvío
  Widget _buildResendLoadingContent() {
    return EmailConfirmationPageContent(
      title: 'Reenviando Confirmación',
      subtitle: 'Por favor espera mientras reenviamos el email de confirmación...',
      isLoading: true,
      primaryButtonText: null,
      onPrimaryAction: null,
      secondaryButtonText: null,
      onSecondaryAction: null,
    );
  }

  /// Contenido cuando el reenvío fue exitoso
  Widget _buildResendSuccessContent(AuthConfirmationResent state) {
    return EmailConfirmationPageContent(
      title: 'Email Reenviado',
      subtitle: 'Hemos reenviado el email de confirmación a ${state.email}. Revisa tu bandeja de entrada y carpeta de spam.',
      isLoading: false,
      icon: Icons.mark_email_read,
      iconColor: DesignColors.success,
      primaryButtonText: 'Ir al Login',
      onPrimaryAction: _navigateToLogin,
      secondaryButtonText: 'Reenviar Nuevamente',
      onSecondaryAction: _resendConfirmationEmail,
    );
  }

  /// Contenido cuando hay error en el reenvío
  Widget _buildResendErrorContent(AuthResendConfirmationError state) {
    String subtitle = state.message;
    bool canRetry = true;

    // Personalizar mensaje según el tipo de error
    if (state.code == 'EMAIL_NOT_FOUND') {
      subtitle = 'No se encontró una cuenta con este email. Verifica que el email sea correcto.';
      canRetry = false;
    } else if (state.code == 'ALREADY_CONFIRMED') {
      subtitle = 'Este email ya fue confirmado. Puedes proceder al login.';
      canRetry = false;
    } else if (state.code == 'TOO_MANY_REQUESTS') {
      subtitle = 'Has solicitado demasiados reenvíos. Por favor espera unos minutos antes de intentar nuevamente.';
      canRetry = false;
    }

    return EmailConfirmationPageContent(
      title: 'Error en Reenvío',
      subtitle: subtitle,
      isLoading: false,
      icon: Icons.error,
      iconColor: DesignColors.error,
      primaryButtonText: canRetry ? 'Reintentar' : 'Ir al Login',
      onPrimaryAction: canRetry ? _resendConfirmationEmail : _navigateToLogin,
      secondaryButtonText: canRetry ? 'Ir al Login' : 'Ir al Registro',
      onSecondaryAction: canRetry ? _navigateToLogin : _navigateToRegister,
    );
  }

  /// Contenido inicial pendiente de acción
  Widget _buildPendingContent() {
    return EmailConfirmationPageContent(
      title: 'Confirma tu Email',
      subtitle: 'Hemos enviado un email de confirmación a ${widget.email}. Haz clic en el enlace del email para confirmar tu cuenta. Si no lo encuentras, revisa tu carpeta de spam.',
      isLoading: false,
      icon: Icons.mark_email_unread,
      iconColor: DesignColors.info,
      primaryButtonText: 'Reenviar Email',
      onPrimaryAction: _resendConfirmationEmail,
      secondaryButtonText: 'Ir al Login',
      onSecondaryAction: _navigateToLogin,
    );
  }
}

/// Widget personalizado para mostrar instrucciones de confirmación
class EmailConfirmationInstructions extends StatelessWidget {
  final String email;
  final VoidCallback onResend;
  final bool isResending;

  const EmailConfirmationInstructions({
    super.key,
    required this.email,
    required this.onResend,
    this.isResending = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(DesignSpacing.lg),
      decoration: BoxDecoration(
        color: DesignColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: DesignColors.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: DesignColors.info,
                size: 20,
              ),
              SizedBox(width: DesignSpacing.sm),
              Text(
                'Instrucciones:',
                style: DesignTypography.subtitle2.copyWith(
                  fontWeight: FontWeight.w600,
                  color: DesignColors.info,
                ),
              ),
            ],
          ),
          SizedBox(height: DesignSpacing.sm),
          _buildInstruction(
            '1. Revisa tu bandeja de entrada en $email',
            Icons.email,
          ),
          SizedBox(height: DesignSpacing.xs),
          _buildInstruction(
            '2. Si no lo encuentras, revisa la carpeta de spam',
            Icons.folder_special,
          ),
          SizedBox(height: DesignSpacing.xs),
          _buildInstruction(
            '3. Haz clic en el enlace de confirmación',
            Icons.link,
          ),
          SizedBox(height: DesignSpacing.sm),
          Divider(color: DesignColors.outline.withOpacity(0.3)),
          SizedBox(height: DesignSpacing.sm),
          Row(
            children: [
              Icon(
                Icons.access_time,
                color: DesignColors.warning,
                size: 16,
              ),
              SizedBox(width: DesignSpacing.xs),
              Expanded(
                child: Text(
                  'El enlace expira en 24 horas',
                  style: DesignTypography.caption.copyWith(
                    color: DesignColors.warning,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInstruction(String text, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: DesignColors.textSecondary,
        ),
        SizedBox(width: DesignSpacing.xs),
        Expanded(
          child: Text(
            text,
            style: DesignTypography.body2.copyWith(
              color: DesignColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}