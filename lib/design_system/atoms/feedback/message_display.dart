/// Message Display Component
/// Atom component para mostrar mensajes de feedback consistentes
library;

import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/typography.dart';
import '../../tokens/spacing.dart';
import '../../tokens/borders.dart';

enum MessageType { success, error, warning, info }
enum MessageSize { small, medium, large }

class MessageDisplay extends StatelessWidget {
  final String message;
  final MessageType type;
  final MessageSize size;
  final bool showIcon;
  final bool isDismissible;
  final VoidCallback? onDismiss;
  final Widget? customIcon;

  const MessageDisplay({
    Key? key,
    required this.message,
    required this.type,
    this.size = MessageSize.medium,
    this.showIcon = true,
    this.isDismissible = false,
    this.onDismiss,
    this.customIcon,
  }) : super(key: key);

  Color get _backgroundColor {
    switch (type) {
      case MessageType.success:
        return DesignColors.success.withOpacity(0.1);
      case MessageType.error:
        return DesignColors.error.withOpacity(0.1);
      case MessageType.warning:
        return DesignColors.warning.withOpacity(0.1);
      case MessageType.info:
        return DesignColors.info.withOpacity(0.1);
    }
  }

  Color get _borderColor {
    switch (type) {
      case MessageType.success:
        return DesignColors.success;
      case MessageType.error:
        return DesignColors.error;
      case MessageType.warning:
        return DesignColors.warning;
      case MessageType.info:
        return DesignColors.info;
    }
  }

  Color get _iconColor {
    return _borderColor;
  }

  Color get _textColor {
    switch (type) {
      case MessageType.success:
        return DesignColors.success.withOpacity(0.8);
      case MessageType.error:
        return DesignColors.error.withOpacity(0.8);
      case MessageType.warning:
        return DesignColors.warning.withOpacity(0.8);
      case MessageType.info:
        return DesignColors.info.withOpacity(0.8);
    }
  }

  IconData get _defaultIcon {
    switch (type) {
      case MessageType.success:
        return Icons.check_circle_outline;
      case MessageType.error:
        return Icons.error_outline;
      case MessageType.warning:
        return Icons.warning_amber_outlined;
      case MessageType.info:
        return Icons.info_outline;
    }
  }

  EdgeInsets get _padding {
    switch (size) {
      case MessageSize.small:
        return EdgeInsets.symmetric(
          horizontal: DesignSpacing.sm,
          vertical: DesignSpacing.xs,
        );
      case MessageSize.medium:
        return EdgeInsets.symmetric(
          horizontal: DesignSpacing.md,
          vertical: DesignSpacing.sm,
        );
      case MessageSize.large:
        return EdgeInsets.symmetric(
          horizontal: DesignSpacing.lg,
          vertical: DesignSpacing.md,
        );
    }
  }

  double get _iconSize {
    switch (size) {
      case MessageSize.small:
        return 16.0;
      case MessageSize.medium:
        return 20.0;
      case MessageSize.large:
        return 24.0;
    }
  }

  TextStyle get _textStyle {
    switch (size) {
      case MessageSize.small:
        return DesignTypography.caption.copyWith(color: _textColor);
      case MessageSize.medium:
        return DesignTypography.body2.copyWith(color: _textColor);
      case MessageSize.large:
        return DesignTypography.body1.copyWith(color: _textColor);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: _padding,
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: DesignBorders.roundedMedium,
        border: Border.all(
          color: _borderColor.withOpacity(0.3),
          width: DesignBorders.widthThin,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showIcon) ...[
            Icon(
              customIcon != null ? (customIcon as Icon).icon : _defaultIcon,
              color: _iconColor,
              size: _iconSize,
            ),
            SizedBox(width: DesignSpacing.sm),
          ],
          Expanded(
            child: Text(
              message,
              style: _textStyle,
            ),
          ),
          if (isDismissible && onDismiss != null) ...[
            SizedBox(width: DesignSpacing.sm),
            GestureDetector(
              onTap: onDismiss,
              child: Icon(
                Icons.close,
                color: _iconColor,
                size: _iconSize,
              ),
            ),
          ],
        ],
      ),
    );
  }
}