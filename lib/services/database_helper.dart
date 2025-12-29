import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/workout.dart';

/// Service SQLite pour la persistance des données
/// Singleton avec initialisation de la DB
class SQLiteService {
  static final SQLiteService _instance = SQLiteService._internal();
  factory SQLiteService() => _instance;
  SQLiteService._internal();

  static Database? _database;

  /// Obtenir l'instance de la base de données
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Initialisation de la base
  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'fitness_log.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Création des tables
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE workouts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId TEXT NOT NULL,
        notes TEXT,
        activityType TEXT NOT NULL,
        duration INTEGER NOT NULL,
        calories INTEGER NOT NULL,
        date TEXT NOT NULL,
        latitude REAL,
        longitude REAL
      )
    ''');

    await db.execute('''
      CREATE TABLE user_goals(
        userId TEXT PRIMARY KEY,
        target REAL NOT NULL
      )
    ''');
  }

  /// Migration
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('DROP TABLE IF EXISTS user_goals');
      await db.execute('''
        CREATE TABLE user_goals(
          userId TEXT PRIMARY KEY,
          target REAL NOT NULL
        )
      ''');
    }
  }

  /// Ajouter une séance
  Future<int> createWorkout(Workout workout) async {
    final db = await database;
    return await db.insert(
      'workouts',
      workout.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Toutes les séances
  Future<List<Workout>> getWorkouts() async {
    final db = await database;
    final maps = await db.query(
      'workouts',
      orderBy: 'date DESC',
    );
    return maps.map((e) => Workout.fromMap(e)).toList();
  }

  /// Séance par ID
  Future<Workout?> getWorkoutById(int id) async {
    final db = await database;
    final maps = await db.query(
      'workouts',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Workout.fromMap(maps.first);
  }

  /// Modifier
  Future<int> updateWorkout(Workout workout) async {
    final db = await database;
    return await db.update(
      'workouts',
      workout.toMap(),
      where: 'id = ?',
      whereArgs: [workout.id],
    );
  }

  /// Supprimer
  Future<int> deleteWorkout(int id) async {
    final db = await database;
    return await db.delete(
      'workouts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Dupliquer
  Future<int> duplicateWorkout(int id) async {
    final workout = await getWorkoutById(id);
    if (workout == null) {
      throw Exception('Workout not found');
    }

    final duplicatedWorkout = workout.copyWith(
      id: null,
      date: DateTime.now(),
    );

    return await createWorkout(duplicatedWorkout);
  }

  /// Filtrer par période
  Future<List<Workout>> getWorkoutsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await database;
    final maps = await db.query(
      'workouts',
      where: 'date >= ? AND date <= ?',
      whereArgs: [
        startDate.toIso8601String(),
        endDate.toIso8601String(),
      ],
      orderBy: 'date DESC',
    );
    return maps.map((e) => Workout.fromMap(e)).toList();
  }

  /// Filtrer par sport
  Future<List<Workout>> getWorkoutsByType(String activityType) async {
    final db = await database;
    final maps = await db.query(
      'workouts',
      where: 'activityType = ?',
      whereArgs: [activityType],
      orderBy: 'date DESC',
    );
    return maps.map((e) => Workout.fromMap(e)).toList();
  }

  /// Séances d’une semaine
  Future<List<Workout>> getWorkoutsByWeek(DateTime weekDate) async {
    final startOfWeek =
        weekDate.subtract(Duration(days: weekDate.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));

    final start =
        DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    final end = DateTime(
        endOfWeek.year, endOfWeek.month, endOfWeek.day, 23, 59, 59);

    return await getWorkoutsByDateRange(start, end);
  }

  /// Fermer la DB
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
