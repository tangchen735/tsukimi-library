import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/soft_card.dart';
import '../../data/library_controller.dart';
import '../../data/models/bookmark.dart';
import '../../data/models/novel.dart';
import '../../data/services/chapter_parser.dart';
import '../../data/services/text_codec_service.dart';
import 'reader_chapter_view.dart';
import 'reader_sheets.dart';
import 'reader_skin.dart';

class ReaderPage extends StatefulWidget {
  const ReaderPage({
    super.key,
    required this.novel,
    required this.controller,
    this.initialChapter,
    this.initialFraction,
    this.openBookmarksOnStart = false,
  });

  final Novel novel;
  final LibraryController controller;
  final int? initialChapter;
  final double? initialFraction;
  final bool openBookmarksOnStart;

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage>
    with WidgetsBindingObserver {
  final TextCodecService _codec = const TextCodecService();
  final ChapterParser _parser = const ChapterParser();

  late Novel _novel;
  List<NovelChapter> _chapters = const [];
  String _fullText = '';

  bool _loading = true;
  String? _error;
  PageController? _pageController;

  int _currentChapter = 0;

  final Map<int, double> _chapterFractions = {};
  final Map<int, double> _seekFractions = {};
  final Map<int, int> _chapterVersions = {};
  final ValueNotifier<double> _overallProgress = ValueNotifier<double>(0);

  List<Bookmark> _bookmarks = [];
  Timer? _saveTimer;
  Timer? _chromeTimer;
  bool _saving = false;
  bool _savePending = false;
  bool _chromeVisible = true;
  bool _sheetOpen = false;
  bool _bookmarksOpened = false;

  double _fontSize = 18;
  double _lineHeight = 1.9;
  ReaderSkin _skin = ReaderSkin.rice;

  @override
  void initState() {
    super.initState();
    _novel = widget.novel;
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _saveTimer?.cancel();
    _chromeTimer?.cancel();
    _captureProgressToController();
    _pageController?.dispose();
    _overallProgress.dispose();
    SystemChrome.setSystemUIOverlayStyle(AppTheme.systemOverlay);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      unawaited(_saveNow());
    }
  }

  Future<void> _load() async {
    try {
      final file = File(_novel.filePath);
      if (!await file.exists()) {
        throw const FileSystemException('TXT 文件已经不在原来的位置了');
      }

      final decoded = await _codec.decodeFile(
        file,
        preferredEncoding: _novel.encoding,
      );
      final chapters = _parser.parse(decoded.text);
      if (chapters.isEmpty) {
        throw const FormatException('这本书里没有可以阅读的正文');
      }

      var chapter = widget.initialChapter ?? _novel.progressChapter;
      chapter = chapter.clamp(0, chapters.length - 1).toInt();
      var fraction = widget.initialFraction ??
          (widget.initialChapter != null ? 0.0 : _novel.progressFraction);
      fraction = fraction.clamp(0.0, 1.0).toDouble();

      if (!mounted) return;
      _pageController?.dispose();
      final pageController = PageController(initialPage: chapter);
      final initialProgress = ChapterParser.overallProgress(
        chapters,
        decoded.text.length,
        chapter,
        fraction,
      );

      setState(() {
        _fullText = decoded.text;
        _chapters = chapters;
        _pageController = pageController;
        _currentChapter = chapter;
        _chapterFractions[chapter] = fraction;
        _bookmarks = List<Bookmark>.of(_novel.bookmarks);
        _overallProgress.value = initialProgress;
        _loading = false;
        _error = null;
      });

      _scheduleChromeHide();
      if (widget.openBookmarksOnStart) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_bookmarksOpened) {
            _bookmarksOpened = true;
            _showBookmarks();
          }
        });
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = _readableError(error);
      });
    }
  }

  String _readableError(Object error) {
    if (error is FileSystemException) {
      return '找不到这本书的 TXT 文件。\n它可能被移动或删除了，请重新导入。';
    }
    if (error is FormatException) {
      return error.message;
    }
    return '书页暂时没有打开。\n请确认文件仍然存在，然后重试。';
  }

  void _retry() {
    setState(() {
      _loading = true;
      _error = null;
    });
    _load();
  }

  double _progressFor(int chapter, double fraction) {
    return ChapterParser.overallProgress(
      _chapters,
      _fullText.length,
      chapter,
      fraction,
    );
  }

  void _onPageChanged(int index) {
    final fraction = _chapterFractions[index] ?? 0.0;
    setState(() => _currentChapter = index);
    _overallProgress.value = _progressFor(index, fraction);
    _scheduleSave();
    _scheduleChromeHide();
  }

  void _onChapterFraction(int index, double fraction) {
    _chapterFractions[index] = fraction;
    if (index == _currentChapter) {
      _overallProgress.value = _progressFor(index, fraction);
      _scheduleSave();
    }
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 850), _saveNow);
  }

  Future<void> _saveNow() async {
    if (_loading || _chapters.isEmpty) return;
    if (_saving) {
      _savePending = true;
      return;
    }

    _saving = true;
    do {
      _savePending = false;
      final chapterIndex = _currentChapter;
      final chapter = _chapters[chapterIndex];
      final fraction =
          (_chapterFractions[chapterIndex] ?? 0).clamp(0.0, 1.0).toDouble();
      final percent = _progressFor(chapterIndex, fraction);
      try {
        await widget.controller.saveProgress(
          id: _novel.id,
          chapter: chapterIndex,
          chapterTitle: chapter.title,
          fraction: fraction,
          overallPercent: percent,
        );
      } catch (_) {
        // A failed autosave must not interrupt reading.
      }
    } while (_savePending && mounted);
    _saving = false;
  }

  void _captureProgressToController() {
    if (_loading || _chapters.isEmpty) return;
    final chapterIndex = _currentChapter;
    final chapter = _chapters[chapterIndex];
    final fraction =
        (_chapterFractions[chapterIndex] ?? 0).clamp(0.0, 1.0).toDouble();
    unawaited(
      widget.controller.saveProgress(
        id: _novel.id,
        chapter: chapterIndex,
        chapterTitle: chapter.title,
        fraction: fraction,
        overallPercent: _progressFor(chapterIndex, fraction),
      ),
    );
  }

  Future<void> _closeReader() async {
    await _saveNow();
    if (mounted) Navigator.of(context).maybePop();
  }

  void _toggleChrome() {
    if (_sheetOpen) return;
    setState(() => _chromeVisible = !_chromeVisible);
    if (_chromeVisible) {
      _scheduleChromeHide();
    } else {
      _chromeTimer?.cancel();
    }
  }

  void _revealChrome() {
    if (!_chromeVisible) {
      setState(() => _chromeVisible = true);
    }
    _scheduleChromeHide();
  }

  void _scheduleChromeHide() {
    _chromeTimer?.cancel();
    _chromeTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && _chromeVisible && !_sheetOpen) {
        setState(() => _chromeVisible = false);
      }
    });
  }

  Future<void> _goToChapter(int index) async {
    if (index < 0 || index >= _chapters.length) return;
    final controller = _pageController;
    if (controller != null && controller.hasClients) {
      await controller.animateToPage(
        index,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    }
    _revealChrome();
  }

  Future<void> _showSettings() async {
    _sheetOpen = true;
    _chromeTimer?.cancel();
    if (!_chromeVisible) {
      setState(() => _chromeVisible = true);
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return ReaderSettingsSheet(
              fontSize: _fontSize,
              lineHeight: _lineHeight,
              skin: _skin,
              onFontSizeChanged: (value) {
                setState(() => _fontSize = value);
                setSheetState(() {});
              },
              onLineHeightChanged: (value) {
                setState(() => _lineHeight = value);
                setSheetState(() {});
              },
              onSkinChanged: (value) {
                setState(() => _skin = value);
                setSheetState(() {});
              },
              onClose: () => Navigator.of(sheetContext).pop(),
            );
          },
        );
      },
    );
    if (!mounted) return;
    _sheetOpen = false;
    _scheduleChromeHide();
  }

  Bookmark? _makeBookmark() {
    if (_chapters.isEmpty) return null;
    final chapter = _chapters[_currentChapter];
    final fraction =
        (_chapterFractions[_currentChapter] ?? 0).clamp(0.0, 1.0).toDouble();
    return Bookmark(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      chapterIndex: _currentChapter,
      chapterTitle: chapter.title,
      fraction: fraction,
      quote: chapter.quoteAt(fraction),
      createdAt: DateTime.now(),
    );
  }

  Future<Bookmark?> _addBookmark({bool notify = true}) async {
    final bookmark = _makeBookmark();
    if (bookmark == null) return null;
    setState(() {
      _bookmarks = [bookmark, ..._bookmarks];
    });
    await widget.controller.saveBookmarks(_novel.id, _bookmarks);
    if (mounted && notify) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('这一页已经夹上书签了')),
      );
    }
    return bookmark;
  }

  Future<void> _removeBookmark(Bookmark bookmark) async {
    setState(() {
      _bookmarks =
          _bookmarks.where((item) => item.id != bookmark.id).toList();
    });
    await widget.controller.saveBookmarks(_novel.id, _bookmarks);
  }

  void _jumpToBookmark(Bookmark bookmark) {
    final index = bookmark.chapterIndex.clamp(0, _chapters.length - 1).toInt();
    final fraction = bookmark.fraction.clamp(0.0, 1.0).toDouble();
    setState(() {
      _chapterVersions[index] = (_chapterVersions[index] ?? 0) + 1;
      _seekFractions[index] = fraction;
      _chapterFractions[index] = fraction;
      _currentChapter = index;
      _overallProgress.value = _progressFor(index, fraction);
    });
    final pageController = _pageController;
    if (pageController != null && pageController.hasClients) {
      pageController.jumpToPage(index);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pageController != null && _pageController!.hasClients) {
          _pageController!.jumpToPage(index);
        }
      });
    }
    _revealChrome();
    _scheduleSave();
  }

  Future<void> _showBookmarks() async {
    if (_chapters.isEmpty) return;
    _sheetOpen = true;
    _chromeTimer?.cancel();
    if (!_chromeVisible) {
      setState(() => _chromeVisible = true);
    }
    var local = List<Bookmark>.of(_bookmarks);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return BookmarksSheet(
              bookmarks: local,
              currentChapterTitle: _chapters[_currentChapter].title,
              onAdd: () async {
                final bookmark = await _addBookmark(notify: false);
                if (bookmark == null) return;
                setSheetState(() {
                  local = [bookmark, ...local];
                });
              },
              onRemove: (bookmark) async {
                await _removeBookmark(bookmark);
                setSheetState(() {
                  local =
                      local.where((item) => item.id != bookmark.id).toList();
                });
              },
              onJump: (bookmark) {
                Navigator.of(sheetContext).pop();
                _jumpToBookmark(bookmark);
              },
              onClose: () => Navigator.of(sheetContext).pop(),
            );
          },
        );
      },
    );
    if (!mounted) return;
    _sheetOpen = false;
    _scheduleChromeHide();
  }

  SystemUiOverlayStyle get _systemStyle {
    if (_skin.isDark) {
      return SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: _skin.background,
        systemNavigationBarIconBrightness: Brightness.light,
      );
    }
    return AppTheme.systemOverlay.copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: _skin.background,
      systemNavigationBarIconBrightness: Brightness.dark,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          unawaited(_saveNow());
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: _systemStyle,
        child: Scaffold(
          backgroundColor: _skin.background,
          body: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return _ReaderLoading(skin: _skin);
    }
    if (_error != null) {
      return _ReaderError(
        message: _error!,
        onRetry: _retry,
        onClose: () => Navigator.of(context).maybePop(),
      );
    }
    if (_chapters.isEmpty || _pageController == null) {
      return _ReaderError(
        message: '这本书还没有可以铺开的内容。',
        onRetry: _retry,
        onClose: () => Navigator.of(context).maybePop(),
      );
    }

    final chapter = _chapters[_currentChapter];

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggleChrome,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: PageView.builder(
              controller: _pageController,
              physics: const BouncingScrollPhysics(),
              onPageChanged: _onPageChanged,
              itemCount: _chapters.length,
              itemBuilder: (context, index) {
                final version = _chapterVersions[index] ?? 0;
                final double initial = _seekFractions[index] ??
                    _chapterFractions[index] ??
                    0.0;
                return ReaderChapterView(
                  key: ValueKey<String>('reader-$index-$version'),
                  chapter: _chapters[index],
                  initialFraction: initial,
                  fontSize: _fontSize,
                  lineHeight: _lineHeight,
                  skin: _skin,
                  onFractionChanged: (fraction) =>
                      _onChapterFraction(index, fraction),
                );
              },
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              ignoring: !_chromeVisible,
              child: AnimatedOpacity(
                opacity: _chromeVisible ? 1 : 0,
                duration: const Duration(milliseconds: 230),
                curve: Curves.easeOut,
                child: _ReaderTopBar(
                  skin: _skin,
                  chapterTitle: chapter.title,
                  chapterLabel: '第 ${_currentChapter + 1} / ${_chapters.length} 章',
                  onBack: _closeReader,
                  onBookmarks: _showBookmarks,
                  onSettings: _showSettings,
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              ignoring: !_chromeVisible,
              child: AnimatedOpacity(
                opacity: _chromeVisible ? 1 : 0,
                duration: const Duration(milliseconds: 230),
                curve: Curves.easeOut,
                child: _ReaderBottomBar(
                  skin: _skin,
                  progress: _overallProgress,
                  chapterIndex: _currentChapter,
                  chapterCount: _chapters.length,
                  onPrevious: _currentChapter > 0
                      ? () => _goToChapter(_currentChapter - 1)
                      : null,
                  onNext: _currentChapter < _chapters.length - 1
                      ? () => _goToChapter(_currentChapter + 1)
                      : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReaderTopBar extends StatelessWidget {
  const _ReaderTopBar({
    required this.skin,
    required this.chapterTitle,
    required this.chapterLabel,
    required this.onBack,
    required this.onBookmarks,
    required this.onSettings,
  });

  final ReaderSkin skin;
  final String chapterTitle;
  final String chapterLabel;
  final VoidCallback onBack;
  final VoidCallback onBookmarks;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            skin.chromeTint,
            skin.chromeTint.withOpacity(0.92),
            skin.chromeTint.withOpacity(0),
          ],
          stops: const [0, 0.68, 1],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 7, 12, 22),
          child: Row(
            children: [
              GlassIconButton(
                icon: Icons.arrow_back_rounded,
                label: '退出阅读',
                size: 38,
                iconSize: 18,
                dark: skin.isDark,
                onTap: onBack,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chapterTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: skin.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      chapterLabel,
                      style: TextStyle(
                        fontSize: 9,
                        letterSpacing: 0.4,
                        color: skin.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GlassIconButton(
                icon: Icons.bookmark_border_rounded,
                label: '书签',
                size: 38,
                iconSize: 18,
                dark: skin.isDark,
                onTap: onBookmarks,
              ),
              const SizedBox(width: 7),
              GlassIconButton(
                icon: Icons.text_fields_rounded,
                label: '阅读设置',
                size: 38,
                iconSize: 18,
                dark: skin.isDark,
                onTap: onSettings,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReaderBottomBar extends StatelessWidget {
  const _ReaderBottomBar({
    required this.skin,
    required this.progress,
    required this.chapterIndex,
    required this.chapterCount,
    required this.onPrevious,
    required this.onNext,
  });

  final ReaderSkin skin;
  final ValueListenable<double> progress;
  final int chapterIndex;
  final int chapterCount;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            skin.chromeTint,
            skin.chromeTint.withOpacity(0.92),
            skin.chromeTint.withOpacity(0),
          ],
          stops: const [0, 0.66, 1],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 10),
          child: ValueListenableBuilder<double>(
            valueListenable: progress,
            builder: (context, value, child) {
              final percent = (value * 100).round().clamp(0, 100);
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Text(
                        '已读 $percent%',
                        style: TextStyle(
                          fontSize: 9.5,
                          color: skin.muted,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '第 ${chapterIndex + 1} / $chapterCount 章',
                        style: TextStyle(
                          fontSize: 9.5,
                          color: skin.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: 3,
                      backgroundColor: skin.divider,
                      valueColor: AlwaysStoppedAnimation<Color>(skin.accent),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed: onPrevious,
                        icon: const Icon(Icons.chevron_left_rounded, size: 17),
                        label: const Text('上一章'),
                        style: TextButton.styleFrom(
                          foregroundColor: skin.muted,
                          disabledForegroundColor:
                              skin.muted.withOpacity(0.35),
                          textStyle: const TextStyle(fontSize: 10.5),
                          minimumSize: const Size(0, 34),
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.drag_handle_rounded,
                        size: 15,
                        color: skin.muted.withOpacity(0.30),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: onNext,
                        style: TextButton.styleFrom(
                          foregroundColor: skin.accent,
                          disabledForegroundColor:
                              skin.muted.withOpacity(0.35),
                          textStyle: const TextStyle(fontSize: 10.5),
                          minimumSize: const Size(0, 34),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('下一章'),
                            Icon(Icons.chevron_right_rounded, size: 17),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ReaderLoading extends StatelessWidget {
  const _ReaderLoading({required this.skin});

  final ReaderSkin skin;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: skin.background,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.auto_stories_outlined,
              size: 32,
              color: AppColors.lavenderInk,
            )
                .animate(onPlay: (controller) => controller.repeat(reverse: true))
                .scale(
                  begin: const Offset(0.92, 0.92),
                  end: const Offset(1.04, 1.04),
                  duration: 1800.ms,
                  curve: Curves.easeInOut,
                ),
            const SizedBox(height: 18),
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 1.8),
            ),
            const SizedBox(height: 14),
            Text(
              '正在铺开书页…',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 13,
                color: skin.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReaderError extends StatelessWidget {
  const _ReaderError({
    required this.message,
    required this.onRetry,
    required this.onClose,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.cream,
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.menu_book_rounded,
              size: 38,
              color: AppColors.lavenderDeep,
            ),
            const SizedBox(height: 16),
            const Text(
              '这一页没有打开',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.75,
                color: AppColors.inkSoft,
              ),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: onClose,
                  child: const Text('回到书架'),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: onRetry,
                  child: const Text('再试一次'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
