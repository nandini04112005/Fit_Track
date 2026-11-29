
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class ProfileStore {
  static Database? _database;

  static Future<Database> get _db async {
    if (_database != null) return _database!;

    final directory = await getApplicationDocumentsDirectory();
    final databasePath = p.join(directory.path, 'fittrack.db');

    _database = await openDatabase(
      databasePath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE profiles (
            uid TEXT PRIMARY KEY,
            name TEXT,
            email TEXT,
            fitnessGoal TEXT,
            age INTEGER,
            gender TEXT,
            heightCm REAL,
            currentWeightKg REAL,
            targetWeightKg REAL,
            activityLevel TEXT,
            onboardingCompleted INTEGER NOT NULL DEFAULT 0,
            createdAt TEXT,
            updatedAt TEXT
          )
        ''');
      },
    );

    return _database!;
  }

  static Future<Map<String, dynamic>?> getProfile(String uid) async {
    final db = await _db;

    final rows = await db.query(
      'profiles',
      where: 'uid = ?',
      whereArgs: [uid],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    return Map<String, dynamic>.from(rows.first);
  }

  static Future<void> saveProfile(
    String uid,
    Map<String, dynamic> values,
  ) async {
    final db = await _db;

    // Preserve existing fields when updating only part of a profile.
    final existing = await getProfile(uid) ?? <String, dynamic>{};

    final merged = <String, dynamic>{
      ...existing,
      ...values,
      'uid': uid,
    };

    // SQLite supports INTEGER for boolean values, not Dart bool.
    final normalized = merged.map((key, value) {
      if (value is bool) {
        return MapEntry(key, value ? 1 : 0);
      }

      return MapEntry(key, value);
    });

    await db.insert(
      'profiles',
      normalized,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    debugPrint('PROFILE SAVED for user: $uid');
  }

  static Future<bool> hasCompletedOnboarding(String uid) async {
    final profile = await getProfile(uid);
    final value = profile?['onboardingCompleted'];

    return value == 1 || value == true;
  }
}
