import 'dart:convert';

/// A tiny, immutable reading anchor stored inside [Novel.bookmarksJson].
///
/// Keeping bookmarks as JSON avoids another Isar collection and makes the
/// bookmarks portable if the user later wants to export a book's notes.
class Bookmark {
  const Bookmark({
    required this.id,
    required this.chapterIndex,
    required this.chapterTitle,
    required this.fraction,
    required this.quote,
    required this.createdAt,
  });

  final String id;
  final int chapterIndex;
  final String chapterTitle;
  final double fraction;
  final String quote;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'chapterIndex': chapterIndex,
        'chapterTitle': chapterTitle,
        'fraction': fraction,
        'quote': quote,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Bookmark.fromJson(Map<String, dynamic> json) {
    return Bookmark(
      id: (json['id'] as String?) ?? '',
      chapterIndex: (json['chapterIndex'] as num?)?.toInt() ?? 0,
      chapterTitle: (json['chapterTitle'] as String?) ?? '未命名章节',
      fraction: (json['fraction'] as num?)?.toDouble() ?? 0,
      quote: (json['quote'] as String?) ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  String get createdAtLabel {
    final local = createdAt.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.year}.$month.$day  $hour:$minute';
  }

  static List<Bookmark> decodeList(String raw) {
    if (raw.trim().isEmpty) return const <Bookmark>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const <Bookmark>[];
      return decoded
          .whereType<Map>()
          .map((item) => Bookmark.fromJson(Map<String, dynamic>.from(item)))
          .toList(growable: false);
    } catch (_) {
      return const <Bookmark>[];
    }
  }

  static String encodeList(List<Bookmark> bookmarks) {
    return jsonEncode(bookmarks.map((item) => item.toJson()).toList());
  }
}
