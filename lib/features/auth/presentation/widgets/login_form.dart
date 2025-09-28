import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../../../../design_system/atoms/buttons/primary_button.dart';
import '../../../../design_system/atoms/inputs/text_field.dart';

/// Formulario de login con validaciones en tiempo real
/// Implementa CA-001, CA-002, CA-010 de HU-002
class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _rememberMe = false;

  // Estados de validación
  String? _emailError;
  String? _passwordError;
  bool _isFormValid = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthFieldValidation) {
          setState(() {
            _emailError = state.getFieldError('email');
            _passwordError = state.getFieldError('password');
            _isFormValid = _emailController.text.isNotEmpty &&
                          _passwordController.text.isNotEmpty &&
                          _emailError == null &&
                          _passwordError == null;
          });
        }
      },
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildEmailField(),
            const SizedBox(height: 16),
            _buildPasswordField(),
            const SizedBox(height: 16),
            _buildRememberMeCheckbox(),
            const SizedBox(height: 24),
            _buildLoginButton(),
          ],
        ),
      ),
    );
  }

  /// Campo de email con validación en tiempo real
  Widget _buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Email *',
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: Color(0xFF1976D2),
          ),
        ),
        const SizedBox(height: 8),
        CustomTextField(
          controller: _emailController,
          hintText: 'tu@email.com',
          type: TextFieldType.email,
          prefixIcon: const Icon(Icons.email_outlined),
          onChanged: _onEmailChanged,
          errorText: _emailError,
          textInputAction: TextInputAction.next,
        ),
      ],
    );
  }

  /// Campo de contraseña con validación
  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Contraseña *',
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: Color(0xFF1976D2),
          ),
        ),
        const SizedBox(height: 8),
        CustomTextField(
          controller: _passwordController,
          hintText: 'Tu contraseña',
          type: TextFieldType.password,
          prefixIcon: const Icon(Icons.lock_outlined),
          onChanged: _onPasswordChanged,
          errorText: _passwordError,
          textInputAction: TextInputAction.done,
          onSubmitted: _isFormValid ? (_) => _performLogin() : null,
        ),
      ],
    );
  }

  /// Checkbox "Recordarme" - CA-010 HU-002
  Widget _buildRememberMeCheckbox() {
    return Row(
      children: [
        Checkbox(
          value: _rememberMe,
          onChanged: (value) {
            setState(() {
              _rememberMe = value ?? false;
            });
          },
          activeColor: const Color(0xFF1976D2),
        ),
        Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                _rememberMe = !_rememberMe;
              });
            },
            child: const Text(
              'Recordarme (mantener sesión activa)',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Botón de login principal
  Widget _buildLoginButton() {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return PrimaryButton(
          text: 'Iniciar Sesión',
          onPressed: _isFormValid && !isLoading ? _performLogin : null,
          isLoading: isLoading,
          icon: const Icon(Icons.login),
        );
      },
    );
  }

  /// Maneja cambios en el email con validación en tiempo real
  void _onEmailChanged(String email) {
    // Debounce para evitar muchas validaciones
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted && _emailController.text == email) {
        context.read<AuthBloc>().add(
          AuthEmailValidationRequested(email: email),
        );
      }
    });
  }

  /// Maneja cambios en la contraseña con validación
  void _onPasswordChanged(String password) {
    // Validación inmediata para contraseña
    setState(() {
      if (password.isEmpty) {
        _passwordError = 'Contraseña es requerida';
      } else {
        _passwordError = null;
      }

      _updateFormValidity();
    });
  }

  /// Actualiza estado de validez del formulario
  void _updateFormValidity() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() {
      _isFormValid = email.isNotEmpty &&
                     password.isNotEmpty &&
                     _emailError == null &&
                     _passwordError == null &&
                     _isValidEmailFormat(email);
    });
  }

  /// Valida formato básico de email
  bool _isValidEmailFormat(String email) {
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    return emailRegex.hasMatch(email);
  }

  /// Ejecuta el login
  void _performLogin() {
    if (!_isFormValid) return;

    // Ocultar teclado
    FocusScope.of(context).unfocus();

    // Disparar evento de login
    context.read<AuthBloc>().add(
      AuthLoginRequested(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        rememberMe: _rememberMe,
      ),
    );
  }
}