import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../model/user.dart';
class UserDatabase {
  static final UserDatabase instance = UserDatabase._init();
  static Database? _database;

  UserDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('chat_app.db');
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
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        password TEXT NOT NULL,
        name TEXT,
        sex INTEGER,
        age INTEGER,
        dateOfBirth TEXT,
        gmail TEXT,
        phone TEXT,
        avatar TEXT
      );
    ''');
  }
  Future<void> updateUser(User user) async {
    final db = await instance.database;
    await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }
  Future<void> createUser({
    required String id,
    required String password,
    String? name,
  }) async {
    final db = await instance.database;

    await db.insert(
      'users',
      {
        'id': id,
        'password': password,
        'name': name ?? '',
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  Future<bool> registerUser(String id, String password, String name, int sex, DateTime dateOfBirth, String gmail, String phone) async {
    final db = await instance.database;
    final result = await db.insert(
      'users',
      {
        'id': id,
        'password': password,
        'name': name,
        'sex': sex,
        'dateOfBirth': dateOfBirth.toIso8601String(),
        'gmail': gmail,
        'phone': phone,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return result != -1;
  }

  Future<bool> loginUser(String id, String password) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'id = ? AND password = ?',
      whereArgs: [id, password],
    );
    return result.isNotEmpty;
  }
  Future<List<String>> getAllUsersIds() async {
    final db = await instance.database;
    final result = await db.query('users', columns: ['id']);
    return result.map((row) => row['id'].toString()).toList();
  }
  Future<List<User>> getAllUsers() async{
    final db = await instance.database;
    final result = await db.query('users');
    return result.map((map) => User.fromMap(map)).toList();
  }
  Future close() async {
    final db = await _database;
    db?.close();
  }

  Future<User?> getUserById(String id) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (result.isNotEmpty) {
      return User.fromMap(result.first);
    } else {
      return null; // không tìm thấy user
    }
  }
}
