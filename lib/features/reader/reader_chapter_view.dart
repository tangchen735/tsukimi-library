import 'package:flutter/material.dart';

import '../../data/services/chapter_parser.dart';
import 'reader_skin.dart';

class ReaderChapterView extends StatefulWidget {
  const ReaderChapterView({
    super.key,
    required this.chapter,
    required this.initialFraction,
    required this.fontSize,
    required this.lineHeight,
    required this.skin,
    required this.onFractionChanged,
  });

  final NovelChapter chapter;
  final double initialFraction;
  final double fontSize;
  final double lineHeight;
  final ReaderSkin skin;
  final ValueChanged<double> onFractionChanged;

  @override
  State<ReaderChapterView> createState() => _ReaderChapterViewState();
}

class _ReaderChapterViewState extends State<ReaderChapterView>
    with AutomaticKeepAliveClientMixin<ReaderChapterView> {
  late final ScrollController _scrollController = ScrollController();
  late final List<String> _paragraphs = _splitParagraphs(widget.chapter.content);

  bool _restored = false;
  int _restoreAttempts = 0;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _restorePosition());
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    super.dispose();
  }

  void _restorePosition() {
    if (!mounted || _restored) return;
    if (!_scrollController.hasClients) {
      if (_restoreAttempts < 3) {
        _restoreAttempts++;
        WidgetsBinding.instance.addPostFrameCallback((_) => _restorePosition());
      }
      return;
    }

    final position = _scrollController.position;
    if (position.maxScrollExtent <= 0 &&
        widget.initialFraction > 0.01 &&
        _restoreAttempts < 3) {
      _restoreAttempts++;
      WidgetsBinding.instance.addPostFrameCallback((_) => _restorePosition());
      return;
    }

    final target =
        (position.maxScrollExtent * widget.initialFraction.clamp(0.0, 1.0))
            .clamp(0.0, position.maxScrollExtent)
            .toDouble();
    if (target > 0) {
      _scrollController.jumpTo(target);
    }
    _restored = true;
    widget.onFractionChanged(
      position.maxScrollExtent <= 0
          ? 0.0
          : (target / position.maxScrollExtent)
              .clamp(0.0, 1.0)
              .toDouble(),
    );
  }

  void _handleScroll() {
    if (!_restored || !_scrollController.hasClients) return;
    final position = _scrollController.position;
    final fraction = position.maxScrollExtent <= 0
        ? 0.0
        : (position.pixels / position.maxScrollExtent)
            .clamp(0.0, 1.0)
            .toDouble();
    widget.onFractionChanged(fraction);
  }

  List<String> _splitParagraphs(String content) {
    return content
        .split(RegExp(r'\n+'))
        .map((paragraph) => paragraph.trim())
        .where((paragraph) => paragraph.isNotEmpty)
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final skin = widget.skin;

    return ListView.builder(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        25,
        MediaQuery.paddingOf(context).top + 88,
        25,
        110,
      ),
      itemCount: _paragraphs.length + 2,
      itemBuilder: (context, index) {
        if (index == 0) {
          return _ChapterHeading(
            chapter: widget.chapter,
            skin: skin,
          );
        }
        if (index == _paragraphs.length + 1) {
          return _ChapterEnd(skin: skin);
        }
        final paragraph = _paragraphs[index - 1];
        return Padding(
          padding: const EdgeInsets.only(bottom: 15),
          child: Text(
            '　　$paragraph',
            textAlign: TextAlign.justify,
            style: TextStyle(
              fontSize: widget.fontSize,
              height: widget.lineHeight,
              color: skin.text,
              letterSpacing: 0.25,
              fontWeight: FontWeight.w400,
            ),
          ),
        );
      },
    );
  }
}

class _ChapterHeading extends StatelessWidget {
  const _ChapterHeading({required this.chapter, required this.skin});

  final NovelChapter chapter;
  final ReaderSkin skin;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 29),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '第 ${chapter.index + 1} 章  ·  ${chapter.length} 字',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.1,
              color: skin.muted,
            ),
          ),
          const SizedBox(height: 11),
          Text(
            chapter.title,
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 26,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: skin.text,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Container(width: 34, height: 1, color: skin.divider),
              const SizedBox(width: 9),
              Icon(
                Icons.nightlight_round,
                size: 10,
                color: skin.accent.withOpacity(0.75),
              ),
              const SizedBox(width: 9),
              Container(width: 34, height: 1, color: skin.divider),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChapterEnd extends StatelessWidget {
  const _ChapterEnd({required this.skin});

  final ReaderSkin skin;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 38, bottom: 20),
      child: Column(
        children: [
          Container(width: 26, height: 1, color: skin.divider),
          const SizedBox(height: 14),
          Text(
            '本 章 完',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 3,
              color: skin.muted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '向左轻轻一页，故事还在继续',
            style: TextStyle(
              fontSize: 9.5,
              color: skin.muted.withOpacity(0.72),
            ),
          ),
        ],
      ),
    );
  }
}
