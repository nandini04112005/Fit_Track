import 'package:flutter/foundation.dart';

import '../repositories/workout_repository.dart';

class WorkoutProvider extends ChangeNotifier {
  final WorkoutRepository _repository;

  WorkoutProvider(this._repository);

  bool _loading = false;
  String? _error;
  List<Map<String, dynamic>> _workouts = [];
  Map<String, dynamic> _analytics = {
    'totalWorkouts': 0,
    'totalDurationSeconds': 0,
    'totalCalories': 0.0,
  };

  bool get loading => _loading;
  String? get error => _error;

  List<Map<String, dynamic>> get workouts =>
      List.unmodifiable(_workouts);

  Map<String, dynamic> get analytics =>
      Map.unmodifiable(_analytics);

  Future<void> loadWorkouts(String uid) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _workouts = await _repository.getWorkouts(uid);
      _analytics = await _repository.getAnalytics(uid);
    } catch (e) {
      _error = 'Could not load workout history.';
      debugPrint('WorkoutProvider.loadWorkouts: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  
  Future<void> saveWorkout(
    String uid,
    Map<String, dynamic> workout,
  ) async {
    try {
      await _repository.saveWorkout(uid, workout);

      final id = workout['id']?.toString();
      final index = _workouts.indexWhere(
        (item) => item['id']?.toString() == id,
      );

      if (index >= 0) {
        _workouts[index] = {
          ..._workouts[index],
          ...workout,
          'uid': uid,
        };
      } else {
        _workouts = [
          {...workout, 'uid': uid},
          ..._workouts,
        ];
      }

      // Recalculate summary metrics from the loaded workout list.
      final completed = _workouts
          .where((item) => item['status'] == 'completed');

      _analytics = {
        'totalWorkouts': completed.length,
        'totalDurationSeconds': completed.fold<int>(
          0,
          (total, item) =>
              total + ((item['durationSeconds'] as num?)?.toInt() ?? 0),
        ),
        'totalCalories': completed.fold<double>(
          0,
          (total, item) =>
              total + ((item['calories'] as num?)?.toDouble() ?? 0),
        ),
      };

      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Could not save workout.';
      debugPrint('WorkoutProvider.saveWorkout: $e');
      notifyListeners();
      rethrow;
    }
  }

  Future<void> saveProgress({
    required String uid,
    required String sessionId,
    required int exerciseIndex,
    required Map<String, List<bool>> completedSets,
    required List<int> completedExercises,
  }) async {
    try {
      await _repository.saveProgress(
        uid: uid,
        sessionId: sessionId,
        exerciseIndex: exerciseIndex,
        completedSets: completedSets,
        completedExercises: completedExercises,
      );
    } catch (e) {
      _error = 'Could not save exercise progress.';
      debugPrint('WorkoutProvider.saveProgress: $e');
      notifyListeners();
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getProgress({
    required String uid,
    required String sessionId,
  }) {
    return _repository.getProgress(
      uid: uid,
      sessionId: sessionId,
    );
  }
}