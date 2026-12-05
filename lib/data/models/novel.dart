import 'package:isar/isar.dart';

import 'bookmark.dart';

/// The single Isar collection used by the app.
///
/// The schema is written by hand at the bottom of this file (instead of using
/// build_runner) so the repository can run immediately after `flutter pub get`.
/// It follows the exact generated-schema contract of isar 3.1.0+1.
class Novel {
  Novel({
    this.id = Isar.autoIncrement,
    this.title = '未命名故事',
    this.author = '佚名',
    this.fileName = '',
    this.filePath = '',
    this.coverPath,
    this.videoPath,
    this.encoding = 'utf8',
    this.charCount = 0,
    this.chapterCount = 0,
    this.progressChapter = 0,
    this.progressFraction = 0,
    this.progressPercent = 0,
    this.lastReadAt,
    DateTime? addedAt,
    this.bookmarksJson = '[]',
    this.currentChapterTitle = '',
    this.favorite = false,
  }) : addedAt = addedAt ?? DateTime.now();

  Id id;
  String title;
  String author;
  String fileName;
  String filePath;
  String? coverPath;
  String? videoPath;

  /// `utf8`, `utf16le`, `utf16be` or `gb18030`.
  String encoding;
  int charCount;
  int chapterCount;
  int progressChapter;

  /// 0.0 - 1.0 scroll position inside [progressChapter].
  double progressFraction;
  double progressPercent;
  DateTime? lastReadAt;
  DateTime addedAt;
  String bookmarksJson;
  String currentChapterTitle;
  bool favorite;

  String get displayAuthor => author.trim().isEmpty ? '佚名' : author;

  String get fileLabel => fileName.trim().isEmpty ? '本地 TXT' : fileName.trim();

  int get percent => (progressPercent * 100).round().clamp(0, 100).toInt();

  bool get hasCover => coverPath != null && coverPath!.isNotEmpty;

  bool get hasVideo => videoPath != null && videoPath!.isNotEmpty;

  bool get hasStarted =>
      progressChapter > 0 ||
      progressFraction > 0.005 ||
      progressPercent > 0.005;

  List<Bookmark> get bookmarks => Bookmark.decodeList(bookmarksJson);

  void replaceBookmarks(List<Bookmark> items) {
    bookmarksJson = Bookmark.encodeList(items);
  }

  String get progressText {
    if (!hasStarted) return '还未开始';
    final chapter = currentChapterTitle.trim().isEmpty
        ? '第 ${progressChapter + 1} 章'
        : currentChapterTitle.trim();
    return '已读 $percent% · $chapter';
  }

  String get readingTimeText {
    final value = lastReadAt;
    if (value == null) return '尚未翻开';
    final local = value.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.year}.$month.$day  $hour:$minute';
  }
}

// ---------------------------------------------------------------------------
// Hand-maintained Isar schema for isar 3.1.0+1.
// ---------------------------------------------------------------------------

extension GetNovelCollection on Isar {
  IsarCollection<Novel> get novels => this.collection();
}

/// Minimal `anyId()` query starter, equivalent to the generated extension.
/// It lets the repository load the whole shelf without adding a second index.
extension NovelQueryWhereSort on QueryBuilder<Novel, Novel, QWhere> {
  QueryBuilder<Novel, Novel, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

const NovelSchema = CollectionSchema<Novel>(
  name: r'Novel',
  // Isar's native layer looks collections up by `xxh3_64(name)`.
  // This must stay in sync with the name above.
  id: 5475403121629904191,
  properties: {
    r'title': PropertySchema(id: 0, name: r'title', type: IsarType.string),
    r'author': PropertySchema(id: 1, name: r'author', type: IsarType.string),
    r'fileName': PropertySchema(id: 2, name: r'fileName', type: IsarType.string),
    r'filePath': PropertySchema(id: 3, name: r'filePath', type: IsarType.string),
    r'coverPath': PropertySchema(id: 4, name: r'coverPath', type: IsarType.string),
    r'videoPath': PropertySchema(id: 5, name: r'videoPath', type: IsarType.string),
    r'encoding': PropertySchema(id: 6, name: r'encoding', type: IsarType.string),
    r'charCount': PropertySchema(id: 7, name: r'charCount', type: IsarType.long),
    r'chapterCount':
        PropertySchema(id: 8, name: r'chapterCount', type: IsarType.long),
    r'progressChapter':
        PropertySchema(id: 9, name: r'progressChapter', type: IsarType.long),
    r'progressFraction':
        PropertySchema(id: 10, name: r'progressFraction', type: IsarType.double),
    r'progressPercent':
        PropertySchema(id: 11, name: r'progressPercent', type: IsarType.double),
    r'lastReadAt':
        PropertySchema(id: 12, name: r'lastReadAt', type: IsarType.dateTime),
    r'addedAt': PropertySchema(id: 13, name: r'addedAt', type: IsarType.dateTime),
    r'bookmarksJson':
        PropertySchema(id: 14, name: r'bookmarksJson', type: IsarType.string),
    r'currentChapterTitle': PropertySchema(
      id: 15,
      name: r'currentChapterTitle',
      type: IsarType.string,
    ),
    r'favorite': PropertySchema(id: 16, name: r'favorite', type: IsarType.bool),
  },
  estimateSize: _novelEstimateSize,
  serialize: _novelSerialize,
  deserialize: _novelDeserialize,
  deserializeProp: _novelDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _novelGetId,
  getLinks: _novelGetLinks,
  attach: _novelAttach,
  version: '3.1.0+1',
);

int _novelEstimateSize(
  Novel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.title.length * 3;
  bytesCount += 3 + object.author.length * 3;
  bytesCount += 3 + object.fileName.length * 3;
  bytesCount += 3 + object.filePath.length * 3;
  final cover = object.coverPath;
  if (cover != null) {
    bytesCount += 3 + cover.length * 3;
  }
  final video = object.videoPath;
  if (video != null) {
    bytesCount += 3 + video.length * 3;
  }
  bytesCount += 3 + object.encoding.length * 3;
  bytesCount += 3 + object.bookmarksJson.length * 3;
  bytesCount += 3 + object.currentChapterTitle.length * 3;
  return bytesCount;
}

void _novelSerialize(
  Novel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.title);
  writer.writeString(offsets[1], object.author);
  writer.writeString(offsets[2], object.fileName);
  writer.writeString(offsets[3], object.filePath);
  writer.writeString(offsets[4], object.coverPath);
  writer.writeString(offsets[5], object.videoPath);
  writer.writeString(offsets[6], object.encoding);
  writer.writeLong(offsets[7], object.charCount);
  writer.writeLong(offsets[8], object.chapterCount);
  writer.writeLong(offsets[9], object.progressChapter);
  writer.writeDouble(offsets[10], object.progressFraction);
  writer.writeDouble(offsets[11], object.progressPercent);
  writer.writeDateTime(offsets[12], object.lastReadAt);
  writer.writeDateTime(offsets[13], object.addedAt);
  writer.writeString(offsets[14], object.bookmarksJson);
  writer.writeString(offsets[15], object.currentChapterTitle);
  writer.writeBool(offsets[16], object.favorite);
}

Novel _novelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = Novel();
  object.title = reader.readString(offsets[0]);
  object.author = reader.readString(offsets[1]);
  object.fileName = reader.readString(offsets[2]);
  object.filePath = reader.readString(offsets[3]);
  object.coverPath = reader.readStringOrNull(offsets[4]);
  object.videoPath = reader.readStringOrNull(offsets[5]);
  object.encoding = reader.readString(offsets[6]);
  object.charCount = reader.readLong(offsets[7]);
  object.chapterCount = reader.readLong(offsets[8]);
  object.progressChapter = reader.readLong(offsets[9]);
  object.progressFraction = reader.readDouble(offsets[10]);
  object.progressPercent = reader.readDouble(offsets[11]);
  object.lastReadAt = reader.readDateTimeOrNull(offsets[12]);
  object.addedAt = reader.readDateTime(offsets[13]);
  object.bookmarksJson = reader.readString(offsets[14]);
  object.currentChapterTitle = reader.readString(offsets[15]);
  object.favorite = reader.readBool(offsets[16]);
  object.id = id;
  return object;
}

P _novelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readStringOrNull(offset)) as P;
    case 5:
      return (reader.readStringOrNull(offset)) as P;
    case 6:
      return (reader.readString(offset)) as P;
    case 7:
      return (reader.readLong(offset)) as P;
    case 8:
      return (reader.readLong(offset)) as P;
    case 9:
      return (reader.readLong(offset)) as P;
    case 10:
      return (reader.readDouble(offset)) as P;
    case 11:
      return (reader.readDouble(offset)) as P;
    case 12:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 13:
      return (reader.readDateTime(offset)) as P;
    case 14:
      return (reader.readString(offset)) as P;
    case 15:
      return (reader.readString(offset)) as P;
    case 16:
      return (reader.readBool(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _novelGetId(Novel object) => object.id;

List<IsarLinkBase<dynamic>> _novelGetLinks(Novel object) => const [];

void _novelAttach(IsarCollection<dynamic> col, Id id, Novel object) {
  object.id = id;
}
