import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'dart:io';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('dating_app.db');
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
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const textTypeNullable = 'TEXT';
    const intType = 'INTEGER NOT NULL';

    await db.execute('''
    CREATE TABLE users (
      id $idType,
      full_name $textType,
      email $textType UNIQUE,
      password $textType,
      created_at $textType,
      updated_at $textType
    )
    ''');

    await db.execute('''
    CREATE TABLE preferences (
      id $idType,
      user_id $intType,
      gender $textTypeNullable,
      birthday $textTypeNullable,
      bio $textTypeNullable,
      location $textTypeNullable,
      profile_photo_path $textTypeNullable,
      interests $textTypeNullable,
      created_at $textType,
      updated_at $textType,
      FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
    )
    ''');
  }

  String hashPassword(String password) {
    final bytes = utf8.encode(password);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  bool verifyPassword(String password, String hashedPassword) {
    final hash = hashPassword(password);
    return hash == hashedPassword;
  }

  Future<int> insertUser(Map<String, dynamic> user) async {
    final db = await instance.database;
    user['password'] = hashPassword(user['password']);
    final now = DateTime.now().toIso8601String();
    user['created_at'] = now;
    user['updated_at'] = now;
    return await db.insert('users', user);
  }

  Future<int> insertPreferences(Map<String, dynamic> preferences) async {
    final db = await instance.database;
    final now = DateTime.now().toIso8601String();
    preferences['created_at'] = now;
    preferences['updated_at'] = now;
    return await db.insert('preferences', preferences);
  }

  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<Map<String, dynamic>?> getUserById(int id) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<bool> checkEmailExists(String email) async {
    final user = await getUserByEmail(email);
    return user != null;
  }

  Future<Map<String, dynamic>?> getPreferencesByUserId(int userId) async {
    final db = await instance.database;
    final result = await db.query(
      'preferences',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<Map<String, dynamic>?> getCompleteUserProfile(String email) async {
    final user = await getUserByEmail(email);
    if (user != null) {
      final preferences = await getPreferencesByUserId(user['id'] as int);
      return {'user': user, 'preferences': preferences};
    }
    return null;
  }

  Future<int> updateUser(int id, Map<String, dynamic> user) async {
    final db = await instance.database;
    user['updated_at'] = DateTime.now().toIso8601String();
    return await db.update(
      'users',
      user,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updatePreferences(int userId, Map<String, dynamic> preferences) async {
    final db = await instance.database;
    preferences['updated_at'] = DateTime.now().toIso8601String();
    return await db.update(
      'preferences',
      preferences,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  Future<int> deleteUser(int id) async {
    final db = await instance.database;
    return await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await instance.database;
    return await db.query('users');
  }

  Future<Map<String, dynamic>?> login(String email, String password) async {
    final user = await getUserByEmail(email);
    if (user != null && verifyPassword(password, user['password'] as String)) {
      return await getCompleteUserProfile(email);
    }
    return null;
  }

  Future close() async {
    final db = await instance.database;
    await db.close();
  }

  // -------------------------------
  // ✅ RESET DATABASE METHOD
  // Deletes the database file completely
  Future<void> resetDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'dating_app.db');

    // Close database if open
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }

    // Delete the database file
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }

    // Reinitialize database
    _database = await _initDB('dating_app.db');
  }
}
