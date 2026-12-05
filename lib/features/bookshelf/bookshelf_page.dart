import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/soft_route.dart';
import '../../core/widgets/ambient_background.dart';
import '../../core/widgets/glass_panel.dart';
import '../../core/widgets/soft_card.dart';
import '../../core/widgets/soft_press.dart';
import '../../data/library_controller.dart';
import '../../data/models/novel.dart';
import '../../data/services/import_service.dart';
import '../detail/novel_detail_page.dart';
import '../reader/reader_page.dart';
import 'widgets/book_card.dart';
import 'widgets/continue_card.dart';
import 'widgets/novel_spine_sheet.dart';

class BookshelfPage extends StatefulWidget {
  const BookshelfPage({super.key});

  @override
  State<BookshelfPage> createState() => _BookshelfPageState();
}

class _BookshelfPageState extends State<BookshelfPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _searchOpen = false;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _searchOpen = !_searchOpen;
      if (!_searchOpen) {
        _query = '';
        _searchController.clear();
      }
    });
  }

  Future<void> _openImport() async {
    final controller = LibraryScope.read(context);
    try {
      final batch = await controller.importNovels();
      if (!mounted || batch.isEmpty) return;

      if (batch.imported.isNotEmpty) {
        final message = batch.imported.length == 1
            ? '《${batch.imported.first.title}》已收入书架'
            : '${batch.imported.length} 个故事已收入书架';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }

      if (batch.failures.isNotEmpty) {
        await _showImportFailures(batch.failures);
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('导入没有完成：${_readableError(error)}')),
      );
    }
  }

  Future<void> _showImportFailures(List<ImportFailure> failures) async {
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _FailureSheet(failures: failures),
    );
  }

  void _openBook(Novel novel) {
    Navigator.of(context).push(
      softRoute(
        NovelDetailPage(novelId: novel.id, initial: novel),
      ),
    );
  }

  void _continueReading(Novel novel) {
    final controller = LibraryScope.read(context);
    Navigator.of(context).push(
      softRoute(
        ReaderPage(
          novel: novel,
          controller: controller,
        ),
      ),
    );
  }

  void _showSpine(Novel novel) {
    showNovelSpineSheet(
      context,
      novel: novel,
      onOpenBook: () => _openBook(novel),
    );
  }

  void _showFeaturedSpine() {
    final controller = LibraryScope.read(context);
    final featured = controller.featuredBook;
    if (featured == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('先收入一本故事，再来看看它的书脊吧')),
      );
      return;
    }
    _showSpine(featured);
  }

  void _showAbout() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _AboutSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = LibraryScope.of(context);
    final books = controller.books;
    final normalizedQuery = _query.trim().toLowerCase();
    final visible = normalizedQuery.isEmpty
        ? books
        : books.where((book) {
            return book.title.toLowerCase().contains(normalizedQuery) ||
                book.displayAuthor.toLowerCase().contains(normalizedQuery);
          }).toList(growable: false);

    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 1000
        ? 4
        : width >= 700
            ? 3
            : 2;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: AmbientBackground(
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              RefreshIndicator(
                color: AppColors.lavenderDeep,
                backgroundColor: AppColors.paper,
                onRefresh: () => controller.refresh(),
                child: CustomScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      sliver: SliverToBoxAdapter(
                        child: _ShelfHeader(
                          searchOpen: _searchOpen,
                          searchController: _searchController,
                          query: _query,
                          onToggleSearch: _toggleSearch,
                          onQueryChanged: (value) {
                            setState(() => _query = value);
                          },
                          onShow3d: _showFeaturedSpine,
                          onShowAbout: _showAbout,
                        )
                            .animate()
                            .fadeIn(duration: 650.ms, curve: Curves.easeOut)
                            .slideY(
                              begin: 0.06,
                              duration: 700.ms,
                              curve: Curves.easeOutCubic,
                            ),
                      ),
                    ),
                    if (books.isEmpty)
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 30, 20, 0),
                        sliver: SliverToBoxAdapter(
                          child: _EmptyLibrary(
                            onImport: _openImport,
                          )
                              .animate(delay: 120.ms)
                              .fadeIn(duration: 650.ms)
                              .slideY(
                                begin: 0.08,
                                duration: 720.ms,
                                curve: Curves.easeOutCubic,
                              ),
                        ),
                      )
                    else ...[
                      if (!_searchOpen &&
                          normalizedQuery.isEmpty &&
                          controller.featuredBook != null)
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                          sliver: SliverToBoxAdapter(
                            child: ContinueCard(
                              novel: controller.featuredBook!,
                              onContinue: () =>
                                  _continueReading(controller.featuredBook!),
                              onDetails: () =>
                                  _openBook(controller.featuredBook!),
                            )
                                .animate(delay: 100.ms)
                                .fadeIn(duration: 600.ms)
                                .slideY(
                                  begin: 0.06,
                                  duration: 680.ms,
                                  curve: Curves.easeOutCubic,
                                ),
                          ),
                        ),
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          _searchOpen ? 18 : 30,
                          20,
                          4,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: _ShelfSectionTitle(
                            count: visible.length,
                            searching: normalizedQuery.isNotEmpty,
                          ),
                        ),
                      ),
                      if (visible.isEmpty)
                        const SliverPadding(
                          padding: EdgeInsets.fromLTRB(20, 40, 20, 0),
                          sliver: SliverToBoxAdapter(
                            child: _NoSearchResult(),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                          sliver: SliverGrid(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: columns,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 13,
                              childAspectRatio: 0.52,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final novel = visible[index];
                                return BookCard(
                                  key: ValueKey<int>(novel.id),
                                  novel: novel,
                                  onTap: () => _openBook(novel),
                                  onShow3d: () => _showSpine(novel),
                                )
                                    .animate(
                                      delay:
                                          (index.clamp(0, 8).toInt() * 55).ms,
                                    )
                                    .fadeIn(duration: 500.ms)
                                    .slideY(
                                      begin: 0.05,
                                      duration: 580.ms,
                                      curve: Curves.easeOutCubic,
                                    );
                              },
                              childCount: visible.length,
                            ),
                          ),
                        ),
                    ],
                    SliverToBoxAdapter(
                      child: _ShelfFooter(
                        bookCount: books.length,
                        onAbout: _showAbout,
                      ),
                    ),
                    const SliverToBoxAdapter(
                      child: SizedBox(height: 130),
                    ),
                  ],
                ),
              ),
              if (controller.isImporting)
                Positioned.fill(
                  child: AbsorbPointer(
                    child: ColoredBox(
                      color: AppColors.cream.withOpacity(0.62),
                      child: Center(
                        child: _ImportingPanel(
                          status: controller.importStatus,
                        ),
                      ),
                    ),
                  ),
                ),
              if (!_searchOpen &&
                  MediaQuery.viewInsetsOf(context).bottom == 0 &&
                  books.isNotEmpty)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 16 + MediaQuery.viewPaddingOf(context).bottom,
                  child: Center(
                    child: _ImportButton(
                      onTap: controller.isImporting ? null : _openImport,
                      busy: controller.isImporting,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _readableError(Object error) {
    final text = error.toString();
    if (text.contains('FileSystemException')) return '没有权限读取这个文件';
    if (text.contains('MissingPluginException')) return '系统文件选择器不可用';
    return '请确认文件仍然存在，然后再试一次';
  }
}

class _ShelfHeader extends StatelessWidget {
  const _ShelfHeader({
    required this.searchOpen,
    required this.searchController,
    required this.query,
    required this.onToggleSearch,
    required this.onQueryChanged,
    required this.onShow3d,
    required this.onShowAbout,
  });

  final bool searchOpen;
  final TextEditingController searchController;
  final String query;
  final VoidCallback onToggleSearch;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onShow3d;
  final VoidCallback onShowAbout;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const _BrandMark(),
            const SizedBox(width: 11),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TSUKIMI  ·  LIBRARY',
                  style: TextStyle(
                    fontSize: 8,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkFaint,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  '月见书斋',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 23,
                    height: 1.1,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
            const Spacer(),
            GlassIconButton(
              icon: searchOpen ? Icons.close_rounded : Icons.search_rounded,
              label: searchOpen ? '关闭搜索' : '搜索书架',
              onTap: onToggleSearch,
              size: 40,
              iconSize: 18,
            ),
            const SizedBox(width: 7),
            GlassIconButton(
              icon: Icons.view_in_ar_outlined,
              label: '立体书脊',
              onTap: onShow3d,
              size: 40,
              iconSize: 18,
            ),
            const SizedBox(width: 7),
            GlassIconButton(
              icon: Icons.spa_outlined,
              label: '关于与隐私',
              onTap: onShowAbout,
              size: 40,
              iconSize: 18,
            ),
          ],
        ),
        const SizedBox(height: 25),
        Text(
          greeting(),
          style: const TextStyle(
            fontFamily: 'serif',
            fontSize: 23,
            height: 1.45,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            const Icon(
              Icons.wb_sunny_outlined,
              size: 12,
              color: AppColors.inkFaint,
            ),
            const SizedBox(width: 5),
            Text(
              todayInChinese(),
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.inkFaint,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: searchOpen
              ? Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: TextField(
                    controller: searchController,
                    autofocus: true,
                    onChanged: onQueryChanged,
                    textInputAction: TextInputAction.search,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.ink,
                    ),
                    decoration: InputDecoration(
                      hintText: '在书架里找一个故事…',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 19,
                        color: AppColors.inkFaint,
                      ),
                      suffixIcon: query.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                searchController.clear();
                                onQueryChanged('');
                              },
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 17,
                              ),
                              color: AppColors.inkFaint,
                            ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.lavenderGlow,
        border: Border.all(color: Colors.white.withOpacity(0.85)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A77658F),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: const Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.nightlight_round,
            size: 21,
            color: AppColors.lavenderInk,
          ),
          Positioned(
            right: 9,
            top: 9,
            child: Icon(
              Icons.star_rounded,
              size: 7,
              color: AppColors.gold,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShelfSectionTitle extends StatelessWidget {
  const _ShelfSectionTitle({
    required this.count,
    required this.searching,
  });

  final int count;
  final bool searching;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          searching ? '搜索结果' : '我的书架',
          style: const TextStyle(
            fontFamily: 'serif',
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          margin: const EdgeInsets.only(bottom: 3),
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.50),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count',
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.lavenderInk,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Spacer(),
        if (!searching)
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.auto_awesome_outlined,
                size: 11,
                color: AppColors.inkFaint,
              ),
              SizedBox(width: 4),
              Text(
                '最近阅读优先',
                style: TextStyle(
                  fontSize: 9.5,
                  color: AppColors.inkFaint,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary({required this.onImport});

  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: 30,
      padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
      child: Column(
        children: [
          SizedBox(
            width: 120,
            height: 104,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.lavender.withOpacity(0.30),
                        AppColors.lavender.withOpacity(0),
                      ],
                    ),
                  ),
                ),
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.58),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.80),
                    ),
                  ),
                  child: const Icon(
                    Icons.auto_stories_rounded,
                    size: 29,
                    color: AppColors.lavenderInk,
                  ),
                ),
                const Positioned(
                  top: 16,
                  right: 12,
                  child: Icon(
                    Icons.star_rounded,
                    size: 13,
                    color: AppColors.gold,
                  ),
                ),
                const Positioned(
                  bottom: 16,
                  left: 8,
                  child: Icon(
                    Icons.circle,
                    size: 6,
                    color: AppColors.blush,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '书架还空着',
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 25,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            '只读取你亲手选择的 TXT 文件。\n封面和本地短剧，也可以慢慢为它添上。',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.8,
              color: AppColors.inkSoft,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onImport,
              icon: const Icon(Icons.add_rounded, size: 19),
              label: const Text('选择一本 TXT'),
            ),
          ),
          const SizedBox(height: 17),
          const Wrap(
            alignment: WrapAlignment.center,
            spacing: 7,
            runSpacing: 7,
            children: [
              GlassChip(
                icon: Icons.wifi_off_rounded,
                label: '完全离线',
              ),
              GlassChip(
                icon: Icons.folder_open_rounded,
                label: '手动选择',
              ),
              GlassChip(
                icon: Icons.lock_outline_rounded,
                label: '书签留在本机',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NoSearchResult extends StatelessWidget {
  const _NoSearchResult();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Icon(
          Icons.search_off_rounded,
          size: 34,
          color: AppColors.inkFaint,
        ),
        SizedBox(height: 12),
        Text(
          '没有找到这个故事',
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: 17,
            color: AppColors.inkSoft,
          ),
        ),
        SizedBox(height: 4),
        Text(
          '换一个书名或作者试试看',
          style: TextStyle(fontSize: 11, color: AppColors.inkFaint),
        ),
      ],
    );
  }
}

class _ShelfFooter extends StatelessWidget {
  const _ShelfFooter({
    required this.bookCount,
    required this.onAbout,
  });

  final int bookCount;
  final VoidCallback onAbout;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 44, 24, 0),
      child: Column(
        children: [
          Container(
            width: 34,
            height: 1,
            color: AppColors.line,
          ),
          const SizedBox(height: 16),
          const Text(
            '故事是借来的月光，读完仍属于你。',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 12,
              color: AppColors.inkFaint,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 14),
          TextButton.icon(
            onPressed: onAbout,
            icon: const Icon(Icons.lock_outline_rounded, size: 13),
            label: Text(
              bookCount == 0
                  ? '本地运行 · 不联网'
                  : '$bookCount 个故事 · 都只在这台设备上',
              style: const TextStyle(fontSize: 10.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImportButton extends StatelessWidget {
  const _ImportButton({required this.onTap, required this.busy});

  final VoidCallback? onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return SoftPress(
      onTap: onTap,
      borderRadius: 30,
      child: Container(
        width: 214,
        height: 54,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF8E7AAE), Color(0xFFAE9BCB)],
          ),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white.withOpacity(0.55)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x407D6A9C),
              blurRadius: 24,
              offset: Offset(0, 12),
            ),
            BoxShadow(
              color: Color(0x33FFFFFF),
              blurRadius: 2,
              offset: Offset(0, -1),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (busy)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            else
              const Icon(
                Icons.add_rounded,
                size: 20,
                color: Colors.white,
              ),
            const SizedBox(width: 8),
            Text(
              busy ? '正在收入…' : '导入一本 TXT',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 420.ms, duration: 500.ms).slideY(
          begin: 0.18,
          duration: 600.ms,
          curve: Curves.easeOutCubic,
        );
  }
}

class _ImportingPanel extends StatelessWidget {
  const _ImportingPanel({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: 26,
      padding: const EdgeInsets.fromLTRB(26, 24, 26, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(strokeWidth: 2.2),
          ),
          const SizedBox(height: 16),
          const Text(
            '正在把故事收进来',
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            status.isEmpty ? '请稍等片刻…' : status,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.inkSoft,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _FailureSheet extends StatelessWidget {
  const _FailureSheet({required this.failures});

  final List<ImportFailure> failures;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.62,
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
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 20, 24, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '有几页没能收进来',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                itemCount: failures.length,
                separatorBuilder: (context, index) => const Divider(height: 18),
                itemBuilder: (context, index) {
                  final failure = failures[index];
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(
                          Icons.insert_drive_file_outlined,
                          size: 16,
                          color: AppColors.inkFaint,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              failure.fileName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.ink,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              failure.reason,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.inkFaint,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _AboutSheet extends StatelessWidget {
  const _AboutSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFBF5EE), Color(0xFFF1E9F5)],
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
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
              const SizedBox(height: 26),
              Row(
                children: [
                  const _BrandMark(),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        '月见书斋',
                        style: TextStyle(
                          fontFamily: 'serif',
                          fontSize: 23,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '版本 0.1.0 · 本地原型',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.inkFaint,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const _AboutRow(
                icon: Icons.wifi_off_rounded,
                title: '不联网',
                detail: '应用没有网络权限，也不包含任何在线接口。',
              ),
              const _AboutRow(
                icon: Icons.folder_open_rounded,
                title: '只读你选择的书',
                detail: '不扫描存储、不遍历相册；TXT、封面、视频都由系统文件选择器手动指定。',
              ),
              const _AboutRow(
                icon: Icons.lock_outline_rounded,
                title: '数据留在本机',
                detail: '阅读进度、书签与书籍信息保存在应用私有目录的 Isar 数据库中。',
              ),
              const _AboutRow(
                icon: Icons.view_in_ar_rounded,
                title: '3D 书脊',
                detail: '立体书脊来自本地 assets/models/book_spine.glb，不需要下载。',
              ),
              const SizedBox(height: 12),
              const Text(
                '月见书斋是一个安静的小实验：把轻小说书架的温柔感，留在只属于你的离线空间里。',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.8,
                  color: AppColors.inkSoft,
                ),
              ),
              const SizedBox(height: 26),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('把这一页合上'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AboutRow extends StatelessWidget {
  const _AboutRow({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.55),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.75)),
            ),
            child: Icon(icon, size: 16, color: AppColors.lavenderInk),
          ),
          const SizedBox(width: 12),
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
                const SizedBox(height: 4),
                Text(
                  detail,
                  style: const TextStyle(
                    fontSize: 11.5,
                    height: 1.65,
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
