import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../design_system/molecules/forms/register_form.dart';
import '../../../../design_system/organisms/auth/register_page_content.dart';
import '../../../../design_system/tokens/colors.dart';
import '../../../../shared/theme/app_theme.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import 'confirm_email_page.dart';

/// Página de registro de usuario
/// Implementa HU-001: Registro de Alta al Sistema
/// CA-001: Formulario de Registro Exitoso
/// CA-002: Validaciones de Campos
/// CA-003: Registro Exitoso
/// CA-004: Email Duplicado
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Controllers para manejo de validaciones en tiempo real
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _fullNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _setupRealtimeValidations();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fullNameController.dispose();
    super.dispose();
  }

  /// Configura validaciones en tiempo real según CA-002
  void _setupRealtimeValidations() {
    // Validación de email en tiempo real
    _emailController.addListener(() {
      context.read<AuthBloc>().add(
            AuthEmailValidationRequested(email: _emailController.text),
          );
    });

    // Validación de contraseña en tiempo real
    _passwordController.addListener(() {
      context.read<AuthBloc>().add(
            AuthPasswordValidationRequested(password: _passwordController.text),
          );
    });

    // Validación de confirmación de contraseña en tiempo real
    _confirmPasswordController.addListener(() {
      context.read<AuthBloc>().add(
            AuthConfirmPasswordValidationRequested(
              password: _passwordController.text,
              confirmPassword: _confirmPasswordController.text,
            ),
          );
    });

    // Validación de nombre completo en tiempo real
    _fullNameController.addListener(() {
      context.read<AuthBloc>().add(
            AuthFullNameValidationRequested(fullName: _fullNameController.text),
          );
    });
  }

  /// Maneja el envío del formulario de registro
  /// Implementa CA-003 de HU-001
  void _handleRegisterSubmit(RegisterFormData formData) {
    context.read<AuthBloc>().add(
          AuthRegisterRequested(
            email: formData.email,
            password: formData.password,
            confirmPassword: formData.confirmPassword,
            nombreCompleto: formData.fullName,
          ),
        );
  }

  /// Navega a la página de login
  void _handleLoginNavigation() {
    Navigator.of(context).pushReplacementNamed('/login');
  }

  /// Maneja los diferentes estados del AuthBloc
  void _handleAuthStateChanges(BuildContext context, AuthState state) {
    if (state is AuthRegistrationSuccess) {
      // CA-003: Registro exitoso, navegar a página de confirmación
      _showSuccessAndNavigate(state.email, state.message);
    } else if (state is AuthRegistrationError) {
      // CA-004: Error en registro (ej. email duplicado)
      _showErrorSnackBar(state.message);
    } else if (state is AuthConnectionError) {
      // Error de conexión
      _showErrorSnackBar(state.message);
    }
  }

  /// Muestra mensaje de éxito y navega a página de confirmación
  void _showSuccessAndNavigate(String email, String message) {
    // Mostrar snackbar de éxito
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: DesignColors.success,
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );

    // Navegar a página de confirmación de email
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => ConfirmEmailPage(email: email),
      ),
    );
  }

  /// Muestra snackbar de error
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: DesignColors.error,
        duration: const Duration(seconds: 5),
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
        title: const Text('Registro'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: DesignColors.onSurface,
        centerTitle: true,
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: _handleAuthStateChanges,
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  _buildRegistrationForm(state),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Construye el formulario de registro con estados dinámicos
  Widget _buildRegistrationForm(AuthState state) {
    // Determinar si está cargando
    final isLoading = state is AuthRegisterLoading;

    // Obtener mensaje de error específico si existe
    String? errorMessage;
    if (state is AuthRegistrationError) {
      errorMessage = state.message;
    } else if (state is AuthConnectionError) {
      errorMessage = state.message;
    }

    // Construir el formulario usando el componente del Design System
    return RegisterForm(
      onSubmit: _handleRegisterSubmit,
      onLoginTap: _handleLoginNavigation,
      isLoading: isLoading,
      errorMessage: errorMessage,
      showPasswordRequirements: true,
    );
  }
}

/// Widget mejorado del formulario que integra con AuthBloc para validaciones
class AuthIntegratedRegisterForm extends StatefulWidget {
  final Function(RegisterFormData) onSubmit;
  final VoidCallback? onLoginTap;
  final bool isLoading;
  final String? errorMessage;

  const AuthIntegratedRegisterForm({
    super.key,
    required this.onSubmit,
    this.onLoginTap,
    this.isLoading = false,
    this.errorMessage,
  });

  @override
  State<AuthIntegratedRegisterForm> createState() =>
      _AuthIntegratedRegisterFormState();
}

class _AuthIntegratedRegisterFormState
    extends State<AuthIntegratedRegisterForm> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _fullNameController = TextEditingController();

  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();
  final _fullNameFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _setupRealtimeValidations();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fullNameController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    _fullNameFocusNode.dispose();
    super.dispose();
  }

  void _setupRealtimeValidations() {
    _emailController.addListener(() {
      context.read<AuthBloc>().add(
            AuthEmailValidationRequested(email: _emailController.text),
          );
    });

    _passwordController.addListener(() {
      context.read<AuthBloc>().add(
            AuthPasswordValidationRequested(password: _passwordController.text),
          );
    });

    _confirmPasswordController.addListener(() {
      context.read<AuthBloc>().add(
            AuthConfirmPasswordValidationRequested(
              password: _passwordController.text,
              confirmPassword: _confirmPasswordController.text,
            ),
          );
    });

    _fullNameController.addListener(() {
      context.read<AuthBloc>().add(
            AuthFullNameValidationRequested(fullName: _fullNameController.text),
          );
    });
  }

  void _handleSubmit() {
    final authBloc = context.read<AuthBloc>();

    // Verificar si el formulario es válido según el estado del bloc
    if (!authBloc.isRegistrationFormValid || widget.isLoading) {
      return;
    }

    final formData = RegisterFormData(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
      fullName: _fullNameController.text.trim(),
    );

    widget.onSubmit(formData);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        // Obtener errores de validación del estado
        Map<String, String?> fieldErrors = {};
        bool isFormValid = false;

        if (state is AuthFieldValidation) {
          fieldErrors = state.fieldErrors;
          isFormValid = state.isFormValid;
        }

        return RegisterPageContent(
          emailController: _emailController,
          passwordController: _passwordController,
          confirmPasswordController: _confirmPasswordController,
          fullNameController: _fullNameController,
          emailFocusNode: _emailFocusNode,
          passwordFocusNode: _passwordFocusNode,
          confirmPasswordFocusNode: _confirmPasswordFocusNode,
          fullNameFocusNode: _fullNameFocusNode,
          fieldErrors: fieldErrors,
          isFormValid: isFormValid,
          isLoading: widget.isLoading,
          errorMessage: widget.errorMessage,
          onSubmit: _handleSubmit,
          onLoginTap: widget.onLoginTap,
        );
      },
    );
  }
}