import 'dart:math' as math;

class NovelChapter {
  const NovelChapter({
    required this.index,
    required this.title,
    required this.start,
    required this.content,
  });

  final int index;
  final String title;

  /// Character offset of the heading inside the full novel text.
  final int start;
  final String content;

  int get length => content.length;

  String quoteAt(double fraction) {
    final compact = content.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (compact.isEmpty) return title;
    final target = (compact.length * fraction.clamp(0.0, 1.0))
        .round()
        .clamp(0, compact.length - 1)
        .toInt();
    var begin = math.max(0, target - 24);
    var end = math.min(compact.length, target + 38);

    // Do not cut a surrogate pair in half.
    if (begin > 0 && _isLowSurrogate(compact.codeUnitAt(begin))) {
      begin -= 1;
    }
    if (end < compact.length && _isLowSurrogate(compact.codeUnitAt(end))) {
      end -= 1;
    }

    final prefix = begin > 0 ? '…' : '';
    final suffix = end < compact.length ? '…' : '';
    return '$prefix${compact.substring(begin, end)}$suffix';
  }

  static bool _isLowSurrogate(int codeUnit) =>
      codeUnit >= 0xDC00 && codeUnit <= 0xDFFF;
}

/// Splits a Chinese web novel into chapters using common heading conventions.
/// If no heading is found the whole book becomes a single "正文" chapter.
class ChapterParser {
  const ChapterParser();

  static final RegExp _headingPattern = RegExp(
    r'^[ \t　]*(?:第[0-9零〇一二三四五六七八九十百千万两]+[章卷回节部篇夜话](?:[ \t　·：:.\-—]+[^\n]{0,40})?|(?:Chapter|CHAPTER|chapter)[ \t]+\d{1,4}(?:[ \t:：.\-—]+[^\n]{0,40})?|(?:序章|序言|前言|尾声|后记|终章|番外)(?:[ \t　·：:.\-—]+[^\n]{0,40})?)[ \t　]*$',
    multiLine: true,
  );

  List<NovelChapter> parse(String text) {
    final source = text.trim().isEmpty ? '这里还是一片空白。' : text;
    final matches = _headingPattern.allMatches(source).toList(growable: false);

    if (matches.isEmpty) {
      return [
        NovelChapter(
          index: 0,
          title: '正文',
          start: 0,
          content: source.trim(),
        ),
      ];
    }

    final chapters = <NovelChapter>[];

    final first = matches.first;
    final preface = source.substring(0, first.start).trim();
    if (preface.isNotEmpty) {
      chapters.add(
        NovelChapter(
          index: chapters.length,
          title: '序章',
          start: 0,
          content: preface,
        ),
      );
    }

    for (var i = 0; i < matches.length; i++) {
      final match = matches[i];
      final end = i + 1 < matches.length ? matches[i + 1].start : source.length;
      final rawTitle = (match.group(0) ?? '').trim();
      final content = source.substring(match.end, end).trim();
      chapters.add(
        NovelChapter(
          index: chapters.length,
          title: _cleanTitle(rawTitle),
          start: match.start,
          content: content.isEmpty ? '（本章暂无内容）' : content,
        ),
      );
    }

    return chapters;
  }

  String _cleanTitle(String raw) {
    final cleaned = raw
        .replaceAll(RegExp(r'^[\s　]+'), '')
        .replaceAll(RegExp(r'[\s　]+$'), '')
        .trim();
    if (cleaned.length <= 48) return cleaned;
    return cleaned.substring(0, 48);
  }

  /// Position in the whole file, used for an approximate overall percentage.
  static double overallProgress(
    List<NovelChapter> chapters,
    int totalCharacters,
    int chapterIndex,
    double chapterFraction,
  ) {
    if (chapters.isEmpty || totalCharacters <= 0) return 0;
    final safeIndex =
        chapterIndex.clamp(0, chapters.length - 1).toInt();
    final chapter = chapters[safeIndex];
    final position = chapter.start + (chapter.length * chapterFraction);
    return (position / totalCharacters).clamp(0.0, 1.0).toDouble();
  }
}
