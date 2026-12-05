import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Paint-soft aurora blobs and paper dust. The animation is intentionally slow
/// (one full breath takes ~34 seconds) and disables itself when the platform
/// asks for reduced motion.
class AmbientBackground extends StatefulWidget {
  const AmbientBackground({super.key, required this.child});

  final Widget child;

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 34),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _controller.stop();
      _controller.value = 0.45;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(gradient: AppColors.pageGradient),
        ),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final t = Curves.easeInOut.transform(_controller.value);
            return Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  top: -130 + 24 * t,
                  left: -110 + 30 * t,
                  child: const _Aurora(
                    size: 360,
                    color: AppColors.lavender,
                    opacity: 0.28,
                  ),
                ),
                Positioned(
                  top: 180 - 18 * t,
                  right: -150 + 22 * t,
                  child: const _Aurora(
                    size: 420,
                    color: AppColors.blush,
                    opacity: 0.22,
                  ),
                ),
                Positioned(
                  bottom: -180 + 26 * t,
                  left: -80 - 18 * t,
                  child: const _Aurora(
                    size: 460,
                    color: AppColors.sage,
                    opacity: 0.16,
                  ),
                ),
              ],
            );
          },
        ),
        const Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _PaperDustPainter()),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _Aurora extends StatelessWidget {
  const _Aurora({
    required this.size,
    required this.color,
    required this.opacity,
  });

  final double size;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withOpacity(opacity),
              color.withOpacity(opacity * 0.38),
              color.withOpacity(0),
            ],
            stops: const [0, 0.55, 1],
          ),
        ),
      ),
    );
  }
}

class _PaperDustPainter extends CustomPainter {
  const _PaperDustPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(20240517);
    final paint = Paint();
    for (var i = 0; i < 46; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = 0.5 + random.nextDouble() * 1.4;
      paint.color = i.isEven
          ? Colors.white.withOpacity(0.28)
          : AppColors.lavenderDeep.withOpacity(0.06);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PaperDustPainter oldDelegate) => false;
}
