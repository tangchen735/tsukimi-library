import 'package:flutter/material.dart';
import 'package:glassmorphism/glassmorphism.dart';

import '../theme/app_colors.dart';

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.margin = EdgeInsets.zero,
    this.radius = 24,
    this.blur = 18,
    this.tint = Colors.white,
    this.borderWidth = 1,
    this.shadows = AppColors.softShadow,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double radius;
  final double blur;
  final Color tint;
  final double borderWidth;
  final List<BoxShadow> shadows;

  @override
  Widget build(BuildContext context) {
    return GlassmorphicContainer(
      margin: margin,
      padding: padding,
      borderRadius: radius,
      blur: blur,
      border: borderWidth,
      boxShadow: shadows,
      linearGradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          tint.withOpacity(0.64),
          tint.withOpacity(0.28),
          AppColors.lavenderMist.withOpacity(0.30),
        ],
        stops: const [0, 0.58, 1],
      ),
      borderGradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withOpacity(0.92),
          AppColors.lavender.withOpacity(0.30),
          Colors.white.withOpacity(0.55),
        ],
      ),
      child: child,
    );
  }
}

class GlassChip extends StatelessWidget {
  const GlassChip({
    super.key,
    required this.label,
    this.icon,
    this.foreground = AppColors.inkSoft,
    this.onTap,
  });

  final String label;
  final IconData? icon;
  final Color foreground;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foreground),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
              color: foreground,
            ),
          ),
        ],
      ),
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.48),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withOpacity(0.65)),
          ),
          child: content,
        ),
      ),
    );
  }
}
