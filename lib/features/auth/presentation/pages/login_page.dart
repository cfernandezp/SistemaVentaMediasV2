import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/login_form.dart';
import '../widgets/login_header.dart';
import '../widgets/email_resend_dialog.dart';
import '../../../../design_system/templates/layouts/auth_layout_template.dart';

/// Página de Login que implementa HU-002: Login por Roles
/// Cumple todos los CA (Criterios de Aceptación) especificados
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  static const String routeName = '/login';

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormBuilderState>();
  bool _isLoading = false;
  String? _generalError;

  @override
  Widget build(BuildContext context) {
    return AuthLayoutTemplate(
      title: 'Iniciar Sesión',
      subtitle: 'Sistema de Venta de Medias',
      child: BlocConsumer<AuthBloc, AuthState>(
        listener: _handleAuthStateChange,
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const LoginHeader(),
                const SizedBox(height: 32),
                _buildLoginForm(context, state),
                const SizedBox(height: 24),
                _buildFooterLinks(context),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Construye el formulario de login según CA-001
  Widget _buildLoginForm(BuildContext context, AuthState state) {
    return FormBuilder(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Campo Email (CA-001)
          FormBuilderTextField(
            name: 'email',
            decoration: InputDecoration(
              labelText: 'Email *',
              hintText: 'ejemplo@email.com',
              prefixIcon: const Icon(Icons.email_outlined),
              errorText: _getFieldError('email', state),
              border: const OutlineInputBorder(),
            ),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(
                errorText: 'Email es requerido', // CA-002
              ),
              FormBuilderValidators.email(
                errorText: 'Formato de email inválido', // CA-002
              ),
            ]),
            onChanged: (value) {
              // Validación en tiempo real
              if (value != null && value.isNotEmpty) {
                context.read<AuthBloc>().add(
                  AuthEmailValidationRequested(email: value),
                );
              }
            },
          ),
          const SizedBox(height: 16),

          // Campo Contraseña (CA-001)
          FormBuilderTextField(
            name: 'password',
            decoration: InputDecoration(
              labelText: 'Contraseña *',
              hintText: 'Ingresa tu contraseña',
              prefixIcon: const Icon(Icons.lock_outlined),
              errorText: _getFieldError('password', state),
              border: const OutlineInputBorder(),
            ),
            obscureText: true,
            textInputAction: TextInputAction.done,
            validator: FormBuilderValidators.required(
              errorText: 'Contraseña es requerida', // CA-002
            ),
            onSubmitted: (_) => _handleLogin(context),
          ),
          const SizedBox(height: 16),

          // Checkbox "Recordarme" (CA-001, CA-010)
          FormBuilderCheckbox(
            name: 'rememberMe',
            title: const Text('Recordarme'),
            subtitle: const Text('Mantener sesión iniciada'),
            initialValue: false,
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(height: 24),

          // Mensaje de error general
          if (_generalError != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _generalError!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Botón "Iniciar Sesión" (CA-001)
          ElevatedButton(
            onPressed: _isLoading ? null : () => _handleLogin(context),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(
                    'Iniciar Sesión',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
          ),
        ],
      ),
    );
  }

  /// Construye los enlaces del footer según CA-001
  Widget _buildFooterLinks(BuildContext context) {
    return Column(
      children: [
        TextButton(
          onPressed: () {
            // TODO: Navegar a página de recuperación de contraseña (HU-004)
            Navigator.pushNamed(context, '/forgot-password');
          },
          child: const Text('¿Olvidaste tu contraseña?'),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('¿No tienes cuenta?'),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/register');
              },
              child: const Text('Regístrate'),
            ),
          ],
        ),
      ],
    );
  }

  /// Maneja el submit del formulario de login
  void _handleLogin(BuildContext context) {
    if (_formKey.currentState?.saveAndValidate() != true) {
      return;
    }

    final formData = _formKey.currentState!.value;
    final email = formData['email'] as String;
    final password = formData['password'] as String;
    final rememberMe = formData['rememberMe'] as bool? ?? false;

    // Disparar evento de login (CA-003)
    context.read<AuthBloc>().add(
      AuthLoginRequested(
        email: email.trim(),
        password: password,
        rememberMe: rememberMe,
      ),
    );
  }

  /// Maneja los cambios de estado del AuthBloc
  void _handleAuthStateChange(BuildContext context, AuthState state) {
    setState(() {
      _isLoading = state is AuthLoginLoading;
      _generalError = null;
    });

    if (state is AuthAuthenticated) {
      // Login exitoso - redirigir según rol (CA-003)
      _navigateToDashboard(context, state.user.dashboardRoute);
      _showSuccessMessage(context, state.successMessage);
    } else if (state is AuthLoginError) {
      // Error de login (CA-004, CA-005)
      setState(() {
        _generalError = state.message;
      });
    } else if (state is AuthAwaitingApproval) {
      // Usuario esperando aprobación (CA-007)
      setState(() {
        _generalError = state.message;
      });
    } else if (state is AuthAccountRejected) {
      // Usuario rechazado (CA-008)
      setState(() {
        _generalError = state.message;
      });
    } else if (state is AuthAccountSuspended) {
      // Usuario suspendido (CA-009)
      setState(() {
        _generalError = state.message;
      });
    } else if (state is AuthError) {
      // Error con email no verificado (CA-006)
      if (state.message.contains('confirmar tu email')) {
        _showEmailResendDialog(context);
      } else {
        setState(() {
          _generalError = state.message;
        });
      }
    } else if (state is AuthConnectionError) {
      // Error de conexión
      setState(() {
        _generalError = state.message;
      });
    }
  }

  /// Obtiene error específico de un campo
  String? _getFieldError(String field, AuthState state) {
    if (state is AuthFieldValidation) {
      return state.getFieldError(field);
    }
    return null;
  }

  /// Navega al dashboard según el rol del usuario (CA-003)
  void _navigateToDashboard(BuildContext context, String dashboardRoute) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      dashboardRoute,
      (route) => false, // Limpiar stack de navegación
    );
  }

  /// Muestra mensaje de éxito
  void _showSuccessMessage(BuildContext context, String? message) {
    if (message != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );
    }
  }

  /// Muestra diálogo para reenviar confirmación de email (CA-006)
  void _showEmailResendDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => EmailResendDialog(
        email: _formKey.currentState?.value['email'] as String? ?? '',
        onResend: (email) {
          context.read<AuthBloc>().add(
            AuthResendConfirmationRequested(email: email),
          );
        },
      ),
    );
  }
}