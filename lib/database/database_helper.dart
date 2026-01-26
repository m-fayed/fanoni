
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

    // جدول لحفظ التعليقات المعجبة
    await db.execute('''
    CREATE TABLE comment_likes(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      post_id TEXT NOT NULL,
      comment_id TEXT NOT NULL,
      is_liked INTEGER DEFAULT 1,
      likes_count INTEGER DEFAULT 0,
      UNIQUE(post_id, comment_id)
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

  // دوال إدارة الإعجابات بالتعليقات
  Future<void> saveCommentLike(
    String postId,
    String commentId,
    bool isLiked,
    int likesCount,
  ) async {
    final db = await instance.database;
    await db.insert(
      'comment_likes',
      {
        'post_id': postId,
        'comment_id': commentId,
        'is_liked': isLiked ? 1 : 0,
        'likes_count': likesCount,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getCommentLike(
    String postId,
    String commentId,
  ) async {
    final db = await instance.database;
    final result = await db.query(
      'comment_likes',
      where: 'post_id = ? AND comment_id = ?',
      whereArgs: [postId, commentId],
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<List<Map<String, dynamic>>> getAllCommentLikes() async {
    final db = await instance.database;
    return await db.query('comment_likes');
  }
}
