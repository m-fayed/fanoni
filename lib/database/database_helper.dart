import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('app.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE user(
      id INTEGER PRIMARY KEY,
      name TEXT,
      bio TEXT,
      profile_image TEXT,
      cv_url TEXT,
      is_synced INTEGER
    )
    ''');

    // إنشاء صف فارغ للمستخدم الأول
    await db.insert('user', {'id': 1, 'is_synced': 0});
  }

  Future<Map<String, dynamic>?> getCurrentUser() async {
    final db = await instance.database;
    final result = await db.query('user', where: 'id = ?', whereArgs: [1]);
    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  Future<int> updateUser(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.update(
      'user',
      row,
      where: 'id = ?',
      whereArgs: [1],
    );
  }
}
