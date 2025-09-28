/// Secondary Button Component
/// Atom component para botones secundarios consistentes
library;

import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/typography.dart';
import '../../tokens/spacing.dart';
import '../../tokens/borders.dart';
import '../../tokens/shadows.dart';
import '../../tokens/breakpoints.dart';

enum ButtonSize { small, medium, large }
enum ButtonState { normal, loading, disabled, pressed }

class SecondaryButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isDisabled;
  final ButtonSize size;
  final Widget? icon;
  final bool isIconButton;
  final double? width;
  final bool isFullWidth;

  const SecondaryButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.size = ButtonSize.medium,
    this.icon,
    this.isIconButton = false,
    this.width,
    this.isFullWidth = false,
  }) : super(key: key);

  @override
  State<SecondaryButton> createState() => _SecondaryButtonState();
}

class _SecondaryButtonState extends State<SecondaryButton> {
  bool _isPressed = false;

  ButtonState get _currentState {
    if (widget.isDisabled) return ButtonState.disabled;
    if (widget.isLoading) return ButtonState.loading;
    if (_isPressed) return ButtonState.pressed;
    return ButtonState.normal;
  }

  Color get _backgroundColor {
    switch (_currentState) {
      case ButtonState.disabled:
        return DesignColors.surface.withOpacity(0.3);
      case ButtonState.pressed:
        return DesignColors.surfaceHover;
      case ButtonState.loading:
        return DesignColors.surfaceHover;
      default:
        return DesignColors.surface;
    }
  }

  Color get _textColor {
    switch (_currentState) {
      case ButtonState.disabled:
        return DesignColors.textPrimary.withOpacity(0.3);
      default:
        return DesignColors.primary;
    }
  }

  Color get _borderColor {
    switch (_currentState) {
      case ButtonState.disabled:
        return DesignColors.primary.withOpacity(0.3);
      case ButtonState.pressed:
        return DesignColors.primaryPressed;
      default:
        return DesignColors.primary;
    }
  }

  List<BoxShadow> get _boxShadow {
    switch (_currentState) {
      case ButtonState.disabled:
        return DesignShadows.none;
      case ButtonState.pressed:
        return DesignShadows.buttonPressed;
      default:
        return DesignShadows.button;
    }
  }

  EdgeInsets get _padding {
    switch (widget.size) {
      case ButtonSize.small:
        return EdgeInsets.symmetric(
          horizontal: DesignSpacing.md,
          vertical: DesignSpacing.sm,
        );
      case ButtonSize.medium:
        return EdgeInsets.symmetric(
          horizontal: DesignSpacing.lg,
          vertical: DesignSpacing.md,
        );
      case ButtonSize.large:
        return EdgeInsets.symmetric(
          horizontal: DesignSpacing.xl,
          vertical: DesignSpacing.lg,
        );
    }
  }

  double get _height {
    switch (widget.size) {
      case ButtonSize.small:
        return 36.0;
      case ButtonSize.medium:
        return 44.0;
      case ButtonSize.large:
        return 52.0;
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
    switch (widget.size) {
      case ButtonSize.small:
        return DesignTypography.buttonText.copyWith(
          color: _textColor,
          fontSize: 12,
        );
      case ButtonSize.medium:
        return DesignTypography.buttonText.copyWith(
          color: _textColor,
        );
      case ButtonSize.large:
        return DesignTypography.buttonTextLarge.copyWith(
          color: _textColor,
        );
    }
  }

  double? get _buttonWidth {
    if (widget.isFullWidth) return double.infinity;
    if (widget.width != null) return widget.width;
    return null;
  }

  VoidCallback? get _onPressed {
    if (widget.isDisabled || widget.isLoading) return null;
    return widget.onPressed;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = MediaQuery.of(context).size.width;
        final responsiveHeight = DesignBreakpoints.getButtonHeight(screenWidth);
        final minWidth = DesignBreakpoints.getButtonMinWidth(screenWidth);

        return Container(
          width: _buttonWidth,
          height: widget.size == ButtonSize.medium ? responsiveHeight : _height,
          constraints: BoxConstraints(
            minWidth: minWidth,
          ),
          decoration: BoxDecoration(
            color: _backgroundColor,
            borderRadius: DesignBorders.roundedMedium,
            border: Border.all(
              color: _borderColor,
              width: DesignBorders.widthThin,
            ),
            boxShadow: _boxShadow,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _onPressed,
              onTapDown: (_) => setState(() => _isPressed = true),
              onTapUp: (_) => setState(() => _isPressed = false),
              onTapCancel: () => setState(() => _isPressed = false),
              borderRadius: DesignBorders.roundedMedium,
              child: Container(
                padding: _padding,
                child: _buildChild(),
              ),
            ),
          ),
        );
      },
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
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}