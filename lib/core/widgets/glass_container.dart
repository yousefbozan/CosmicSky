import 'package:flutter/material.dart';
import 'package:stardust/core/theme/theme.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color color;
  final Color borderColor;
  final double borderWidth;
  final List<BoxShadow>? shadows;

  const GlassContainer({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.borderRadius = 16.0,
    this.padding,
    this.margin,
    this.color = AppColors.glassBackground,
    this.borderColor = AppColors.glassBorder,
    this.borderWidth = 0.8,
    this.shadows,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: GlassConfig.decoration(
        color: color,
        borderRadius: borderRadius,
        borderColor: borderColor,
        borderWidth: borderWidth,
        shadows: shadows,
      ),
      child: GlassConfig.blur(
        borderRadius: borderRadius,
        child: Padding(
          padding: padding ?? const EdgeInsets.all(16.0),
          child: child,
        ),
      ),
    );
  }
}
