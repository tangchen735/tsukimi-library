import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/novel_cover.dart';
import '../../../core/widgets/soft_card.dart';
import '../../../core/widgets/soft_press.dart';
import '../../../data/models/novel.dart';

class BookCard extends StatelessWidget {
  const BookCard({
    super.key,
    required this.novel,
    required this.onTap,
    required this.onShow3d,
  });

  final Novel novel;
  final VoidCallback onTap;
  final VoidCallback onShow3d;

  @override
  Widget build(BuildContext context) {
    return SoftPress(
      onTap: onTap,
      borderRadius: 26,
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: AppColors.paper.withOpacity(0.82),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: Colors.white.withOpacity(0.88)),
          boxShadow: AppColors.softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  NovelCover(
                    novel: novel,
                    borderRadius: const BorderRadius.all(Radius.circular(18)),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: _MiniAction(
                      icon: Icons.view_in_ar_rounded,
                      tooltip: '3D 书脊',
                      onTap: onShow3d,
                    ),
                  ),
                  if (novel.favorite)
                    const Positioned(
                      top: 8,
                      left: 8,
                      child: _RoundBadge(
                        icon: Icons.favorite_rounded,
                        color: AppColors.danger,
                      ),
                    ),
                  if (novel.hasVideo)
                    const Positioned(
                      left: 8,
                      bottom: 8,
                      child: _CoverLabel(
                        icon: Icons.play_arrow_rounded,
                        label: '短剧',
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    novel.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'serif',
                      fontSize: 14.5,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          novel.displayAuthor,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: AppColors.inkFaint,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        novel.hasStarted ? '${novel.percent}%' : '未读',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.lavenderInk,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: novel.percent / 100,
                      minHeight: 3,
                      backgroundColor: AppColors.lavenderSoft,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.lavender,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniAction extends StatelessWidget {
  const _MiniAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.76),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.9)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A4A4356),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, size: 15, color: AppColors.lavenderInk),
        ),
      ),
    );
  }
}

class _RoundBadge extends StatelessWidget {
  const _RoundBadge({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.76),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 12, color: color),
    );
  }
}

class _CoverLabel extends StatelessWidget {
  const _CoverLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(7, 4, 9, 4),
      decoration: BoxDecoration(
        color: AppColors.ink.withOpacity(0.55),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.white),
          const SizedBox(width: 2),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
