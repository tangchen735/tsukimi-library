import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'soft_press.dart';

class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 24,
    this.onTap,
    this.onLongPress,
    this.color,
    this.borderColor,
    this.shadows = AppColors.softShadow,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? color;
  final Color? borderColor;
  final List<BoxShadow> shadows;

  @override
  Widget build(BuildContext context) {
    return SoftPress(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: radius,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color ?? AppColors.paper.withOpacity(0.86),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: borderColor ?? Colors.white.withOpacity(0.82),
          ),
          boxShadow: shadows,
        ),
        child: child,
      ),
    );
  }
}

class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.size = 42,
    this.iconSize = 19,
    this.dark = false,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final double size;
  final double iconSize;
  final bool dark;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Tooltip(
        message: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Ink(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: dark
                    ? Colors.black.withOpacity(0.34)
                    : Colors.white.withOpacity(0.62),
                border: Border.all(
                  color: dark
                      ? Colors.white.withOpacity(0.18)
                      : Colors.white.withOpacity(0.86),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1477658F),
                    blurRadius: 16,
                    offset: Offset(0, 7),
                  ),
                ],
              ),
              child: Icon(
                icon,
                size: iconSize,
                color: color ?? (dark ? Colors.white : AppColors.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
