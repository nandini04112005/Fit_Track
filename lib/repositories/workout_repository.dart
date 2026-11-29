import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/app_database.dart';

class WorkoutRepository {
  final AppDatabase _database;

  WorkoutRepository(this._database);
  Future<void> saveWorkout(
    String uid,
    Map<String, dynamic> workout,
  ) async {
    final id = workout['id']?.toString();

    if (id == null || id.isEmpty) {
      throw ArgumentError('Workout ID is required.');
    }

    final startedAt = DateTime.tryParse(
      workout['startedAt']?.toString() ?? '',
    );

    if (startedAt == null) {
      throw ArgumentError('A valid startedAt timestamp is required.');
    }

    final existing = await (_database.select(
      _database.workoutSessions,
    )..where((table) => table.id.equals(id) & table.uid.equals(uid)))
        .getSingleOrNull();

    final session = WorkoutSessionsCompanion(
      id: Value(id),
      uid: Value(uid),
      workoutType: Value(
        workout['workoutType']?.toString() ??
            existing?.workoutType ??
            'Workout',
      ),
      startedAt: Value(startedAt),
      endedAt: Value(
        workout.containsKey('endedAt')
            ? DateTime.tryParse(workout['endedAt']?.toString() ?? '')
            : existing?.endedAt,
      ),
      durationSeconds: Value(
        (workout['durationSeconds'] as num?)?.toInt() ??
            existing?.durationSeconds ??
            0,
      ),
      distanceKm: Value(
        (workout['distanceKm'] as num?)?.toDouble() ??
            existing?.distanceKm ??
            0,
      ),
      calories: Value(
        (workout['calories'] as num?)?.toDouble() ??
            existing?.calories ??
            0,
      ),
      status: Value(
        workout['status']?.toString() ?? existing?.status ?? 'in_progress',
      ),
    );

    await _database.transaction(() async {
      if (existing == null) {
        await _database.into(_database.workoutSessions).insert(session);
      } else {
        await (_database.update(_database.workoutSessions)
              ..where((table) =>
                  table.id.equals(id) & table.uid.equals(uid)))
            .write(session);
      }
    });
  }

  // Return a user's workouts, newest first.
  Future<List<Map<String, dynamic>>> getWorkouts(String uid) async {
    final sessions = await (_database.select(_database.workoutSessions)
          ..where((table) => table.uid.equals(uid))
          ..orderBy([
            (table) => OrderingTerm(
                  expression: table.startedAt,
                  mode: OrderingMode.desc,
                ),
          ]))
        .get();

    return sessions.map((session) {
      return <String, dynamic>{
        'id': session.id,
        'uid': session.uid,
        'workoutType': session.workoutType,
        'startedAt': session.startedAt.toIso8601String(),
        'endedAt': session.endedAt?.toIso8601String(),
        'durationSeconds': session.durationSeconds,
        'distanceKm': session.distanceKm,
        'calories': session.calories,
        'status': session.status,
      };
    }).toList();
  }
  Future<void> saveProgress({
    required String uid,
    required String sessionId,
    required int exerciseIndex,
    required Map<String, List<bool>> completedSets,
    required List<int> completedExercises,
  }) async {
    final progress = WorkoutProgressCompanion(
      uid: Value(uid),
      sessionId: Value(sessionId),
      exerciseIndex: Value(exerciseIndex),
      completedSetsJson: Value(jsonEncode(completedSets)),
      completedExercisesJson: Value(jsonEncode(completedExercises)),
    );

    await _database.into(_database.workoutProgress).insertOnConflictUpdate(
          progress,
        );
  }

  Future<Map<String, dynamic>?> getProgress({
    required String uid,
    required String sessionId,
  }) async {
    final result = await (_database.select(_database.workoutProgress)
          ..where((table) =>
              table.uid.equals(uid) & table.sessionId.equals(sessionId)))
        .getSingleOrNull();

    if (result == null) return null;

    return {
      'exerciseIndex': result.exerciseIndex,
      'completedSets': jsonDecode(result.completedSetsJson),
      'completedExercises': jsonDecode(result.completedExercisesJson),
    };
  }
  Future<Map<String, dynamic>> getAnalytics(String uid) async {
    final workouts = await getWorkouts(uid);

    final completed = workouts
        .where((workout) => workout['status'] == 'completed')
        .toList();

    final totalSeconds = completed.fold<int>(
      0,
      (total, workout) =>
          total + ((workout['durationSeconds'] as num?)?.toInt() ?? 0),
    );

    final totalCalories = completed.fold<double>(
      0,
      (total, workout) =>
          total + ((workout['calories'] as num?)?.toDouble() ?? 0),
    );

    return {
      'totalWorkouts': completed.length,
      'totalDurationSeconds': totalSeconds,
      'totalCalories': totalCalories,
    };
  }
}