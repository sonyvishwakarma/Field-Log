import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class VisitDb {
  VisitDb({this._database});
  Database? _database;
  Future<Database>? _opening;

  Future<Database> get database {
    if (_database != null) return Future.value(_database);
    return _opening ??= _open().then(
      (db) {
        _database = db;
        return db;
      },
      onError: (Object error, StackTrace stackTrace) {
        _opening = null;
        Error.throwWithStackTrace(error, stackTrace);
      },
    );
  }

  Future<Database> _open() async => openDatabase(
    p.join(await getDatabasesPath(), 'field_log.db'),
    version: 3,
    onCreate: (db, _) async {
      await db.execute(
        'CREATE TABLE visits (id TEXT PRIMARY KEY, shop_name TEXT NOT NULL, outcome TEXT NOT NULL, note TEXT, visited_at TEXT NOT NULL, sync_status TEXT NOT NULL, retry_count INTEGER NOT NULL DEFAULT 0, last_error TEXT, photo_path TEXT)',
      );
    },
    onUpgrade: (db, old, _) async {
      if (old < 2) {
        await db.execute(
          'ALTER TABLE visits ADD COLUMN retry_count INTEGER NOT NULL DEFAULT 0',
        );
        await db.execute('ALTER TABLE visits ADD COLUMN last_error TEXT');
      }
      if (old < 3) {
        await db.execute('ALTER TABLE visits ADD COLUMN photo_path TEXT');
      }
    },
  );
  Future<void> recoverStuckSyncing() async {
    await (await database).update(
      'visits',
      {'sync_status': 'pending'},
      where: 'sync_status = ?',
      whereArgs: ['syncing'],
    );
  }

  Future<void> insert(Map<String, Object?> m) async {
    await (await database).insert(
      'visits',
      m,
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<List<Map<String, Object?>>> all() async =>
      (await database).query('visits', orderBy: 'visited_at DESC');
  Future<Map<String, Object?>?> byId(String id) async {
    final r = await (await database).query(
      'visits',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return r.isEmpty ? null : r.first;
  }

  Future<void> status(
    String id,
    String value, {
    int? retryCount,
    String? lastError,
  }) async {
    await (await database).update(
      'visits',
      {
        'sync_status': value,
        'retry_count': retryCount,
        'last_error': lastError,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
