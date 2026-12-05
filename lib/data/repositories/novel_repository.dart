import 'package:isar/isar.dart';

import '../models/novel.dart';

class NovelRepository {
  NovelRepository(this._isar);

  final Isar _isar;

  Future<List<Novel>> all() async {
    final items = await _isar.novels.where().anyId().findAll();
    items.sort((a, b) {
      if (a.favorite != b.favorite) {
        return a.favorite ? -1 : 1;
      }
      final aRead = a.lastReadAt;
      final bRead = b.lastReadAt;
      if (aRead != null && bRead != null) {
        final readOrder = bRead.compareTo(aRead);
        if (readOrder != 0) return readOrder;
      } else if (aRead != null) {
        return -1;
      } else if (bRead != null) {
        return 1;
      }
      return b.addedAt.compareTo(a.addedAt);
    });
    return items;
  }

  Future<Novel?> byId(Id id) => _isar.novels.get(id);

  Future<Id> save(Novel novel) async {
    return _isar.writeTxn(() => _isar.novels.put(novel));
  }

  Future<void> delete(Id id) async {
    await _isar.writeTxn(() => _isar.novels.delete(id));
  }

  Future<int> count() => _isar.novels.count();
}
