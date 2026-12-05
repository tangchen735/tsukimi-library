import 'package:flutter_test/flutter_test.dart';
import 'package:tsukimi_library/data/services/chapter_parser.dart';

void main() {
  const parser = ChapterParser();

  test('splits common Chinese chapter headings', () {
    const text = '''
序：一封没有寄出的信
这是序章的内容。

第一章 月光落在旧书脊上
第一章的内容。
还有第二段。

第二章 书页里有一阵风
第二章的内容。
''';

    final chapters = parser.parse(text);
    expect(chapters.length, 3);
    expect(chapters[0].title, '序章');
    expect(chapters[1].title, contains('第一章'));
    expect(chapters[2].title, contains('第二章'));
    expect(chapters[1].content, contains('第一章的内容'));
  });

  test('falls back to a single body chapter', () {
    final chapters = parser.parse('只是一个没有章节标题的短篇。\n第二段。');
    expect(chapters, hasLength(1));
    expect(chapters.single.title, '正文');
  });

  test('overall progress stays within 0..1', () {
    const text = '第一章 一\n内容内容\n第二章 二\n内容内容';
    final chapters = parser.parse(text);
    final start = ChapterParser.overallProgress(chapters, text.length, 0, 0);
    final end = ChapterParser.overallProgress(chapters, text.length, 1, 1);
    expect(start, greaterThanOrEqualTo(0));
    expect(end, lessThanOrEqualTo(1));
    expect(end, greaterThan(start));
  });
}
