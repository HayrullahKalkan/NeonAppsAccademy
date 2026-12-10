import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../constants/database_constants.dart';

class DatabaseHelper {
  Future<Database>? _database;

  Future<Database> get database {
    return _database ??= _initDatabase();
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();

    final path = join(databasePath, DatabaseConstants.databaseName);

    return openDatabase(
      path,
      version: DatabaseConstants.databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.citizenTable} (
        ${DatabaseConstants.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.name} TEXT NOT NULL,
        ${DatabaseConstants.surname} TEXT NOT NULL,
        ${DatabaseConstants.age} INTEGER NOT NULL CHECK(age >= 0),
        ${DatabaseConstants.email} TEXT NOT NULL,
        ${DatabaseConstants.occupation} TEXT NOT NULL,
        ${DatabaseConstants.city} TEXT NOT NULL
      )
    ''');
  }
}
