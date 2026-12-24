import 'dart:async';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/recipe_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init(); // Singleton pattern: Ensures only one instance of DatabaseHelper exists
  // throughout the app's lifecycle, providing a single point of access to the database.
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('before_iftar.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // 1. Recipes Table
    await db.execute('''
      CREATE TABLE recipes (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        difficulty TEXT NOT NULL,
        cookingTimeSeconds INTEGER NOT NULL,
        requiredIngredients TEXT NOT NULL,
        isUnlocked INTEGER NOT NULL
      )
    ''');

    // 2. High Scores / History Table
    await db.execute('''
      CREATE TABLE game_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        recipeId TEXT NOT NULL,
        secondsLeft INTEGER NOT NULL,
        completedAt TEXT NOT NULL
      )
    ''');

    await _createSettingsTable(db);

    // Seed default recipes into SQLite
    for (final recipe in sampleRecipes) {
      await db.insert('recipes', {
        'id': recipe.id,
        'name': recipe.name,
        'description': recipe.description,
        'difficulty': recipe.difficulty,
        'cookingTimeSeconds': recipe.cookingTimeSeconds,
        'requiredIngredients': recipe.requiredIngredients.join(','),
        'isUnlocked': recipe.isUnlocked ? 1 : 0,
      });
    }
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createSettingsTable(db);
    }
  }

  Future<void> _createSettingsTable(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
    await db.insert('settings', {
      'key': 'audio_muted',
      'value': '0',
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<bool> isAudioMuted() async {
    final db = await instance.database;
    final rows = await db.query(
      'settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: ['audio_muted'],
      limit: 1,
    );
    return rows.isNotEmpty && rows.first['value'] == '1';
  }

  Future<void> setAudioMuted(bool muted) async {
    final db = await instance.database;
    await db.insert('settings', {
      'key': 'audio_muted',
      'value': muted ? '1' : '0',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // --- CRUD Operations ---

  Future<List<Recipe>> getAllRecipes() async {
    final db = await instance.database;

    // 1. Print the actual database file location on your physical Samsung device
    print('\n================ [SQLITE PROOF] ================');
    print('📂 DB FILE PATH: ${db.path}');

    // 2. Query the raw SQLite table
    final maps = await db.query('recipes');
    print('📊 TOTAL ROWS FETCHED: ${maps.length}');

    // 3. Print every row fetched directly from SQLite
    for (var i = 0; i < maps.length; i++) {
      final row = maps[i];
      print(
        '   [$i] ID: ${row['id']} | Name: "${row['name']}" | Unlocked: ${row['isUnlocked']}',
      );
    }
    print('================================================\n');

    return maps.map((map) {
      return Recipe(
        id: map['id'] as String,
        name: map['name'] as String,
        description: map['description'] as String,
        difficulty: map['difficulty'] as String,
        cookingTimeSeconds: map['cookingTimeSeconds'] as int,
        requiredIngredients: (map['requiredIngredients'] as String).split(','),
        isUnlocked: (map['isUnlocked'] as int) == 1,
      );
    }).toList();
  }

  Future<int> saveGameRecord(String recipeId, int secondsLeft) async {
    final db = await instance.database;
    return await db.insert('game_records', {
      'recipeId': recipeId,
      'secondsLeft': secondsLeft,
      'completedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getBestScores() async {
    final db = await instance.database;
    return await db.query(
      'game_records',
      orderBy: 'secondsLeft DESC',
      limit: 5,
    );
  }

  // Add or verify inside DatabaseHelper class:
  Future<List<Map<String, dynamic>>> getLeaderboard() async {
    final db = await instance.database;
    // Get top 10 fastest finishes (highest seconds remaining means fastest cook)
    return await db.rawQuery('''
      SELECT r.name as recipeName, g.secondsLeft, g.completedAt
      FROM game_records g
      JOIN recipes r ON g.recipeId = r.id
      ORDER BY g.secondsLeft DESC
      LIMIT 10
    ''');
  }
}
