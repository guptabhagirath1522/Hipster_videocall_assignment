import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../domain/user_list_model.dart';

class UserListLocalDataSource {
  static const String _tableName = 'cached_users';
  static const String _dbName = 'user_cache.db';
  static const int _dbVersion = 1;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(path, version: _dbVersion, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id INTEGER PRIMARY KEY,
        email TEXT NOT NULL,
        first_name TEXT NOT NULL,
        last_name TEXT NOT NULL,
        avatar TEXT NOT NULL,
        cached_at INTEGER NOT NULL
      )
    ''');
  }

  Future<void> cacheUsers(List<UserListItem> users) async {
    final db = await database;
    final batch = db.batch();

    // Clear existing cache
    batch.delete(_tableName);

    // Insert new users
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    for (final user in users) {
      batch.insert(_tableName, {
        'id': user.id,
        'email': user.email,
        'first_name': user.firstName,
        'last_name': user.lastName,
        'avatar': user.avatar,
        'cached_at': timestamp,
      });
    }

    await batch.commit();
  }

  Future<List<UserListItem>> getCachedUsers() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        _tableName,
        orderBy: 'id ASC',
      );

      return maps
          .map(
            (map) => UserListItem.fromJson({
              'id': map['id'],
              'email': map['email'],
              'first_name': map['first_name'],
              'last_name': map['last_name'],
              'avatar': map['avatar'],
            }),
          )
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> isCacheValid() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> result = await db.query(
        _tableName,
        columns: ['cached_at'],
        limit: 1,
      );

      if (result.isEmpty) return false;

      final cachedAt = result.first['cached_at'] as int;
      final now = DateTime.now().millisecondsSinceEpoch;
      const cacheValidityDuration = Duration(
        hours: 1,
      ); // Cache valid for 1 hour

      return (now - cachedAt) < cacheValidityDuration.inMilliseconds;
    } catch (e) {
      return false;
    }
  }

  Future<void> clearCache() async {
    final db = await database;
    await db.delete(_tableName);
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
