import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('asthma_predictor.db');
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
    const integerType = 'INTEGER NOT NULL';

    await db.execute('''
      CREATE TABLE users (
        id $idType,
        email $textType UNIQUE,
        password $textType,
        name $textType,
        created_at $textType
      )
    ''');

    await db.execute('''
      CREATE TABLE predictions (
        id $idType,
        user_id $integerType,
        age $integerType,
        gender $textType,
        symptoms $textType,
        severity $textType,
        risk_level $textType,
        confidence $textType,
        recommendations $textType,
        created_at $textType,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');
  }

  String hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<Map<String, dynamic>?> createUser({
    required String email,
    required String password,
    required String name,
  }) async {
    final db = await database;

    final hashedPassword = hashPassword(password);
    final now = DateTime.now().toIso8601String();

    try {
      final id = await db.insert('users', {
        'email': email.toLowerCase(),
        'password': hashedPassword,
        'name': name,
        'created_at': now,
      });

      return {
        'id': id,
        'email': email,
        'name': name,
        'created_at': now,
      };
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> authenticateUser({
    required String email,
    required String password,
  }) async {
    final db = await database;
    final hashedPassword = hashPassword(password);

    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email.toLowerCase(), hashedPassword],
    );

    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  Future<int> savePrediction(Map<String, dynamic> prediction) async {
    final db = await database;
    return await db.insert('predictions', prediction);
  }

  Future<List<Map<String, dynamic>>> getUserPredictions(int userId) async {
    final db = await database;
    return await db.query(
      'predictions',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
  }

  Future<void> deletePrediction(int id) async {
    final db = await database;
    await db.delete(
      'predictions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    final db = await database;
    db.close();
  }
}