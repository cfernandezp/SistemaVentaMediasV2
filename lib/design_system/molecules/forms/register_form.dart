/// Register Form Component
/// Molecule component para formulario de registro con validaciones
library;

import 'package:flutter/material.dart';
import '../../atoms/inputs/text_field.dart';
import '../../atoms/buttons/primary_button.dart';
import '../../atoms/buttons/text_button.dart';
import '../../atoms/feedback/message_display.dart';
import '../../tokens/colors.dart';
import '../../tokens/typography.dart';
import '../../tokens/spacing.dart';
import '../../tokens/breakpoints.dart';

class RegisterFormData {
  final String email;
  final String password;
  final String confirmPassword;
  final String fullName;

  RegisterFormData({
    required this.email,
    required this.password,
    required this.confirmPassword,
    required this.fullName,
  });

  bool get isValid {
    return email.isNotEmpty &&
        password.isNotEmpty &&
        confirmPassword.isNotEmpty &&
        fullName.isNotEmpty &&
        password == confirmPassword;
  }
}

class RegisterForm extends StatefulWidget {
  final Function(RegisterFormData) onSubmit;
  final VoidCallback? onLoginTap;
  final bool isLoading;
  final String? errorMessage;
  final bool showPasswordRequirements;

  const RegisterForm({
    Key? key,
    required this.onSubmit,
    this.onLoginTap,
    this.isLoading = false,
    this.errorMessage,
    this.showPasswordRequirements = true,
  }) : super(key: key);

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _fullNameController = TextEditingController();

  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();
  final _fullNameFocusNode = FocusNode();

  bool _isFormValid = false;
  Map<String, String?> _fieldErrors = {};

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_validateForm);
    _passwordController.addListener(_validateForm);
    _confirmPasswordController.addListener(_validateForm);
    _fullNameController.addListener(_validateForm);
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

  void _validateForm() {
    final newFieldErrors = <String, String?>{};

    // Validar email
    final email = _emailController.text;
    if (email.isEmpty) {
      newFieldErrors['email'] = 'Email es requerido';
    } else if (!_isValidEmail(email)) {
      newFieldErrors['email'] = 'Formato de email inválido';
    }

    // Validar contraseña
    final password = _passwordController.text;
    if (password.isEmpty) {
      newFieldErrors['password'] = 'Contraseña es requerida';
    } else if (password.length < 8) {
      newFieldErrors['password'] = 'Contraseña debe tener al menos 8 caracteres';
    }

    // Validar confirmación de contraseña
    final confirmPassword = _confirmPasswordController.text;
    if (confirmPassword.isEmpty) {
      newFieldErrors['confirmPassword'] = 'Confirmación de contraseña es requerida';
    } else if (password != confirmPassword) {
      newFieldErrors['confirmPassword'] = 'Las contraseñas no coinciden';
    }

    // Validar nombre completo
    final fullName = _fullNameController.text;
    if (fullName.isEmpty) {
      newFieldErrors['fullName'] = 'Nombre completo es requerido';
    } else if (fullName.trim().split(' ').length < 2) {
      newFieldErrors['fullName'] = 'Ingresa tu nombre completo';
    }

    final isValid = newFieldErrors.values.every((error) => error == null) &&
        email.isNotEmpty &&
        password.isNotEmpty &&
        confirmPassword.isNotEmpty &&
        fullName.isNotEmpty;

    setState(() {
      _fieldErrors = newFieldErrors;
      _isFormValid = isValid;
    });
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(email);
  }

  void _handleSubmit() {
    if (!_isFormValid || widget.isLoading) return;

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
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = MediaQuery.of(context).size.width;
        final formWidth = DesignBreakpoints.getFormWidth(screenWidth);

        return Center(
          child: Container(
            width: formWidth,
            padding: EdgeInsets.all(DesignSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(),
                  SizedBox(height: DesignSpacing.xxl),
                  if (widget.errorMessage != null) ...[
                    MessageDisplay(
                      message: widget.errorMessage!,
                      type: MessageType.error,
                    ),
                    SizedBox(height: DesignSpacing.lg),
                  ],
                  _buildEmailField(),
                  SizedBox(height: DesignSpacing.lg),
                  _buildPasswordField(),
                  SizedBox(height: DesignSpacing.lg),
                  _buildConfirmPasswordField(),
                  SizedBox(height: DesignSpacing.lg),
                  _buildFullNameField(),
                  if (widget.showPasswordRequirements) ...[
                    SizedBox(height: DesignSpacing.md),
                    _buildPasswordRequirements(),
                  ],
                  SizedBox(height: DesignSpacing.xxl),
                  _buildSubmitButton(),
                  SizedBox(height: DesignSpacing.lg),
                  _buildLoginLink(),
                ],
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
        Text(
          'Crear Cuenta',
          style: DesignTypography.h2,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: DesignSpacing.sm),
        Text(
          'Completa los datos para solicitar acceso al sistema',
          style: DesignTypography.body1.copyWith(
            color: DesignColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildEmailField() {
    return CustomTextField(
      label: 'Email',
      hintText: 'Ingresa tu email',
      type: TextFieldType.email,
      isRequired: true,
      controller: _emailController,
      focusNode: _emailFocusNode,
      errorText: _fieldErrors['email'],
      textInputAction: TextInputAction.next,
      onSubmitted: (_) => _passwordFocusNode.requestFocus(),
      prefixIcon: Icon(
        Icons.email_outlined,
        color: DesignColors.textSecondary,
        size: 20,
      ),
    );
  }

  Widget _buildPasswordField() {
    return CustomTextField(
      label: 'Contraseña',
      hintText: 'Ingresa tu contraseña',
      type: TextFieldType.password,
      isRequired: true,
      controller: _passwordController,
      focusNode: _passwordFocusNode,
      errorText: _fieldErrors['password'],
      textInputAction: TextInputAction.next,
      onSubmitted: (_) => _confirmPasswordFocusNode.requestFocus(),
      prefixIcon: Icon(
        Icons.lock_outlined,
        color: DesignColors.textSecondary,
        size: 20,
      ),
    );
  }

  Widget _buildConfirmPasswordField() {
    return CustomTextField(
      label: 'Confirmar Contraseña',
      hintText: 'Confirma tu contraseña',
      type: TextFieldType.password,
      isRequired: true,
      controller: _confirmPasswordController,
      focusNode: _confirmPasswordFocusNode,
      errorText: _fieldErrors['confirmPassword'],
      textInputAction: TextInputAction.next,
      onSubmitted: (_) => _fullNameFocusNode.requestFocus(),
      prefixIcon: Icon(
        Icons.lock_outlined,
        color: DesignColors.textSecondary,
        size: 20,
      ),
    );
  }

  Widget _buildFullNameField() {
    return CustomTextField(
      label: 'Nombre Completo',
      hintText: 'Ingresa tu nombre completo',
      type: TextFieldType.text,
      isRequired: true,
      controller: _fullNameController,
      focusNode: _fullNameFocusNode,
      errorText: _fieldErrors['fullName'],
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _handleSubmit(),
      prefixIcon: Icon(
        Icons.person_outlined,
        color: DesignColors.textSecondary,
        size: 20,
      ),
    );
  }

  Widget _buildPasswordRequirements() {
    final password = _passwordController.text;
    final hasMinLength = password.length >= 8;

    return Container(
      padding: EdgeInsets.all(DesignSpacing.sm),
      decoration: BoxDecoration(
        color: DesignColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Requisitos de contraseña:',
            style: DesignTypography.caption.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: DesignSpacing.xs),
          _buildRequirementItem(
            'Al menos 8 caracteres',
            hasMinLength,
          ),
        ],
      ),
    );
  }

  Widget _buildRequirementItem(String text, bool isValid) {
    return Row(
      children: [
        Icon(
          isValid ? Icons.check_circle : Icons.radio_button_unchecked,
          size: 16,
          color: isValid ? DesignColors.success : DesignColors.textSecondary,
        ),
        SizedBox(width: DesignSpacing.xs),
        Text(
          text,
          style: DesignTypography.caption.copyWith(
            color: isValid ? DesignColors.success : DesignColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return PrimaryButton(
      text: 'Registrarse',
      onPressed: _isFormValid ? _handleSubmit : null,
      isLoading: widget.isLoading,
      isDisabled: !_isFormValid,
      isFullWidth: true,
    );
  }

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '¿Ya tienes cuenta? ',
          style: DesignTypography.body2.copyWith(
            color: DesignColors.textSecondary,
          ),
        ),
        CustomTextButton(
          text: 'Inicia sesión',
          onPressed: widget.onLoginTap,
          size: ButtonSize.small,
          underline: true,
        ),
      ],
    );
  }
}