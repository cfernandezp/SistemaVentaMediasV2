/// Loading Indicator Component
/// Atom component para estados de carga consistentes
library;

import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/typography.dart';
import '../../tokens/spacing.dart';

enum LoadingSize { small, medium, large }
enum LoadingType { circular, linear, dots }

class LoadingIndicator extends StatefulWidget {
  final LoadingSize size;
  final LoadingType type;
  final String? message;
  final Color? color;
  final bool showMessage;

  const LoadingIndicator({
    Key? key,
    this.size = LoadingSize.medium,
    this.type = LoadingType.circular,
    this.message,
    this.color,
    this.showMessage = false,
  }) : super(key: key);

  @override
  State<LoadingIndicator> createState() => _LoadingIndicatorState();
}

class _LoadingIndicatorState extends State<LoadingIndicator>
    with TickerProviderStateMixin {
  late AnimationController _dotsController;
  late Animation<double> _dotsAnimation;

  @override
  void initState() {
    super.initState();
    _dotsController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    );
    _dotsAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _dotsController,
      curve: Curves.easeInOut,
    ));

    if (widget.type == LoadingType.dots) {
      _dotsController.repeat();
    }
  }

  @override
  void dispose() {
    _dotsController.dispose();
    super.dispose();
  }

  double get _indicatorSize {
    switch (widget.size) {
      case LoadingSize.small:
        return 16.0;
      case LoadingSize.medium:
        return 24.0;
      case LoadingSize.large:
        return 32.0;
    }
  }

  double get _strokeWidth {
    switch (widget.size) {
      case LoadingSize.small:
        return 2.0;
      case LoadingSize.medium:
        return 3.0;
      case LoadingSize.large:
        return 4.0;
    }
  }

  Color get _indicatorColor {
    return widget.color ?? DesignColors.primary;
  }

  TextStyle get _messageStyle {
    switch (widget.size) {
      case LoadingSize.small:
        return DesignTypography.caption;
      case LoadingSize.medium:
        return DesignTypography.body2;
      case LoadingSize.large:
        return DesignTypography.body1;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildIndicator(),
        if (widget.showMessage && widget.message != null) ...[
          SizedBox(height: DesignSpacing.sm),
          Text(
            widget.message!,
            style: _messageStyle,
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  Widget _buildIndicator() {
    switch (widget.type) {
      case LoadingType.circular:
        return _buildCircularIndicator();
      case LoadingType.linear:
        return _buildLinearIndicator();
      case LoadingType.dots:
        return _buildDotsIndicator();
    }
  }

  Widget _buildCircularIndicator() {
    return SizedBox(
      width: _indicatorSize,
      height: _indicatorSize,
      child: CircularProgressIndicator(
        strokeWidth: _strokeWidth,
        valueColor: AlwaysStoppedAnimation<Color>(_indicatorColor),
      ),
    );
  }

  Widget _buildLinearIndicator() {
    return SizedBox(
      width: _indicatorSize * 4,
      child: LinearProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(_indicatorColor),
        backgroundColor: _indicatorColor.withOpacity(0.2),
        minHeight: _strokeWidth,
      ),
    );
  }

  Widget _buildDotsIndicator() {
    return AnimatedBuilder(
      animation: _dotsAnimation,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final delay = index * 0.2;
            final progress = (_dotsAnimation.value - delay).clamp(0.0, 1.0);
            final scale = 0.5 + (0.5 * (1 - (progress - 0.5).abs() * 2));

            return Container(
              margin: EdgeInsets.symmetric(horizontal: DesignSpacing.xs / 2),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: _indicatorSize / 3,
                  height: _indicatorSize / 3,
                  decoration: BoxDecoration(
                    color: _indicatorColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}