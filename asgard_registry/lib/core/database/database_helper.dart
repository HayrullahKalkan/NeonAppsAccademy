import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../constants/database_constants.dart';

class DatabaseHelper {
  final DatabaseFactory? _factory;
  Future<Database>? _database;
  Future<void>? _closing;

  DatabaseHelper({this._factory});

  Future<Database> get database async {
    while (_closing != null) {
      await _closing;
    }
    return _database ??= _openWithRetry();
  }

  Future<Database> _openWithRetry() async {
    try {
      return await _initDatabase();
    } catch (_) {
      _database = null;
      rethrow;
    }
  }

  Future<void> close() {
    final closing = _closing;
    if (closing != null) return closing;
    final database = _database;
    if (database == null) return Future.value();
    _database = null;
    return _closing = _closeDatabase(database)
        .whenComplete(() => _closing = null);
  }

  Future<void> _closeDatabase(Future<Database> database) async {
    Database connection;
    try {
      connection = await database;
    } catch (_) {
      return; // A failed open has no connection to close.
    }
    await connection.close();
  }

  Future<Database> _initDatabase() async {
    final factory = _factory ?? databaseFactory;
    final databasePath = await factory.getDatabasesPath();

    final path = join(databasePath, DatabaseConstants.databaseName);

    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: DatabaseConstants.databaseVersion,
        onCreate: _onCreate,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.citizenTable} (
        ${DatabaseConstants.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.name} TEXT NOT NULL,
        ${DatabaseConstants.surname} TEXT NOT NULL,
        ${DatabaseConstants.age} INTEGER NOT NULL CHECK(${DatabaseConstants.age} >= 0),
        ${DatabaseConstants.email} TEXT NOT NULL,
        ${DatabaseConstants.occupation} TEXT NOT NULL,
        ${DatabaseConstants.city} TEXT NOT NULL
      )
    ''');
  }
}
