import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// The SQLite table. Deals in rows; knows nothing about entities.
class VisitLocalDataSource {
  VisitLocalDataSource({DatabaseFactory? factory, this.path})
      : _injectedFactory = factory;

  static const _table = 'visits';

  final DatabaseFactory? _injectedFactory;
  final String? path;
  Database? _db;

  /// Opened on first use, so a failure to open reaches the screen as an error
  /// with a retry instead of stopping the app from starting.
  Future<Database> _open() async {
    final open = _db;
    if (open != null) return open;
    final factory = _injectedFactory ?? databaseFactory;
    final dbPath =
        path ?? p.join(await factory.getDatabasesPath(), 'visits.db');
    return _db = await factory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(version: 1, onCreate: _create),
    );
  }

  static Future<void> _create(Database db, int version) => db.execute('''
        CREATE TABLE $_table (
          id TEXT PRIMARY KEY,
          shop_name TEXT NOT NULL,
          outcome TEXT NOT NULL,
          note TEXT NOT NULL,
          created_at INTEGER NOT NULL,
          synced_at INTEGER,
          attempts INTEGER NOT NULL DEFAULT 0,
          next_attempt_at INTEGER,
          last_error TEXT
        )
      ''');

  Future<void> insert(Map<String, Object?> row) async =>
      (await _open()).insert(_table, row);

  Future<void> update(Map<String, Object?> row) async => (await _open())
      .update(_table, row, where: 'id = ?', whereArgs: [row['id']]);

  Future<List<Map<String, Object?>>> createdBetween(
    DateTime start,
    DateTime end,
  ) async =>
      (await _open()).query(
        _table,
        where: 'created_at >= ? AND created_at < ?',
        whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
        orderBy: 'created_at DESC',
      );

  Future<List<Map<String, Object?>>> unsynced() async => (await _open())
      .query(_table, where: 'synced_at IS NULL', orderBy: 'created_at ASC');

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
