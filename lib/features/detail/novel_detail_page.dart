import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/soft_route.dart';
import '../../core/widgets/glass_panel.dart';
import '../../core/widgets/novel_cover.dart';
import '../../core/widgets/soft_card.dart';
import '../../data/library_controller.dart';
import '../../data/models/bookmark.dart';
import '../../data/models/novel.dart';
import '../bookshelf/widgets/novel_spine_sheet.dart';
import '../reader/reader_page.dart';
import '../video/video_page.dart';

enum _DetailAction { edit, delete }

enum _MaterialAction {
  bindCover,
  removeCover,
  bindVideo,
  removeVideo,
}

class NovelDetailPage extends StatefulWidget {
  const NovelDetailPage({
    super.key,
    required this.novelId,
    required this.initial,
  });

  final int novelId;
  final Novel initial;

  @override
  State<NovelDetailPage> createState() => _NovelDetailPageState();
}

class _NovelDetailPageState extends State<NovelDetailPage> {
  bool _binding = false;

  Novel _current(LibraryController controller) {
    return controller.byId(widget.novelId) ?? widget.initial;
  }

  void _openReader(
    Novel novel, {
    int? chapter,
    double? fraction,
    bool openBookmarks = false,
  }) {
    final controller = LibraryScope.read(context);
    Navigator.of(context).push(
      softRoute(
        ReaderPage(
          novel: novel,
          controller: controller,
          initialChapter: chapter,
          initialFraction: fraction,
          openBookmarksOnStart: openBookmarks,
        ),
      ),
    );
  }

  Future<void> _toggleFavorite() async {
    final controller = LibraryScope.read(context);
    await controller.toggleFavorite(widget.novelId);
  }

  Future<void> _bindCover() async {
    if (_binding) return;
    final controller = LibraryScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _binding = true);
    messenger.showSnackBar(
      const SnackBar(
        content: Text('正在把封面收进本地…'),
        duration: Duration(minutes: 1),
      ),
    );
    try {
      final updated = await controller.bindCover(widget.novelId);
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      if (updated) {
        messenger.showSnackBar(
          const SnackBar(content: Text('封面已经换好了')),
        );
      }
    } catch (_) {
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(content: Text('这张图片没能读进来，换一张试试')),
      );
    } finally {
      if (mounted) setState(() => _binding = false);
    }
  }

  Future<void> _bindVideo() async {
    if (_binding) return;
    final controller = LibraryScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _binding = true);
    messenger.showSnackBar(
      const SnackBar(
        content: Text('正在把短片复制到本地…'),
        duration: Duration(minutes: 1),
      ),
    );
    try {
      final updated = await controller.bindVideo(widget.novelId);
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      if (updated) {
        messenger.showSnackBar(
          const SnackBar(content: Text('本地短剧已经贴在这本书上了')),
        );
      }
    } catch (_) {
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(content: Text('短片没有读进来，请确认格式为 MP4')),
      );
    } finally {
      if (mounted) setState(() => _binding = false);
    }
  }

  Future<void> _removeCover() async {
    final controller = LibraryScope.read(context);
    await controller.removeCover(widget.novelId);
  }

  Future<void> _removeVideo() async {
    final controller = LibraryScope.read(context);
    await controller.removeVideo(widget.novelId);
  }

  Future<void> _editMeta(Novel novel) async {
    final titleController = TextEditingController(text: novel.title);
    final authorController = TextEditingController(text: novel.displayAuthor);
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('整理这本书'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                autofocus: true,
                maxLength: 60,
                decoration: const InputDecoration(
                  labelText: '书名',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: authorController,
                maxLength: 40,
                decoration: const InputDecoration(
                  labelText: '作者',
                  counterText: '',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('先不改'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('收好'),
            ),
          ],
        );
      },
    );

    if (result == true && mounted) {
      final controller = LibraryScope.read(context);
      await controller.updateMeta(
        widget.novelId,
        title: titleController.text,
        author: authorController.text,
      );
    }
    titleController.dispose();
    authorController.dispose();
  }

  Future<void> _confirmDelete(Novel novel) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('合上这本书？'),
          content: Text(
            '《${novel.title}》的阅读进度、书签，以及导入的封面和短剧都会从本机移除。原文件不会被删除。',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('再放一会儿'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.danger,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('移出书架'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && mounted) {
      final controller = LibraryScope.read(context);
      await controller.deleteNovel(widget.novelId);
      if (mounted) Navigator.of(context).pop();
    }
  }

  void _openVideo(Novel novel) {
    if (!novel.hasVideo) return;
    Navigator.of(context).push(
      softRoute(
        LocalVideoPage(
          title: novel.title,
          author: novel.displayAuthor,
          filePath: novel.videoPath!,
        ),
      ),
    );
  }

  Future<void> _showCoverPreview(Novel novel) async {
    await showDialog<void>(
      context: context,
      barrierColor: AppColors.ink.withOpacity(0.55),
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 36, vertical: 60),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: 2 / 3,
                child: NovelCover(
                  novel: novel,
                  borderRadius:
                      const BorderRadius.all(Radius.circular(24)),
                ),
              ),
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, size: 16),
                label: const Text('合上封面'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.black.withOpacity(0.28),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = LibraryScope.of(context);
    final novel = _current(controller);
    final bookmarks = novel.bookmarks;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: GlassIconButton(
              icon: Icons.arrow_back_rounded,
              label: '回到书架',
              size: 38,
              iconSize: 18,
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
        actions: [
          GlassIconButton(
            icon: novel.favorite
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            label: novel.favorite ? '取消收藏' : '收藏',
            size: 38,
            iconSize: 18,
            color: novel.favorite ? AppColors.danger : null,
            onTap: _toggleFavorite,
          ),
          const SizedBox(width: 8),
          PopupMenuButton<_DetailAction>(
            color: AppColors.paper,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            onSelected: (action) {
              switch (action) {
                case _DetailAction.edit:
                  _editMeta(novel);
                  break;
                case _DetailAction.delete:
                  _confirmDelete(novel);
                  break;
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: _DetailAction.edit,
                child: Text('整理书名与作者'),
              ),
              PopupMenuItem(
                value: _DetailAction.delete,
                child: Text(
                  '移出书架',
                  style: TextStyle(color: AppColors.danger),
                ),
              ),
            ],
            icon: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.62),
                border: Border.all(color: Colors.white.withOpacity(0.86)),
              ),
              child: const Icon(
                Icons.more_horiz_rounded,
                size: 19,
                color: AppColors.ink,
              ),
            ),
          ),
          const SizedBox(width: 14),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          _DetailBackdrop(novel: novel),
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.paddingOf(context).top + 72,
              20,
              48,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BookHeader(
                  novel: novel,
                  onShowSpine: () => showNovelSpineSheet(
                    context,
                    novel: novel,
                  ),
                )
                    .animate()
                    .fadeIn(duration: 600.ms)
                    .slideY(
                      begin: 0.05,
                      duration: 680.ms,
                      curve: Curves.easeOutCubic,
                    ),
                const SizedBox(height: 24),
                _ProgressPanel(
                  novel: novel,
                  onContinue: () => _openReader(novel),
                  onRestart: () => _openReader(
                    novel,
                    chapter: 0,
                    fraction: 0,
                  ),
                )
                    .animate(delay: 90.ms)
                    .fadeIn(duration: 600.ms)
                    .slideY(
                      begin: 0.04,
                      duration: 660.ms,
                      curve: Curves.easeOutCubic,
                    ),
                const SizedBox(height: 24),
                _SectionTitle(
                  title: '书籍素材',
                  hint: _binding ? '正在整理…' : '封面与本地短剧',
                ),
                const SizedBox(height: 11),
                _MaterialsPanel(
                  novel: novel,
                  onCoverTap: () => novel.hasCover
                      ? _showCoverPreview(novel)
                      : _bindCover(),
                  onVideoTap: () => novel.hasVideo
                      ? _openVideo(novel)
                      : _bindVideo(),
                  onAction: (action) {
                    switch (action) {
                      case _MaterialAction.bindCover:
                        _bindCover();
                        break;
                      case _MaterialAction.removeCover:
                        _removeCover();
                        break;
                      case _MaterialAction.bindVideo:
                        _bindVideo();
                        break;
                      case _MaterialAction.removeVideo:
                        _removeVideo();
                        break;
                    }
                  },
                ),
                const SizedBox(height: 24),
                _SectionTitle(
                  title: '书签',
                  hint: bookmarks.isEmpty
                      ? '在阅读页收藏喜欢的句子'
                      : '${bookmarks.length} 枚',
                  actionLabel: bookmarks.isEmpty ? null : '查看全部',
                  onAction: bookmarks.isEmpty
                      ? null
                      : () => _openReader(novel, openBookmarks: true),
                ),
                const SizedBox(height: 11),
                if (bookmarks.isEmpty)
                  const _EmptyBookmarks()
                else
                  ...bookmarks.take(3).map(
                        (bookmark) => Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: _BookmarkPreview(
                            bookmark: bookmark,
                            onTap: () => _openReader(
                              novel,
                              chapter: bookmark.chapterIndex,
                              fraction: bookmark.fraction,
                            ),
                          ),
                        ),
                      ),
                const SizedBox(height: 24),
                _SectionTitle(
                  title: '这本书',
                  hint: novel.fileLabel,
                ),
                const SizedBox(height: 11),
                _InfoPanel(novel: novel),
                const SizedBox(height: 26),
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 30,
                        height: 1,
                        color: AppColors.line,
                      ),
                      const SizedBox(height: 14),
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.lock_outline_rounded,
                            size: 11,
                            color: AppColors.inkFaint,
                          ),
                          SizedBox(width: 5),
                          Text(
                            '所有内容只留在这台设备上',
                            style: TextStyle(
                              fontSize: 9.5,
                              color: AppColors.inkFaint,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ],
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

class _DetailBackdrop extends StatelessWidget {
  const _DetailBackdrop({required this.novel});

  final Novel novel;

  @override
  Widget build(BuildContext context) {
    final path = novel.coverPath;
    final file = path != null && path.isNotEmpty ? File(path) : null;
    final hasCover = file != null && file.existsSync();

    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(gradient: AppColors.pageGradient),
          ),
          if (hasCover)
            Positioned(
              left: -40,
              right: -40,
              top: -80,
              height: 560,
              child: Opacity(
                opacity: 0.24,
                child: ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(sigmaX: 46, sigmaY: 46),
                  child: Image.file(
                    file!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.cream.withOpacity(0.30),
                    AppColors.cream.withOpacity(0.88),
                    AppColors.cream,
                  ],
                  stops: const [0, 0.42, 0.72],
                ),
              ),
            ),
          ),
          Positioned(
            top: 180,
            right: -90,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.lavender.withOpacity(0.16),
                    AppColors.lavender.withOpacity(0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 60,
            left: -100,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.blush.withOpacity(0.16),
                    AppColors.blush.withOpacity(0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookHeader extends StatelessWidget {
  const _BookHeader({required this.novel, required this.onShowSpine});

  final Novel novel;
  final VoidCallback onShowSpine;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 132,
          height: 192,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            boxShadow: AppColors.liftedShadow,
          ),
          child: Transform.rotate(
            angle: -0.018,
            child: NovelCover(
              novel: novel,
              borderRadius: const BorderRadius.all(Radius.circular(22)),
            ),
          ),
        ),
        const SizedBox(width: 17),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    const GlassChip(
                      icon: Icons.description_outlined,
                      label: '本地 TXT',
                    ),
                    if (novel.hasVideo)
                      const GlassChip(
                        icon: Icons.play_circle_outline_rounded,
                        label: '短剧',
                        foreground: AppColors.lavenderInk,
                      ),
                  ],
                ),
                const SizedBox(height: 11),
                Text(
                  novel.title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'serif',
                    fontSize: 26,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  novel.displayAuthor,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.inkSoft,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _MiniStat(
                      value: formatCharacterCount(novel.charCount),
                      label: '字数',
                    ),
                    const SizedBox(width: 15),
                    _MiniStat(
                      value: '${novel.chapterCount}',
                      label: '章节',
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                GestureDetector(
                  onTap: onShowSpine,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.48),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.70),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.view_in_ar_rounded,
                          size: 14,
                          color: AppColors.lavenderInk,
                        ),
                        SizedBox(width: 5),
                        Text(
                          '看看立体书脊',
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
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            color: AppColors.inkFaint,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _ProgressPanel extends StatelessWidget {
  const _ProgressPanel({
    required this.novel,
    required this.onContinue,
    required this.onRestart,
  });

  final Novel novel;
  final VoidCallback onContinue;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: 26,
      padding: const EdgeInsets.fromLTRB(18, 17, 18, 16),
      child: Column(
        children: [
          Row(
            children: [
              const Text(
                '阅读进度',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkSoft,
                ),
              ),
              const Spacer(),
              Text(
                '${novel.percent}%',
                style: const TextStyle(
                  fontFamily: 'serif',
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                  color: AppColors.lavenderInk,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: novel.percent / 100,
              minHeight: 6,
              backgroundColor: Colors.white.withOpacity(0.55),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.lavenderDeep,
              ),
            ),
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(
                child: Text(
                  novel.progressText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.5,
                    color: AppColors.inkSoft,
                  ),
                ),
              ),
              if (novel.hasStarted)
                TextButton(
                  onPressed: onRestart,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    foregroundColor: AppColors.inkFaint,
                    textStyle: const TextStyle(fontSize: 10.5),
                  ),
                  child: const Text('从头读'),
                ),
              const SizedBox(width: 5),
              FilledButton(
                onPressed: onContinue,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 17),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  textStyle: const TextStyle(fontSize: 12.5),
                ),
                child: Text(novel.hasStarted ? '继续阅读' : '开始阅读'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.hint,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String hint;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'serif',
            fontSize: 19,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            hint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 9.5,
              color: AppColors.inkFaint,
            ),
          ),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 30),
              padding: const EdgeInsets.symmetric(horizontal: 6),
              textStyle: const TextStyle(fontSize: 10.5),
            ),
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}

class _MaterialsPanel extends StatelessWidget {
  const _MaterialsPanel({
    required this.novel,
    required this.onCoverTap,
    required this.onVideoTap,
    required this.onAction,
  });

  final Novel novel;
  final VoidCallback onCoverTap;
  final VoidCallback onVideoTap;
  final ValueChanged<_MaterialAction> onAction;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      radius: 24,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      child: Column(
        children: [
          _MaterialRow(
            preview: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 44,
                height: 61,
                child: NovelCover(
                  novel: novel,
                  borderRadius:
                      const BorderRadius.all(Radius.circular(10)),
                ),
              ),
            ),
            title: '封面',
            subtitle: novel.hasCover ? '已绑定本地图片' : '使用月见默认封面',
            actionLabel: novel.hasCover ? '查看' : '绑定',
            onTap: onCoverTap,
            menuItems: [
              _MaterialAction.bindCover,
              if (novel.hasCover) _MaterialAction.removeCover,
            ],
            onSelected: onAction,
          ),
          const Divider(indent: 4, endIndent: 4),
          _MaterialRow(
            preview: Container(
              width: 44,
              height: 61,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF6D607F), Color(0xFF2D2738)],
                ),
              ),
              child: Icon(
                novel.hasVideo
                    ? Icons.play_arrow_rounded
                    : Icons.movie_creation_outlined,
                color: Colors.white.withOpacity(0.86),
                size: 22,
              ),
            ),
            title: '本地短剧',
            subtitle: novel.hasVideo ? '已绑定 MP4 · 点击播放' : '为故事贴一段本地短片',
            actionLabel: novel.hasVideo ? '播放' : '绑定',
            onTap: onVideoTap,
            menuItems: [
              _MaterialAction.bindVideo,
              if (novel.hasVideo) _MaterialAction.removeVideo,
            ],
            onSelected: onAction,
          ),
        ],
      ),
    );
  }
}

class _MaterialRow extends StatelessWidget {
  const _MaterialRow({
    required this.preview,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onTap,
    required this.menuItems,
    required this.onSelected,
  });

  final Widget preview;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onTap;
  final List<_MaterialAction> menuItems;
  final ValueChanged<_MaterialAction> onSelected;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
        child: Row(
          children: [
            preview,
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      height: 1.5,
                      color: AppColors.inkFaint,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.lavenderSoft.withOpacity(0.60),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                actionLabel,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.lavenderInk,
                ),
              ),
            ),
            PopupMenuButton<_MaterialAction>(
              padding: EdgeInsets.zero,
              iconSize: 18,
              icon: const Icon(
                Icons.more_vert_rounded,
                color: AppColors.inkFaint,
              ),
              onSelected: onSelected,
              itemBuilder: (context) => menuItems
                  .map(
                    (action) => PopupMenuItem<_MaterialAction>(
                      value: action,
                      child: Text(_materialLabel(action)),
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
        ),
      ),
    );
  }

  String _materialLabel(_MaterialAction action) {
    switch (action) {
      case _MaterialAction.bindCover:
        return '更换封面';
      case _MaterialAction.removeCover:
        return '移除封面';
      case _MaterialAction.bindVideo:
        return '更换短剧';
      case _MaterialAction.removeVideo:
        return '移除短剧';
    }
  }
}

class _EmptyBookmarks extends StatelessWidget {
  const _EmptyBookmarks();

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      radius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: const Row(
        children: [
          Icon(
            Icons.bookmark_border_rounded,
            size: 18,
            color: AppColors.lavenderInk,
          ),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              '读到心动的地方，点一下右上角的小书签。',
              style: TextStyle(
                fontSize: 11,
                height: 1.5,
                color: AppColors.inkSoft,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookmarkPreview extends StatelessWidget {
  const _BookmarkPreview({
    required this.bookmark,
    required this.onTap,
  });

  final Bookmark bookmark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      radius: 20,
      padding: const EdgeInsets.fromLTRB(15, 12, 12, 12),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AppColors.blushSoft.withOpacity(0.82),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.bookmark_rounded,
              size: 15,
              color: AppColors.danger,
            ),
          ),
          const SizedBox(width: 11),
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
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: AppColors.inkFaint,
          ),
        ],
      ),
    );
  }
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({required this.novel});

  final Novel novel;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      radius: 24,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          _InfoRow(label: '文件', value: novel.fileLabel),
          _InfoRow(label: '字数', value: formatCharacterCount(novel.charCount)),
          _InfoRow(label: '章节', value: '${novel.chapterCount} 章'),
          _InfoRow(label: '编码', value: _encodingLabel(novel.encoding)),
          _InfoRow(
            label: '导入',
            value: _dateLabel(novel.addedAt),
          ),
          _InfoRow(
            label: '最近阅读',
            value: novel.readingTimeText,
            last: true,
          ),
        ],
      ),
    );
  }

  String _encodingLabel(String encoding) {
    switch (encoding.toLowerCase()) {
      case 'utf8':
      case 'utf-8':
        return 'UTF-8';
      case 'utf16le':
        return 'UTF-16 LE';
      case 'utf16be':
        return 'UTF-16 BE';
      case 'gb18030':
      case 'gbk':
        return 'GB18030';
      default:
        return encoding.toUpperCase();
    }
  }

  String _dateLabel(DateTime value) {
    final local = value.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}.$month.$day';
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.last = false,
  });

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 66,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.inkFaint,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: AppColors.inkSoft,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!last) const Divider(height: 1),
      ],
    );
  }
}
