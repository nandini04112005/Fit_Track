
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class WorkoutStore {
  static Database? _database;

  static Future<Database> get _db async {
    if (_database != null) return _database!;

    final directory = await getApplicationDocumentsDirectory();

    _database = await openDatabase(
      p.join(directory.path, 'fittrack_workouts.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE workouts (
            id TEXT PRIMARY KEY,
            uid TEXT NOT NULL,
            workoutType TEXT NOT NULL,
            startedAt TEXT NOT NULL,
            endedAt TEXT,
            durationSeconds INTEGER NOT NULL DEFAULT 0,
            distanceKm REAL NOT NULL DEFAULT 0,
            calories REAL NOT NULL DEFAULT 0,
            status TEXT NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_workouts_uid ON workouts(uid)',
        );
      },
    );

    return _database!;
  }

  static Future<void> saveWorkout(
    String uid,
    Map<String, dynamic> workout,
  ) async {
    final db = await _db;
    final id = workout['id'] as String;

    final rows = await db.query(
      'workouts',
      where: 'id = ? AND uid = ?',
      whereArgs: [id, uid],
      limit: 1,
    );

    final existing = rows.isEmpty
        ? <String, dynamic>{}
        : Map<String, dynamic>.from(rows.first);

    final merged = <String, dynamic>{
      ...existing,
      ...workout,
      'uid': uid,
    };

    await db.insert(
      'workouts',
      merged,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<Map<String, dynamic>>> getWorkouts(
    String uid,
  ) async {
    final db = await _db;
    final rows = await db.query(
      'workouts',
      where: 'uid = ?',
      whereArgs: [uid],
      orderBy: 'startedAt DESC',
    );

    return rows
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
  }
}
