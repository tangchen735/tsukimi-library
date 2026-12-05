import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/bookmark.dart';
import 'reader_skin.dart';

class ReaderSettingsSheet extends StatelessWidget {
  const ReaderSettingsSheet({
    super.key,
    required this.fontSize,
    required this.lineHeight,
    required this.skin,
    required this.onFontSizeChanged,
    required this.onLineHeightChanged,
    required this.onSkinChanged,
    required this.onClose,
  });

  final double fontSize;
  final double lineHeight;
  final ReaderSkin skin;
  final ValueChanged<double> onFontSizeChanged;
  final ValueChanged<double> onLineHeightChanged;
  final ValueChanged<ReaderSkin> onSkinChanged;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFBF5EE), Color(0xFFF2EAF6)],
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.inkFaint.withOpacity(0.30),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Text(
                    '阅读设置',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: onClose,
                    icon: const Icon(Icons.close_rounded),
                    color: AppColors.inkSoft,
                    tooltip: '关闭',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 17,
                ),
                decoration: BoxDecoration(
                  color: skin.background,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: skin.divider),
                ),
                child: Text(
                  '月光落在书页上，故事也慢了下来。',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: fontSize,
                    height: lineHeight,
                    color: skin.text,
                    letterSpacing: 0.25,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  const Text(
                    '字号',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.inkSoft,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${fontSize.round()}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.lavenderInk,
                    ),
                  ),
                ],
              ),
              Slider(
                value: fontSize.clamp(15.0, 27.0).toDouble(),
                min: 15,
                max: 27,
                divisions: 12,
                onChanged: onFontSizeChanged,
              ),
              const SizedBox(height: 6),
              const Text(
                '行距',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkSoft,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final value in const [1.65, 1.9, 2.15])
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _ChoiceTile(
                          label: value.toStringAsFixed(2),
                          selected: (lineHeight - value).abs() < 0.01,
                          onTap: () => onLineHeightChanged(value),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                '纸张',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkSoft,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final item in ReaderSkin.values)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _SkinTile(
                          skin: item,
                          selected: skin == item,
                          onTap: () => onSkinChanged(item),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  '设置只影响这一次阅读，不会改动原文件。',
                  style: TextStyle(
                    fontSize: 9.5,
                    color: AppColors.inkFaint,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.lavenderSoft
              : Colors.white.withOpacity(0.46),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? AppColors.lavender.withOpacity(0.55)
                : Colors.white.withOpacity(0.70),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.lavenderInk : AppColors.inkSoft,
            ),
          ),
        ),
      ),
    );
  }
}

class _SkinTile extends StatelessWidget {
  const _SkinTile({
    required this.skin,
    required this.selected,
    required this.onTap,
  });

  final ReaderSkin skin;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
        decoration: BoxDecoration(
          color: skin.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? AppColors.lavenderDeep
                : skin.divider.withOpacity(0.75),
            width: selected ? 1.5 : 0.8,
          ),
        ),
        child: Column(
          children: [
            Text(
              '字',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 17,
                color: skin.text,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              skin.label,
              style: TextStyle(
                fontSize: 9.5,
                color: selected ? skin.accent : skin.muted,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BookmarksSheet extends StatelessWidget {
  const BookmarksSheet({
    super.key,
    required this.bookmarks,
    required this.currentChapterTitle,
    required this.onAdd,
    required this.onRemove,
    required this.onJump,
    required this.onClose,
  });

  final List<Bookmark> bookmarks;
  final String currentChapterTitle;
  final VoidCallback onAdd;
  final ValueChanged<Bookmark> onRemove;
  final ValueChanged<Bookmark> onJump;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.78,
      ),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFBF5EE), Color(0xFFF2EAF6)],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.inkFaint.withOpacity(0.30),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 12, 10),
              child: Row(
                children: [
                  const Text(
                    '书签',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${bookmarks.length} 枚',
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: AppColors.inkFaint,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: onClose,
                    icon: const Icon(Icons.close_rounded),
                    color: AppColors.inkSoft,
                    tooltip: '关闭',
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.bookmark_add_rounded, size: 17),
                  label: Text(
                    '收藏当前页 · $currentChapterTitle',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    textStyle: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: bookmarks.isEmpty
                  ? const _EmptyBookmarks()
                  : ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
                      itemCount: bookmarks.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final bookmark = bookmarks[index];
                        return _BookmarkTile(
                          bookmark: bookmark,
                          onTap: () => onJump(bookmark),
                          onRemove: () => onRemove(bookmark),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookmarkTile extends StatelessWidget {
  const _BookmarkTile({
    required this.bookmark,
    required this.onTap,
    required this.onRemove,
  });

  final Bookmark bookmark;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.fromLTRB(14, 12, 7, 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.50),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(0.72)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.blushSoft,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.bookmark_rounded,
                  size: 14,
                  color: AppColors.danger,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bookmark.quote,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'serif',
                        fontSize: 12.5,
                        height: 1.6,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${bookmark.chapterTitle} · ${bookmark.createdAtLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9,
                        color: AppColors.inkFaint,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline_rounded, size: 16),
                color: AppColors.inkFaint,
                tooltip: '删除书签',
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyBookmarks extends StatelessWidget {
  const _EmptyBookmarks();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(24, 30, 24, 40),
      child: Column(
        children: [
          Icon(
            Icons.bookmark_border_rounded,
            size: 34,
            color: AppColors.inkFaint,
          ),
          SizedBox(height: 12),
          Text(
            '还没有书签',
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 17,
              color: AppColors.inkSoft,
            ),
          ),
          SizedBox(height: 4),
          Text(
            '在喜欢的那一页，点一下「收藏当前页」。',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10.5, color: AppColors.inkFaint),
          ),
        ],
      ),
    );
  }
}
