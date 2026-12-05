import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Owns the app-private folders used for imported TXT / cover / MP4 files.
///
/// Files are copied out of the picker cache as soon as they are selected, so
/// the library keeps working after the system clears temporary files.
class AppStorage {
  AppStorage._(this.root);

  final Directory root;
  int _sequence = 0;

  String get _stamp =>
      '${DateTime.now().microsecondsSinceEpoch}_${_sequence++}';

  Directory get booksDirectory => Directory(p.join(root.path, 'books'));
  Directory get coversDirectory => Directory(p.join(root.path, 'covers'));
  Directory get videosDirectory => Directory(p.join(root.path, 'videos'));

  static Future<AppStorage> open() async {
    final documents = await getApplicationDocumentsDirectory();
    final root = Directory(p.join(documents.path, 'tsukimi', 'files'));
    final storage = AppStorage._(root);

    for (final directory in [
      storage.root,
      storage.booksDirectory,
      storage.coversDirectory,
      storage.videosDirectory,
    ]) {
      if (!directory.existsSync()) {
        await directory.create(recursive: true);
      }
    }
    return storage;
  }

  Future<File> copyBook(File source, {String? preferredName}) async {
    final base = _safeStem(
      preferredName ?? p.basenameWithoutExtension(source.path),
      fallback: 'novel',
    );
    final target = File(p.join(booksDirectory.path, '${_stamp}_$base.txt'));
    return source.copy(target.path);
  }

  Future<File> copyCover(File source) async {
    final extension = _safeExtension(source.path, fallback: 'jpg');
    final target =
        File(p.join(coversDirectory.path, 'cover_${_stamp}.$extension'));
    return source.copy(target.path);
  }

  Future<File> copyVideo(File source) async {
    final extension = _safeExtension(source.path, fallback: 'mp4');
    final target =
        File(p.join(videosDirectory.path, 'clip_${_stamp}.$extension'));
    return source.copy(target.path);
  }

  Future<void> deleteIfOwned(String? path) async {
    if (path == null || path.isEmpty) return;
    final normalized = p.normalize(path);
    if (!p.isWithin(root.path, normalized)) return;
    final file = File(normalized);
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // A missing/locked media file must never block removing a library item.
    }
  }

  String _safeStem(String input, {required String fallback}) {
    final stem = p.basenameWithoutExtension(input).trim();
    final cleaned = stem
        .replaceAll(RegExp(r'[\\/:*?"<>|\u0000-\u001f]'), '_')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.isEmpty) return fallback;
    return cleaned.length > 48 ? cleaned.substring(0, 48) : cleaned;
  }

  String _safeExtension(String path, {required String fallback}) {
    final extension =
        p.extension(path).replaceFirst('.', '').toLowerCase().trim();
    if (extension.isEmpty || extension.length > 8) return fallback;
    if (!RegExp(r'^[a-z0-9]+$').hasMatch(extension)) return fallback;
    return extension;
  }
}
