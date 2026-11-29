import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'profile_store.dart';

class DailyBurnService {
  DailyBurnService._();

  static final DailyBurnService instance = DailyBurnService._();

  static final ValueNotifier<double> caloriesBurned =
      ValueNotifier<double>(0);

  static final ValueNotifier<double> dailyTarget =
      ValueNotifier<double>(200);

  String? _uid;
  String _date = _today();
  double _weightKg = 65;
  int _steps = 0;

  double _previewCalories = 0;

  String? _activeWorkoutId;
  int _activeStartSteps = 0;

  Map<String, double> _workoutCalories = {};
  Map<String, int> _excludedWorkoutSteps = {};

  SharedPreferences? _prefs;

  static String _today() {
    final now = DateTime.now();

    return '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  String get _prefix => 'fittrack_burn_${_uid}_$_date';

  Future<void> initialize({String? uid}) async {
    final currentUid =
        uid ?? FirebaseAuth.instance.currentUser?.uid;

    if (currentUid == null) return;

    final today = _today();

    if (_uid == currentUid &&
        _date == today &&
        _prefs != null) {
      return;
    }

    _uid = currentUid;
    _date = today;

    _prefs = await SharedPreferences.getInstance();

    final profile =
        await ProfileStore.getProfile(currentUid);

    final weight = profile?['currentWeightKg'];

    if (weight is num && weight > 0) {
      _weightKg = weight.toDouble();
    }

    dailyTarget.value = targetForProfile(profile);

    _workoutCalories = _decodeDoubleMap(
      _prefs!.getString('${_prefix}_workouts'),
    );

    _excludedWorkoutSteps = _decodeIntMap(
      _prefs!.getString('${_prefix}_excluded_steps'),
    );

    _activeWorkoutId =
        _prefs!.getString('${_prefix}_active_id');

    _activeStartSteps =
        _prefs!.getInt('${_prefix}_active_start_steps') ?? 0;

    _previewCalories =
        _prefs!.getDouble('${_prefix}_active_preview') ?? 0;

    _recalculate();
  }

  static double targetForProfile(
    Map<String, dynamic>? profile,
  ) {
    final activity =
        profile?['activityLevel']?.toString() ??
            'Lightly Active';

    final goal =
        profile?['fitnessGoal']?.toString() ??
            'Maintain Weight';

    final base = switch (activity) {
      'Sedentary' => 150.0,
      'Lightly Active' => 200.0,
      'Moderately Active' => 300.0,
      'Highly Active' => 400.0,
      _ => 200.0,
    };

    // These are configurable app targets, not medical prescriptions.
    final multiplier = switch (goal) {
      'Lose Weight' => 1.15,
      'Gain Weight' => 0.75,
      'Build Muscle' => 1.0,
      'Maintain Weight' => 0.9,
      _ => 0.9,
    };

    return (base * multiplier).roundToDouble();
  }

  Map<String, double> _decodeDoubleMap(String? value) {
    if (value == null) return {};

    try {
      final decoded = jsonDecode(value) as Map;

      return decoded.map(
        (key, item) => MapEntry(
          key.toString(),
          (item as num).toDouble(),
        ),
      );
    } catch (_) {
      return {};
    }
  }

  Map<String, int> _decodeIntMap(String? value) {
    if (value == null) return {};

    try {
      final decoded = jsonDecode(value) as Map;

      return decoded.map(
        (key, item) => MapEntry(
          key.toString(),
          (item as num).toInt(),
        ),
      );
    } catch (_) {
      return {};
    }
  }

  Future<void> _checkDate() async {
    if (_date == _today()) return;

    final uid = _uid;

    if (uid == null) return;

    await initialize(uid: uid);
  }

  Future<void> updateSteps(int steps) async {
    await _checkDate();

    _steps = steps < 0 ? 0 : steps;

    _recalculate();
  }

  Future<void> startWorkout(
    String sessionId,
    int currentSteps,
  ) async {
    await _checkDate();

    _activeWorkoutId = sessionId;
    _activeStartSteps = currentSteps;
    _previewCalories = 0;

    await _prefs?.setString(
      '${_prefix}_active_id',
      sessionId,
    );

    await _prefs?.setInt(
      '${_prefix}_active_start_steps',
      currentSteps,
    );

    await _prefs?.setDouble(
      '${_prefix}_active_preview',
      0,
    );

    _recalculate();
  }

  Future<void> restoreActiveWorkout(
    String sessionId,
  ) async {
    await _checkDate();

    if (_activeWorkoutId != sessionId) {
      _activeWorkoutId = sessionId;

      _activeStartSteps =
          _prefs?.getInt(
            '${_prefix}_active_start_steps',
          ) ??
          _steps;

      await _prefs?.setString(
        '${_prefix}_active_id',
        sessionId,
      );
    }

    _recalculate();
  }

  Future<void> updateWorkoutPreview(
    String sessionId,
    double calories,
  ) async {
    await _checkDate();

    if (_activeWorkoutId != sessionId) return;

    _previewCalories =
        calories.isFinite && calories > 0
            ? calories
            : 0;

    await _prefs?.setDouble(
      '${_prefix}_active_preview',
      _previewCalories,
    );

    _recalculate();
  }

  Future<void> completeWorkout({
    required String sessionId,
    required double calories,
    required int endingSteps,
  }) async {
    await _checkDate();

    _workoutCalories[sessionId] =
        calories < 0 ? 0 : calories;

    _excludedWorkoutSteps[sessionId] =
        (endingSteps - _activeStartSteps)
            .clamp(0, 1000000);

    await _prefs?.setString(
      '${_prefix}_workouts',
      jsonEncode(_workoutCalories),
    );

    await _prefs?.setString(
      '${_prefix}_excluded_steps',
      jsonEncode(_excludedWorkoutSteps),
    );

    if (_activeWorkoutId == sessionId) {
      _activeWorkoutId = null;
      _previewCalories = 0;

      await _prefs?.remove(
        '${_prefix}_active_id',
      );

      await _prefs?.remove(
        '${_prefix}_active_start_steps',
      );

      await _prefs?.remove(
        '${_prefix}_active_preview',
      );
    }

    _recalculate();
  }

  double estimateWorkoutCalories(
    String workoutType,
    int durationSeconds,
  ) {
    final name = workoutType.toLowerCase();

    final met = name.contains('run')
        ? 8.0
        : name.contains('cycle') ||
                name.contains('bike')
            ? 7.0
            : name.contains('walk')
                ? 3.5
                : name.contains('yoga') ||
                        name.contains('stretch')
                    ? 2.5
                    : name.contains('strength') ||
                            name.contains('weight') ||
                            name.contains('muscle')
                        ? 5.0
                        : 4.5;

    return met *
        3.5 *
        _weightKg /
        200 *
        (durationSeconds / 60);
  }

  void _recalculate() {
    final excluded = _excludedWorkoutSteps.values.fold<int>(
      0,
      (total, steps) => total + steps,
    );

    final activeSteps = _activeWorkoutId == null
        ? 0
        : (_steps - _activeStartSteps)
            .clamp(0, 1000000);

    final eligibleSteps =
        (_steps - excluded - activeSteps)
            .clamp(0, 100000000);

    // Approximation: 0.0005 kcal per step per kg body weight.
    final walkingCalories =
        eligibleSteps * _weightKg * 0.0005;

    final completedCalories =
        _workoutCalories.values.fold<double>(
      0,
      (total, calories) => total + calories,
    );

    caloriesBurned.value =
        walkingCalories +
        completedCalories +
        _previewCalories;
  }
}