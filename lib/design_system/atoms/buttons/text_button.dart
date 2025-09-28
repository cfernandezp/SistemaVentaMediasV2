/// Text Button Component
/// Atom component para botones de texto consistentes
library;

import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/typography.dart';
import '../../tokens/spacing.dart';
import '../../tokens/borders.dart';

enum ButtonSize { small, medium, large }
enum ButtonState { normal, loading, disabled, pressed }

class CustomTextButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isDisabled;
  final ButtonSize size;
  final Widget? icon;
  final bool isIconButton;
  final Color? textColor;
  final bool underline;

  const CustomTextButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.size = ButtonSize.medium,
    this.icon,
    this.isIconButton = false,
    this.textColor,
    this.underline = false,
  }) : super(key: key);

  @override
  State<CustomTextButton> createState() => _CustomTextButtonState();
}

class _CustomTextButtonState extends State<CustomTextButton> {
  bool _isPressed = false;
  bool _isHovered = false;

  ButtonState get _currentState {
    if (widget.isDisabled) return ButtonState.disabled;
    if (widget.isLoading) return ButtonState.loading;
    if (_isPressed) return ButtonState.pressed;
    return ButtonState.normal;
  }

  Color get _textColor {
    final baseColor = widget.textColor ?? DesignColors.primary;

    switch (_currentState) {
      case ButtonState.disabled:
        return baseColor.withOpacity(0.3);
      case ButtonState.pressed:
        return baseColor.withOpacity(0.8);
      default:
        return _isHovered ? baseColor.withOpacity(0.8) : baseColor;
    }
  }

  Color get _backgroundColor {
    if (_isHovered && _currentState == ButtonState.normal) {
      return DesignColors.surfaceHover;
    }
    return Colors.transparent;
  }

  EdgeInsets get _padding {
    switch (widget.size) {
      case ButtonSize.small:
        return EdgeInsets.symmetric(
          horizontal: DesignSpacing.sm,
          vertical: DesignSpacing.xs,
        );
      case ButtonSize.medium:
        return EdgeInsets.symmetric(
          horizontal: DesignSpacing.md,
          vertical: DesignSpacing.sm,
        );
      case ButtonSize.large:
        return EdgeInsets.symmetric(
          horizontal: DesignSpacing.lg,
          vertical: DesignSpacing.md,
        );
    }
  }

  double get _iconSize {
    switch (widget.size) {
      case ButtonSize.small:
        return 16.0;
      case ButtonSize.medium:
        return 20.0;
      case ButtonSize.large:
        return 24.0;
    }
  }

  TextStyle get _textStyle {
    final baseStyle = switch (widget.size) {
      ButtonSize.small => DesignTypography.buttonText.copyWith(fontSize: 12),
      ButtonSize.medium => DesignTypography.buttonText,
      ButtonSize.large => DesignTypography.buttonTextLarge,
    };

    return baseStyle.copyWith(
      color: _textColor,
      decoration: widget.underline ? TextDecoration.underline : null,
      decorationColor: _textColor,
    );
  }

  VoidCallback? get _onPressed {
    if (widget.isDisabled || widget.isLoading) return null;
    return widget.onPressed;
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Container(
        decoration: BoxDecoration(
          color: _backgroundColor,
          borderRadius: DesignBorders.roundedSmall,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _onPressed,
            onTapDown: (_) => setState(() => _isPressed = true),
            onTapUp: (_) => setState(() => _isPressed = false),
            onTapCancel: () => setState(() => _isPressed = false),
            borderRadius: DesignBorders.roundedSmall,
            child: Container(
              padding: _padding,
              child: _buildChild(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChild() {
    if (widget.isLoading) {
      return _buildLoadingContent();
    }

    if (widget.isIconButton && widget.icon != null) {
      return _buildIconContent();
    }

    if (widget.icon != null) {
      return _buildTextWithIconContent();
    }

    return _buildTextContent();
  }

  Widget _buildLoadingContent() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: _iconSize,
          width: _iconSize,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(_textColor),
          ),
        ),
        SizedBox(width: DesignSpacing.sm),
        Text(
          'Cargando...',
          style: _textStyle,
        ),
      ],
    );
  }

  Widget _buildIconContent() {
    return IconTheme(
      data: IconThemeData(
        color: _textColor,
        size: _iconSize,
      ),
      child: widget.icon!,
    );
  }

  Widget _buildTextWithIconContent() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        IconTheme(
          data: IconThemeData(
            color: _textColor,
            size: _iconSize,
          ),
          child: widget.icon!,
        ),
        SizedBox(width: DesignSpacing.sm),
        Text(
          widget.text,
          style: _textStyle,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildTextContent() {
    return Text(
      widget.text,
      style: _textStyle,
      textAlign: TextAlign.center,
    );
  }
}