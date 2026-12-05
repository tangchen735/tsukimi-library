import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/models/novel.dart';
import '../theme/app_colors.dart';

class NovelCover extends StatelessWidget {
  const NovelCover({
    super.key,
    required this.novel,
    this.borderRadius = const BorderRadius.all(Radius.circular(22)),
    this.fit = BoxFit.cover,
  });

  final Novel novel;
  final BorderRadius borderRadius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final path = novel.coverPath;
    final file = path != null && path.isNotEmpty ? File(path) : null;
    final hasFile = file != null && file.existsSync();

    return Semantics(
      image: true,
      label: '《${novel.title}》封面',
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hasFile)
              Image.file(
                file!,
                fit: fit,
                filterQuality: FilterQuality.medium,
                gaplessPlayback: true,
                errorBuilder: (context, error, stackTrace) =>
                    _DefaultCover(novel: novel),
              )
            else
              _DefaultCover(novel: novel),
            const Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: _CoverSheenPainter()),
              ),
            ),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 9,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Colors.black.withOpacity(0.18),
                        Colors.white.withOpacity(0.22),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: borderRadius,
                    border: Border.all(
                      color: Colors.white.withOpacity(0.50),
                      width: 0.8,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DefaultCover extends StatelessWidget {
  const _DefaultCover({required this.novel});

  final Novel novel;

  @override
  Widget build(BuildContext context) {
    final seed = novel.id.abs();
    final base = AppColors.coverPalettes[seed % AppColors.coverPalettes.length];
    final title = novel.title.trim().isEmpty ? '未命名故事' : novel.title.trim();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite ? constraints.maxWidth : 160;
        final double scale = (width / 160).clamp(0.72, 1.5).toDouble();
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(base, Colors.white, 0.32)!,
                base,
                Color.lerp(base, AppColors.ink, 0.16)!,
              ],
              stops: const [0, 0.55, 1],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                right: -22 * scale,
                top: -19 * scale,
                child: Container(
                  width: 108 * scale,
                  height: 108 * scale,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.26),
                      width: 0.7,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 13 * scale,
                top: 16 * scale,
                child: Icon(
                  Icons.nightlight_round,
                  size: 18 * scale,
                  color: Colors.white.withOpacity(0.72),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _DefaultCoverPainter(seed: seed),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  18 * scale,
                  17 * scale,
                  14 * scale,
                  16 * scale,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TSUKIMI  ·  LIBRARY',
                      style: TextStyle(
                        color: AppColors.paper.withOpacity(0.72),
                        fontSize: 6.8 * scale,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      title,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 20 * scale,
                        height: 1.32,
                        fontWeight: FontWeight.w600,
                        color: AppColors.paper,
                        shadows: [
                          Shadow(
                            color: AppColors.ink.withOpacity(0.18),
                            blurRadius: 7,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 9 * scale),
                    Container(
                      width: 26 * scale,
                      height: 1.2,
                      color: Colors.white.withOpacity(0.58),
                    ),
                    SizedBox(height: 8 * scale),
                    Text(
                      novel.displayAuthor,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.paper.withOpacity(0.82),
                        fontSize: 9 * scale,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 18 * scale,
                bottom: 10 * scale,
                child: Text(
                  '月 见 藏 书',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.52),
                    fontSize: 6.5 * scale,
                    letterSpacing: 1.6,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DefaultCoverPainter extends CustomPainter {
  const _DefaultCoverPainter({required this.seed});

  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed);
    final paint = Paint()..style = PaintingStyle.stroke;
    final center = Offset(size.width * 0.82, size.height * 0.18);

    for (var i = 0; i < 3; i++) {
      paint
        ..color = Colors.white.withOpacity(0.09 - i * 0.018)
        ..strokeWidth = 0.7;
      canvas.drawCircle(center, size.width * (0.50 + i * 0.12), paint);
    }

    final dot = Paint();
    for (var i = 0; i < 18; i++) {
      dot.color = Colors.white.withOpacity(0.075 + random.nextDouble() * 0.06);
      final x = random.nextDouble() * size.width;
      final y = size.height * 0.42 + random.nextDouble() * size.height * 0.55;
      canvas.drawCircle(Offset(x, y), 0.5 + random.nextDouble() * 1.1, dot);
    }

    final leaf = Paint()
      ..color = Colors.white.withOpacity(0.10)
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(size.width * 0.12, size.height * 0.90)
      ..quadraticBezierTo(
        size.width * 0.36,
        size.height * 0.72,
        size.width * 0.48,
        size.height * 0.90,
      )
      ..quadraticBezierTo(
        size.width * 0.30,
        size.height * 0.86,
        size.width * 0.12,
        size.height * 0.90,
      );
    canvas.drawPath(path, leaf);
  }

  @override
  bool shouldRepaint(covariant _DefaultCoverPainter oldDelegate) =>
      oldDelegate.seed != seed;
}

class _CoverSheenPainter extends CustomPainter {
  const _CoverSheenPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withOpacity(0.18),
          Colors.transparent,
          Colors.black.withOpacity(0.08),
        ],
        stops: const [0, 0.42, 1],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
  }

  @override
  bool shouldRepaint(covariant _CoverSheenPainter oldDelegate) => false;
}
