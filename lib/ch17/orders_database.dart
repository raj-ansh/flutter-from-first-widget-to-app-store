import 'package:sqflite/sqflite.dart';

// #docregion open
/// The orders cache: a SQLite database with one table.
class OrdersDatabase {
  OrdersDatabase._(this._db);

  final Database _db;

  static const version = 2;

  /// Opens (and if needed creates or upgrades) the database. Tests pass
  /// the factory from sqflite_common_ffi, which runs on the computer.
  static Future<OrdersDatabase> open({
    String name = 'orders.db',
    DatabaseFactory? factory,
  }) async {
    final f = factory ?? databaseFactory;
    // The platform's folder for databases (tests set their own).
    final path = '${await f.getDatabasesPath()}/$name';
    final db = await f.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: version,
        onCreate: (db, version) => db.execute(_createOrders),
        onUpgrade: _upgrade,
      ),
    );
    return OrdersDatabase._(db);
  }

  static const _createOrders = '''
    CREATE TABLE orders (
      id INTEGER PRIMARY KEY,
      customer TEXT NOT NULL,
      total INTEGER NOT NULL,
      status TEXT NOT NULL,
      cached_at INTEGER NOT NULL DEFAULT 0
    )''';

  /// Runs every step between the old and the new version, in order, so
  /// a user who skipped releases is upgraded correctly too.
  static Future<void> _upgrade(Database db, int from, int to) async {
    if (from < 2) {
      // Version 2 added the time each row was cached.
      await db.execute(
        'ALTER TABLE orders ADD COLUMN cached_at INTEGER NOT NULL DEFAULT 0',
      );
    }
  }
  // #enddocregion open

  // #docregion queries
  /// Replaces the whole cache in one transaction: readers see either the
  /// old list or the new one, never half of each.
  Future<void> replaceAll(List<Map<String, Object?>> orders) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.transaction((txn) async {
      final batch = txn.batch();
      batch.delete('orders');
      for (final order in orders) {
        batch.insert('orders', {...order, 'cached_at': now});
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<Map<String, Object?>>> all() =>
      _db.query('orders', columns: _columns, orderBy: 'id');

  /// Values go in whereArgs, never into the SQL string itself.
  Future<List<Map<String, Object?>>> withStatus(String status) => _db.query(
    'orders',
    columns: _columns,
    where: 'status = ?',
    whereArgs: [status],
    orderBy: 'id',
  );

  Future<int> updateStatus(int id, String status) => _db.update(
    'orders',
    {'status': status},
    where: 'id = ?',
    whereArgs: [id],
  );

  /// When the cache was last filled, or null if it is empty.
  Future<DateTime?> cachedAt() async {
    final rows = await _db.rawQuery('SELECT MAX(cached_at) AS t FROM orders');
    final t = rows.single['t'] as int?;
    return t == null ? null : DateTime.fromMillisecondsSinceEpoch(t);
  }

  static const _columns = ['id', 'customer', 'total', 'status'];

  Future<void> close() => _db.close();
  // #enddocregion queries
}
