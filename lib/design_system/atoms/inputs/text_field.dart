/// Custom Text Field Component
/// Atom component para inputs consistentes
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../tokens/colors.dart';
import '../../tokens/typography.dart';
import '../../tokens/spacing.dart';
import '../../tokens/borders.dart';

enum TextFieldState { normal, focused, error, disabled, success }
enum TextFieldType { text, email, password, number, phone }

class CustomTextField extends StatefulWidget {
  final String? label;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final String? initialValue;
  final TextFieldType type;
  final bool isRequired;
  final bool isEnabled;
  final int? maxLines;
  final int? maxLength;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final FormFieldValidator<String>? validator;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool showCounter;
  final bool autofocus;

  const CustomTextField({
    Key? key,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.initialValue,
    this.type = TextFieldType.text,
    this.isRequired = false,
    this.isEnabled = true,
    this.maxLines = 1,
    this.maxLength,
    this.textInputAction = TextInputAction.next,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.validator,
    this.controller,
    this.focusNode,
    this.prefixIcon,
    this.suffixIcon,
    this.showCounter = false,
    this.autofocus = false,
  }) : super(key: key);

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late FocusNode _focusNode;
  late TextEditingController _controller;
  bool _obscureText = false;
  bool _hasFocus = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _controller = widget.controller ?? TextEditingController();

    if (widget.initialValue != null) {
      _controller.text = widget.initialValue!;
    }

    _obscureText = widget.type == TextFieldType.password;

    _focusNode.addListener(_onFocusChange);
    _controller.addListener(_onTextChange);
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _hasFocus = _focusNode.hasFocus;
    });
  }

  void _onTextChange() {
    if (widget.onChanged != null) {
      widget.onChanged!(_controller.text);
    }

    // Validación en tiempo real
    if (widget.validator != null) {
      final error = widget.validator!(_controller.text);
      if (error != _errorText) {
        setState(() {
          _errorText = error;
        });
      }
    }
  }

  TextFieldState get _currentState {
    if (!widget.isEnabled) return TextFieldState.disabled;
    if (_errorText != null || widget.errorText != null) return TextFieldState.error;
    if (_hasFocus) return TextFieldState.focused;
    return TextFieldState.normal;
  }

  Color get _borderColor {
    switch (_currentState) {
      case TextFieldState.error:
        return DesignColors.inputBorderError;
      case TextFieldState.focused:
        return DesignColors.inputBorderFocus;
      case TextFieldState.disabled:
        return DesignColors.inputBorder.withOpacity(0.5);
      default:
        return DesignColors.inputBorder;
    }
  }

  Color get _backgroundColor {
    if (!widget.isEnabled) {
      return DesignColors.inputBackground.withOpacity(0.5);
    }
    return DesignColors.inputBackground;
  }

  TextInputType get _keyboardType {
    switch (widget.type) {
      case TextFieldType.email:
        return TextInputType.emailAddress;
      case TextFieldType.password:
        return TextInputType.visiblePassword;
      case TextFieldType.number:
        return TextInputType.number;
      case TextFieldType.phone:
        return TextInputType.phone;
      default:
        return TextInputType.text;
    }
  }

  List<TextInputFormatter> get _inputFormatters {
    switch (widget.type) {
      case TextFieldType.number:
        return [FilteringTextInputFormatter.digitsOnly];
      case TextFieldType.phone:
        return [FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s\(\)]'))];
      default:
        return [];
    }
  }

  Widget? get _buildSuffixIcon {
    if (widget.type == TextFieldType.password) {
      return IconButton(
        icon: Icon(
          _obscureText ? Icons.visibility : Icons.visibility_off,
          color: DesignColors.textSecondary,
          size: 20,
        ),
        onPressed: () {
          setState(() {
            _obscureText = !_obscureText;
          });
        },
        splashRadius: 20,
      );
    }
    return widget.suffixIcon;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          _buildLabel(),
          SizedBox(height: DesignSpacing.xs),
        ],
        _buildTextField(),
        if (_errorText != null || widget.errorText != null) ...[
          SizedBox(height: DesignSpacing.xs),
          _buildErrorText(),
        ],
        if (widget.helperText != null && _errorText == null && widget.errorText == null) ...[
          SizedBox(height: DesignSpacing.xs),
          _buildHelperText(),
        ],
      ],
    );
  }

  Widget _buildLabel() {
    return RichText(
      text: TextSpan(
        text: widget.label!,
        style: DesignTypography.inputLabel,
        children: widget.isRequired
            ? [
                TextSpan(
                  text: ' *',
                  style: DesignTypography.inputLabel.copyWith(
                    color: DesignColors.error,
                  ),
                ),
              ]
            : null,
      ),
    );
  }

  Widget _buildTextField() {
    return Container(
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: DesignBorders.roundedMedium,
        border: Border.all(
          color: _borderColor,
          width: _currentState == TextFieldState.focused ||
                  _currentState == TextFieldState.error
              ? DesignBorders.widthMedium
              : DesignBorders.widthThin,
        ),
      ),
      child: TextFormField(
        controller: _controller,
        focusNode: _focusNode,
        enabled: widget.isEnabled,
        autofocus: widget.autofocus,
        obscureText: _obscureText,
        keyboardType: _keyboardType,
        textInputAction: widget.textInputAction,
        maxLines: widget.maxLines,
        maxLength: widget.maxLength,
        inputFormatters: _inputFormatters,
        onTap: widget.onTap,
        onFieldSubmitted: widget.onSubmitted,
        style: DesignTypography.inputText.copyWith(
          color: widget.isEnabled
              ? DesignColors.textPrimary
              : DesignColors.textDisabled,
        ),
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: DesignTypography.inputHint,
          prefixIcon: widget.prefixIcon,
          suffixIcon: _buildSuffixIcon,
          contentPadding: EdgeInsets.symmetric(
            horizontal: DesignSpacing.inputPaddingHorizontal,
            vertical: DesignSpacing.inputPaddingVertical,
          ),
          border: InputBorder.none,
          counterText: widget.showCounter ? null : '',
        ),
      ),
    );
  }

  Widget _buildErrorText() {
    return Text(
      _errorText ?? widget.errorText!,
      style: DesignTypography.inputError,
    );
  }

  Widget _buildHelperText() {
    return Text(
      widget.helperText!,
      style: DesignTypography.inputHelper,
    );
  }
}