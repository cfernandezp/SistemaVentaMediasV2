/// Enhanced Register Form Component
/// Molecule component para formulario de registro con validaciones mejoradas
/// Cumplimiento completo de CA-002 de HU-001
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

/// Enhanced Register Form con cumplimiento exacto de CA-002
class EnhancedRegisterForm extends StatefulWidget {
  final Function(RegisterFormData) onSubmit;
  final VoidCallback? onLoginTap;
  final bool isLoading;
  final String? errorMessage;
  final bool showPasswordRequirements;

  const EnhancedRegisterForm({
    Key? key,
    required this.onSubmit,
    this.onLoginTap,
    this.isLoading = false,
    this.errorMessage,
    this.showPasswordRequirements = true,
  }) : super(key: key);

  @override
  State<EnhancedRegisterForm> createState() => _EnhancedRegisterFormState();
}

class _EnhancedRegisterFormState extends State<EnhancedRegisterForm>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _fullNameController = TextEditingController();

  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();
  final _fullNameFocusNode = FocusNode();

  late AnimationController _validationController;
  late Animation<double> _validationAnimation;

  bool _isFormValid = false;
  Map<String, String?> _fieldErrors = {};
  Map<String, bool> _fieldTouched = {};

  @override
  void initState() {
    super.initState();

    _validationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _validationAnimation = CurvedAnimation(
      parent: _validationController,
      curve: Curves.easeInOut,
    );

    _emailController.addListener(() => _validateField('email'));
    _passwordController.addListener(() => _validateField('password'));
    _confirmPasswordController.addListener(() => _validateField('confirmPassword'));
    _fullNameController.addListener(() => _validateField('fullName'));

    _emailFocusNode.addListener(() => _onFocusChange('email'));
    _passwordFocusNode.addListener(() => _onFocusChange('password'));
    _confirmPasswordFocusNode.addListener(() => _onFocusChange('confirmPassword'));
    _fullNameFocusNode.addListener(() => _onFocusChange('fullName'));
  }

  @override
  void dispose() {
    _validationController.dispose();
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

  void _onFocusChange(String field) {
    setState(() {
      _fieldTouched[field] = true;
    });
  }

  void _validateField(String field) {
    final newFieldErrors = Map<String, String?>.from(_fieldErrors);

    switch (field) {
      case 'email':
        final email = _emailController.text;
        if (email.isEmpty) {
          newFieldErrors['email'] = 'Email es requerido';
        } else if (!_isValidEmail(email)) {
          newFieldErrors['email'] = 'Formato de email inválido';
        } else {
          newFieldErrors.remove('email');
        }
        break;

      case 'password':
        final password = _passwordController.text;
        if (password.isEmpty) {
          newFieldErrors['password'] = 'Contraseña es requerida';
        } else if (password.length < 8) {
          newFieldErrors['password'] = 'Contraseña debe tener al menos 8 caracteres';
        } else {
          newFieldErrors.remove('password');
        }
        // Re-validar confirmación si existe
        if (_confirmPasswordController.text.isNotEmpty) {
          _validateField('confirmPassword');
        }
        break;

      case 'confirmPassword':
        final confirmPassword = _confirmPasswordController.text;
        final password = _passwordController.text;
        if (confirmPassword.isEmpty) {
          newFieldErrors['confirmPassword'] = 'Confirmar Contraseña es requerida';
        } else if (password != confirmPassword) {
          newFieldErrors['confirmPassword'] = 'Las contraseñas no coinciden';
        } else {
          newFieldErrors.remove('confirmPassword');
        }
        break;

      case 'fullName':
        final fullName = _fullNameController.text;
        if (fullName.isEmpty) {
          newFieldErrors['fullName'] = 'Nombre completo es requerido';
        } else if (fullName.trim().split(' ').length < 2) {
          newFieldErrors['fullName'] = 'Ingresa nombre y apellido completos';
        } else {
          newFieldErrors.remove('fullName');
        }
        break;
    }

    final isValid = newFieldErrors.isEmpty &&
        _emailController.text.isNotEmpty &&
        _passwordController.text.isNotEmpty &&
        _confirmPasswordController.text.isNotEmpty &&
        _fullNameController.text.isNotEmpty;

    setState(() {
      _fieldErrors = newFieldErrors;
      _isFormValid = isValid;
    });

    // Animación de validación
    if (isValid) {
      _validationController.forward();
    } else {
      _validationController.reverse();
    }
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
                    SizedBox(height: DesignSpacing.sm),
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
      errorText: _fieldTouched['email'] == true ? _fieldErrors['email'] : null,
      textInputAction: TextInputAction.next,
      onSubmitted: (_) => _passwordFocusNode.requestFocus(),
      prefixIcon: Icon(
        Icons.email_outlined,
        color: _fieldErrors['email'] == null && _emailController.text.isNotEmpty
            ? DesignColors.success
            : DesignColors.textSecondary,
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
      errorText: _fieldTouched['password'] == true ? _fieldErrors['password'] : null,
      textInputAction: TextInputAction.next,
      onSubmitted: (_) => _confirmPasswordFocusNode.requestFocus(),
      prefixIcon: Icon(
        Icons.lock_outlined,
        color: _fieldErrors['password'] == null && _passwordController.text.isNotEmpty
            ? DesignColors.success
            : DesignColors.textSecondary,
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
      errorText: _fieldTouched['confirmPassword'] == true ? _fieldErrors['confirmPassword'] : null,
      textInputAction: TextInputAction.next,
      onSubmitted: (_) => _fullNameFocusNode.requestFocus(),
      prefixIcon: Icon(
        Icons.lock_outlined,
        color: _fieldErrors['confirmPassword'] == null && _confirmPasswordController.text.isNotEmpty
            ? DesignColors.success
            : DesignColors.textSecondary,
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
      errorText: _fieldTouched['fullName'] == true ? _fieldErrors['fullName'] : null,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _handleSubmit(),
      prefixIcon: Icon(
        Icons.person_outlined,
        color: _fieldErrors['fullName'] == null && _fullNameController.text.isNotEmpty
            ? DesignColors.success
            : DesignColors.textSecondary,
        size: 20,
      ),
    );
  }

  Widget _buildPasswordRequirements() {
    final password = _passwordController.text;
    final hasMinLength = password.length >= 8;
    final hasLetter = password.contains(RegExp(r'[a-zA-Z]'));
    final hasNumber = password.contains(RegExp(r'[0-9]'));

    // Mostrar solo si el campo tiene foco o tiene contenido
    final shouldShow = _passwordFocusNode.hasFocus || password.isNotEmpty;

    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      height: shouldShow ? null : 0,
      child: shouldShow ? AnimatedContainer(
        duration: Duration(milliseconds: 300),
        padding: EdgeInsets.all(DesignSpacing.sm),
        decoration: BoxDecoration(
          color: DesignColors.surfaceVariant,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: DesignColors.outline.withOpacity(0.5),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Requisitos de contraseña:',
              style: DesignTypography.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: DesignColors.textPrimary,
              ),
            ),
            SizedBox(height: DesignSpacing.xs),
            _buildRequirementItem('Al menos 8 caracteres', hasMinLength),
            SizedBox(height: DesignSpacing.xs / 2),
            _buildRequirementItem('Al menos una letra', hasLetter),
            SizedBox(height: DesignSpacing.xs / 2),
            _buildRequirementItem('Al menos un número', hasNumber),
          ],
        ),
      ) : SizedBox.shrink(),
    );
  }

  Widget _buildRequirementItem(String text, bool isValid) {
    final color = isValid ? DesignColors.success : DesignColors.textSecondary;

    return Row(
      children: [
        AnimatedSwitcher(
          duration: Duration(milliseconds: 200),
          child: Icon(
            isValid ? Icons.check_circle : Icons.radio_button_unchecked,
            key: ValueKey(isValid),
            size: 16,
            color: color,
          ),
        ),
        SizedBox(width: DesignSpacing.xs),
        Expanded(
          child: AnimatedDefaultTextStyle(
            duration: Duration(milliseconds: 200),
            style: DesignTypography.caption.copyWith(
              color: color,
              fontWeight: isValid ? FontWeight.w500 : FontWeight.normal,
            ),
            child: Text(text),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return ScaleTransition(
      scale: Tween<double>(begin: 0.95, end: 1.0).animate(_validationAnimation),
      child: PrimaryButton(
        text: 'Registrarse',
        onPressed: _isFormValid ? _handleSubmit : null,
        isLoading: widget.isLoading,
        isDisabled: !_isFormValid,
        isFullWidth: true,
      ),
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