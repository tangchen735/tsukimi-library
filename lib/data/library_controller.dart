import 'package:flutter/widgets.dart';
import 'package:isar/isar.dart';

import 'models/bookmark.dart';
import 'models/novel.dart';
import 'repositories/novel_repository.dart';
import 'services/app_storage.dart';
import 'services/import_service.dart';

class LibraryController extends ChangeNotifier {
  LibraryController({
    required NovelRepository repository,
    required ImportService importService,
    required AppStorage storage,
  })  : _repository = repository,
        _importService = importService,
        _storage = storage;

  final NovelRepository _repository;
  final ImportService _importService;
  final AppStorage _storage;

  List<Novel> _books = const [];
  bool _loading = true;
  bool _importing = false;
  String _importStatus = '';
  String? _error;

  List<Novel> get books => List.unmodifiable(_books);
  bool get isLoading => _loading;
  bool get isImporting => _importing;
  String get importStatus => _importStatus;
  String? get error => _error;
  int get bookCount => _books.length;

  Novel? get featuredBook {
    if (_books.isEmpty) return null;
    return _books.firstWhere(
      (book) => book.hasStarted,
      orElse: () => _books.first,
    );
  }

  int get startedCount => _books.where((book) => book.hasStarted).length;

  Novel? byId(Id id) {
    for (final book in _books) {
      if (book.id == id) return book;
    }
    return null;
  }

  Future<void> initialize() async {
    _loading = true;
    notifyListeners();
    await refresh(silent: true);
    _loading = false;
    notifyListeners();
  }

  Future<void> refresh({bool silent = false}) async {
    if (!silent) {
      _loading = true;
      notifyListeners();
    }
    try {
      _books = await _repository.all();
      _error = null;
    } catch (error) {
      _error = '无法读取本地书架，请重新打开应用。';
    } finally {
      if (!silent) _loading = false;
      notifyListeners();
    }
  }

  Future<ImportBatch> importNovels() async {
    if (_importing) {
      return const ImportBatch(imported: [], failures: []);
    }
    _importing = true;
    _importStatus = '正在打开文件选择器…';
    notifyListeners();
    try {
      final batch = await _importService.pickAndImport(
        onProgress: (current, total, name) {
          _importStatus = total > 1
              ? '正在收入《$name》（$current/$total）'
              : '正在收入《$name》';
          notifyListeners();
        },
      );
      if (batch.imported.isNotEmpty) {
        await refresh(silent: true);
      }
      return batch;
    } finally {
      _importing = false;
      _importStatus = '';
      notifyListeners();
    }
  }

  Future<bool> bindCover(Id id) async {
    String? newPath;
    try {
      newPath = await _importService.pickCover();
      if (newPath == null) return false;
      final novel = await _repository.byId(id);
      if (novel == null) {
        await _storage.deleteIfOwned(newPath);
        return false;
      }
      final oldPath = novel.coverPath;
      novel.coverPath = newPath;
      await _repository.save(novel);
      if (oldPath != newPath) {
        await _storage.deleteIfOwned(oldPath);
      }
      await refresh(silent: true);
      return true;
    } catch (_) {
      await _storage.deleteIfOwned(newPath);
      rethrow;
    }
  }

  Future<bool> bindVideo(Id id) async {
    String? newPath;
    try {
      newPath = await _importService.pickVideo();
      if (newPath == null) return false;
      final novel = await _repository.byId(id);
      if (novel == null) {
        await _storage.deleteIfOwned(newPath);
        return false;
      }
      final oldPath = novel.videoPath;
      novel.videoPath = newPath;
      await _repository.save(novel);
      if (oldPath != newPath) {
        await _storage.deleteIfOwned(oldPath);
      }
      await refresh(silent: true);
      return true;
    } catch (_) {
      await _storage.deleteIfOwned(newPath);
      rethrow;
    }
  }

  Future<void> removeCover(Id id) async {
    final novel = await _repository.byId(id);
    if (novel == null) return;
    final oldPath = novel.coverPath;
    novel.coverPath = null;
    await _repository.save(novel);
    await _storage.deleteIfOwned(oldPath);
    await refresh(silent: true);
  }

  Future<void> removeVideo(Id id) async {
    final novel = await _repository.byId(id);
    if (novel == null) return;
    final oldPath = novel.videoPath;
    novel.videoPath = null;
    await _repository.save(novel);
    await _storage.deleteIfOwned(oldPath);
    await refresh(silent: true);
  }

  Future<void> updateMeta(
    Id id, {
    String? title,
    String? author,
  }) async {
    final novel = await _repository.byId(id);
    if (novel == null) return;
    if (title != null && title.trim().isNotEmpty) {
      novel.title = title.trim();
    }
    if (author != null) {
      novel.author = author.trim().isEmpty ? '佚名' : author.trim();
    }
    await _repository.save(novel);
    await refresh(silent: true);
  }

  Future<void> toggleFavorite(Id id) async {
    final novel = await _repository.byId(id);
    if (novel == null) return;
    novel.favorite = !novel.favorite;
    await _repository.save(novel);
    await refresh(silent: true);
  }

  Future<void> saveProgress({
    required Id id,
    required int chapter,
    required String chapterTitle,
    required double fraction,
    required double overallPercent,
  }) async {
    final novel = await _repository.byId(id);
    if (novel == null) return;
    novel
      ..progressChapter = chapter
      ..currentChapterTitle = chapterTitle
      ..progressFraction = fraction.clamp(0.0, 1.0).toDouble()
      ..progressPercent = overallPercent.clamp(0.0, 1.0).toDouble()
      ..lastReadAt = DateTime.now();
    await _repository.save(novel);
    _replaceInMemory(novel);
    notifyListeners();
  }

  Future<void> saveBookmarks(Id id, List<Bookmark> bookmarks) async {
    final novel = await _repository.byId(id);
    if (novel == null) return;
    novel.replaceBookmarks(bookmarks);
    await _repository.save(novel);
    _replaceInMemory(novel);
    notifyListeners();
  }

  Future<void> deleteNovel(Id id) async {
    final novel = await _repository.byId(id);
    if (novel == null) return;
    await _repository.delete(id);
    _books = _books.where((book) => book.id != id).toList(growable: false);
    notifyListeners();
    await _storage.deleteIfOwned(novel.filePath);
    await _storage.deleteIfOwned(novel.coverPath);
    await _storage.deleteIfOwned(novel.videoPath);
  }

  void _replaceInMemory(Novel novel) {
    final index = _books.indexWhere((book) => book.id == novel.id);
    if (index < 0) return;
    final copy = List<Novel>.of(_books);
    copy[index] = novel;
    _books = copy;
  }
}

class LibraryScope extends InheritedNotifier<LibraryController> {
  const LibraryScope({
    super.key,
    required LibraryController controller,
    required super.child,
  }) : super(notifier: controller);

  static LibraryController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LibraryScope>();
    assert(scope != null, 'LibraryScope is missing above this context.');
    return scope!.notifier!;
  }

  static LibraryController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<LibraryScope>();
    assert(scope != null, 'LibraryScope is missing above this context.');
    return scope!.notifier!;
  }
}
