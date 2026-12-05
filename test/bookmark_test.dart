import 'package:flutter_test/flutter_test.dart';
import 'package:tsukimi_library/data/models/bookmark.dart';

void main() {
  test('bookmark JSON round trip', () {
    final bookmark = Bookmark(
      id: 'abc',
      chapterIndex: 3,
      chapterTitle: '第四章',
      fraction: 0.42,
      quote: '月光落在书页上。',
      createdAt: DateTime(2026, 5, 17, 22, 30),
    );

    final raw = Bookmark.encodeList([bookmark]);
    final decoded = Bookmark.decodeList(raw);

    expect(decoded, hasLength(1));
    expect(decoded.single.id, 'abc');
    expect(decoded.single.chapterIndex, 3);
    expect(decoded.single.fraction, closeTo(0.42, 0.0001));
    expect(decoded.single.quote, contains('月光'));
  });

  test('malformed JSON is treated as an empty list', () {
    expect(Bookmark.decodeList('not json'), isEmpty);
    expect(Bookmark.decodeList(''), isEmpty);
  });
}
