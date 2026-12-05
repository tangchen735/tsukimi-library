import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/novel.dart';
import '../../../core/widgets/glass_panel.dart';

Future<void> showNovelSpineSheet(
  BuildContext context, {
  required Novel novel,
  VoidCallback? onOpenBook,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.ink.withOpacity(0.24),
    builder: (sheetContext) {
      return NovelSpineSheet(
        novel: novel,
        onOpenBook: onOpenBook == null
            ? null
            : () {
                Navigator.of(sheetContext).pop();
                Future.microtask(onOpenBook!);
              },
      );
    },
  );
}

class NovelSpineSheet extends StatelessWidget {
  const NovelSpineSheet({
    super.key,
    required this.novel,
    this.onOpenBook,
  });

  final Novel novel;
  final VoidCallback? onOpenBook;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.76;

    return Container(
      height: height.clamp(480.0, 700.0).toDouble(),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFBF5EE), Color(0xFFF1E9F5)],
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x3375658F),
            blurRadius: 40,
            offset: Offset(0, -10),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 38,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.inkFaint.withOpacity(0.30),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 16, 16, 10),
            child: Row(
              children: [
                const Icon(
                  Icons.view_in_ar_rounded,
                  size: 20,
                  color: AppColors.lavenderInk,
                ),
                const SizedBox(width: 8),
                const Text(
                  '立体书脊',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(width: 8),
                const GlassChip(
                  label: '3D · 本地',
                  foreground: AppColors.lavenderInk,
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                  color: AppColors.inkSoft,
                  tooltip: '关闭',
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment(0, -0.2),
                          radius: 1.1,
                          colors: [Color(0xFFF9F2EA), Color(0xFFE9DFF0)],
                        ),
                      ),
                    ),
                    Positioned(
                      top: -40,
                      right: -20,
                      child: Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              Colors.white.withOpacity(0.55),
                              Colors.white.withOpacity(0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    ModelViewer(
                      key: ValueKey<int>(novel.id),
                      src: 'assets/models/book_spine.glb',
                      alt: '《${novel.title}》的立体书脊',
                      backgroundColor: Colors.transparent,
                      autoRotate: true,
                      autoRotateDelay: 900,
                      rotationPerSecond: '9deg',
                      cameraControls: true,
                      disableZoom: true,
                      disablePan: true,
                      shadowIntensity: 0.35,
                      shadowSoftness: 0.8,
                      exposure: 1.05,
                      cameraOrbit: '32deg 74deg 2.2m',
                      fieldOfView: '36deg',
                      debugLogging: false,
                    ),
                    Positioned(
                      left: 16,
                      top: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.54),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.72),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.threesixty_rounded,
                              size: 13,
                              color: AppColors.lavenderInk,
                            ),
                            SizedBox(width: 5),
                            Text(
                              '拖动旋转',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: AppColors.lavenderInk,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 14,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  novel.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'serif',
                                    fontSize: 19,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${novel.displayAuthor} · ${novel.fileName}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: AppColors.inkSoft,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (onOpenBook != null)
                            FilledButton.tonalIcon(
                              onPressed: onOpenBook,
                              icon: const Icon(
                                Icons.menu_book_rounded,
                                size: 16,
                              ),
                              label: const Text('翻开'),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 40),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                ),
                                backgroundColor:
                                    Colors.white.withOpacity(0.62),
                                foregroundColor: AppColors.lavenderInk,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
            child: Row(
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 13,
                  color: AppColors.inkFaint,
                ),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    '书脊模型来自本地 assets，不加载任何网络资源。',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: AppColors.inkFaint,
                    ),
                  ),
                ),
                Text(
                  '${novel.chapterCount} 章',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
