import 'dart:io';

import 'package:isar/isar.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'models/novel.dart';

/// Opens the on-device Isar database.
///
/// No network, no remote sync: the database lives in the app's private
/// documents directory and is removed when the user uninstalls the app.
class AppDatabase {
  AppDatabase._();

  static Isar? _isar;

  static Isar get instance {
    final db = _isar;
    if (db == null) {
      throw StateError('AppDatabase.open() must be called before use.');
    }
    return db;
  }

  static Future<Isar> open() async {
    final existing = _isar;
    if (existing != null) return existing;

    final documents = await getApplicationDocumentsDirectory();
    final databaseDirectory = Directory(p.join(documents.path, 'tsukimi'));
    if (!databaseDirectory.existsSync()) {
      await databaseDirectory.create(recursive: true);
    }

    final db = await Isar.open(
      [NovelSchema],
      directory: databaseDirectory.path,
      name: 'moonlit_bookshelf',
      inspector: false,
    );
    _isar = db;
    return db;
  }

  static Future<void> close() async {
    await _isar?.close();
    _isar = null;
  }
}
