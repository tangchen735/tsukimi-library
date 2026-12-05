import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;

import '../models/novel.dart';
import '../repositories/novel_repository.dart';
import 'app_storage.dart';
import 'chapter_parser.dart';
import 'text_codec_service.dart';

class ImportFailure {
  const ImportFailure({required this.fileName, required this.reason});

  final String fileName;
  final String reason;
}

class ImportBatch {
  const ImportBatch({required this.imported, required this.failures});

  final List<Novel> imported;
  final List<ImportFailure> failures;

  bool get isEmpty => imported.isEmpty && failures.isEmpty;
}

typedef ImportProgress = void Function(int current, int total, String name);

/// Handles only user-initiated file selection. The app never scans folders.
class ImportService {
  ImportService({
    required AppStorage storage,
    required NovelRepository repository,
    TextCodecService textCodec = const TextCodecService(),
    ChapterParser chapterParser = const ChapterParser(),
  })  : _storage = storage,
        _repository = repository,
        _textCodec = textCodec,
        _chapterParser = chapterParser;

  final AppStorage _storage;
  final NovelRepository _repository;
  final TextCodecService _textCodec;
  final ChapterParser _chapterParser;

  Future<ImportBatch> pickAndImport({
    ImportProgress? onProgress,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['txt'],
      allowMultiple: true,
      withData: false,
      dialogTitle: '选择要收入书架的 TXT',
    );

    if (result == null || result.files.isEmpty) {
      return const ImportBatch(imported: [], failures: []);
    }

    final imported = <Novel>[];
    final failures = <ImportFailure>[];
    final files = result.files;

    for (var i = 0; i < files.length; i++) {
      final picked = files[i];
      onProgress?.call(i + 1, files.length, picked.name);
      try {
        final novel = await _importOne(picked);
        imported.add(novel);
      } catch (error) {
        failures.add(
          ImportFailure(
            fileName: picked.name,
            reason: _readableError(error),
          ),
        );
      }
    }

    return ImportBatch(imported: imported, failures: failures);
  }

  Future<Novel> _importOne(PlatformFile picked) async {
    final sourcePath = picked.path;
    if (sourcePath == null || sourcePath.isEmpty) {
      throw const FormatException('系统没有返回可读取的文件路径');
    }
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw const FileSystemException('文件已被移动或删除');
    }

    final decoded = await _textCodec.decodeFile(source);
    final chapters = _chapterParser.parse(decoded.text);
    final stored = await _storage.copyBook(
      source,
      preferredName: picked.name,
    );

    final novel = Novel(
      title: _titleFromFileName(picked.name),
      author: '佚名',
      fileName: picked.name,
      filePath: stored.path,
      encoding: decoded.encoding,
      charCount: decoded.text.length,
      chapterCount: chapters.length,
    );

    try {
      await _repository.save(novel);
      return novel;
    } catch (_) {
      await _storage.deleteIfOwned(stored.path);
      rethrow;
    }
  }

  Future<String?> pickCover() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
      allowMultiple: false,
      withData: false,
      dialogTitle: '选择封面图片',
    );
    if (result == null || result.files.isEmpty) return null;
    final picked = result.files.first;
    final sourcePath = picked.path;
    if (sourcePath == null) return null;

    final source = File(sourcePath);
    if (!await source.exists()) {
      throw const FileSystemException('图片已被移动或删除');
    }
    final copied = await _storage.copyCover(source);
    return copied.path;
  }

  Future<String?> pickVideo() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['mp4', 'webm', 'mkv', 'mov', 'm4v'],
      allowMultiple: false,
      withData: false,
      dialogTitle: '选择本地短剧 MP4',
    );
    if (result == null || result.files.isEmpty) return null;
    final picked = result.files.first;
    final sourcePath = picked.path;
    if (sourcePath == null) return null;

    final source = File(sourcePath);
    if (!await source.exists()) {
      throw const FileSystemException('视频已被移动或删除');
    }
    final copied = await _storage.copyVideo(source);
    return copied.path;
  }

  String _titleFromFileName(String fileName) {
    var title = p.basenameWithoutExtension(fileName).trim();
    title = title.replaceFirst(
      RegExp(r'^[\s\[【(（]+(?:完结|全本|精校|番外|TXT|txt)[\s\]】)）]*'),
      '',
    );
    title = title.replaceAll(RegExp(r'[\s_\-]*\((?:1|2|3|副本)\)$'), '');
    title = title.trim();
    return title.isEmpty ? '未命名故事' : title;
  }

  String _readableError(Object error) {
    if (error is FileSystemException) {
      return error.message.isEmpty ? '读取文件失败' : error.message;
    }
    if (error is FormatException) {
      return error.message;
    }
    return '导入失败，请确认文件可读';
  }
}
