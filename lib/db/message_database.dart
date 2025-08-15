import 'package:app_nhan_tin/model/user.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../model/message.dart';

class MessageDatabase {
  static final MessageDatabase instance = MessageDatabase._init();
  static Database? _database;

  MessageDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('messages.db');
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
      CREATE TABLE messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        senderId TEXT,
        receiverId TEXT,
        content TEXT,
        type TEXT,
        timestamp TEXT,
        status TEXT,
      )
    ''');
  }

  Future<void> insertMessage(Message message) async {
    final db = await instance.database;
    await db.insert(
      'messages',
      message.toMap(), // đảm bảo có đủ senderid, receiverid, content, timestamp
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }


  Future<List<Message>> getMessages(String user1, String user2) async {
    final db = await instance.database;

    final result = await db.query(
      'messages',
      where: '(senderId = ? AND receiverId = ?) OR (senderId = ? AND receiverId = ?)',
      whereArgs: [user1, user2, user2, user1],
      orderBy: 'timestamp ASC',
    );

    return result.map((map) => Message.fromMap(map)).toList();
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }

  Future<void> deleteAllMessages() async {
    final db = await instance.database;
    await db.delete('messages');
  }

  Future<void> deleteMessage(int messageId) async {
    final db = await instance.database;
    await db.delete('messages', where: 'id = ?', whereArgs: [messageId]);
  }

  Future<int> registerUser(User user) async {
    final db = await instance.database;
    return await db.insert('users', user.toJson());
  }


}
