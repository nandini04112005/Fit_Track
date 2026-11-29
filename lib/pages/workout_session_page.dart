import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/workout_plan.dart';
import '../providers/workout_provider.dart';
import '../services/daily_burn_service.dart';
import '../services/step_counter_service.dart';

class WorkoutSessionPage extends StatefulWidget {
  final String workoutTitle;
  final WorkoutPlan? plan;

  const WorkoutSessionPage({
    super.key,
    required this.workoutTitle,
    this.plan,
  });

  @override
  State<WorkoutSessionPage> createState() => _WorkoutSessionPageState();
}

class _WorkoutSessionPageState extends State<WorkoutSessionPage> {
  Timer? _timer;

  Map<String, dynamic>? _session;

  int _elapsedSeconds = 0;
  int _lastSavedSecond = 0;
  int _exerciseIndex = 0;

  bool _loading = true;
  bool _saving = false;
  bool _finishing = false;

  String _status = 'not_started';

  final Map<int, List<bool>> _completedSets = {};
  final Set<int> _completedExercises = {};

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  List<WorkoutExercise> get _exercises =>
      widget.plan?.exercises ?? const <WorkoutExercise>[];

  WorkoutExercise? get _currentExercise {
    if (_exercises.isEmpty) return null;

    final safeIndex = _exerciseIndex.clamp(0, _exercises.length - 1);
    return _exercises[safeIndex];
  }

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  List<bool> _setsFor(int index) {
    final exercise = _exercises[index];
    final count = exercise.isTimed ? 0 : exercise.sets;

    return _completedSets.putIfAbsent(
      index,
      () => List<bool>.filled(count, false),
    );
  }

  bool _isExerciseCompleted(int index) {
    if (index < 0 || index >= _exercises.length) return false;

    final exercise = _exercises[index];

    if (exercise.isTimed) {
      return _completedExercises.contains(index);
    }

    final sets = _setsFor(index);
    return sets.isNotEmpty && sets.every((completed) => completed);
  }

  int get _completedExerciseCount {
    var count = 0;

    for (var i = 0; i < _exercises.length; i++) {
      if (_isExerciseCompleted(i)) count++;
    }

    return count;
  }

  // Restore an unfinished workout.
  Future<void> _restoreSession() async {
    final uid = _uid;

    if (uid == null) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }

    // Obtain provider before awaiting.
    final provider = context.read<WorkoutProvider>();

    try {
      await DailyBurnService.instance.initialize(uid: uid);

      await provider.loadWorkouts(uid);

      final activeSessions = provider.workouts.where((workout) {
        final active = workout['status'] == 'in_progress' ||
            workout['status'] == 'paused';

        return active && workout['workoutType'] == widget.workoutTitle;
      }).toList();

      activeSessions.sort((a, b) {
        final aTime = DateTime.tryParse(
              a['startedAt']?.toString() ?? '',
            ) ??
            DateTime.fromMillisecondsSinceEpoch(0);

        final bTime = DateTime.tryParse(
              b['startedAt']?.toString() ?? '',
            ) ??
            DateTime.fromMillisecondsSinceEpoch(0);

        return bTime.compareTo(aTime);
      });

      if (activeSessions.isNotEmpty) {
        final restored = activeSessions.first;
        final restoredId = restored['id']?.toString() ?? '';

        if (mounted) {
          setState(() {
            _session = Map<String, dynamic>.from(restored);
            _elapsedSeconds =
                (restored['durationSeconds'] as num?)?.toInt() ?? 0;
            _lastSavedSecond = _elapsedSeconds;
            _status = 'paused';
          });
        }

        await _loadExerciseProgress(uid, restoredId);

        if (restoredId.isNotEmpty) {
          await DailyBurnService.instance.restoreActiveWorkout(restoredId);
          await DailyBurnService.instance.updateWorkoutPreview(
            restoredId,
            DailyBurnService.instance.estimateWorkoutCalories(
              widget.workoutTitle,
              _elapsedSeconds,
            ),
          );
        }

        await _saveSession(
          status: 'paused',
          durationSeconds: _elapsedSeconds,
        );
      }
    } catch (error) {
      debugPrint('Error restoring workout session: $error');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  // Restore saved exercise progress.
  Future<void> _loadExerciseProgress(
    String uid,
    String sessionId,
  ) async {
    if (sessionId.isEmpty) return;

    final provider = context.read<WorkoutProvider>();

    try {
      final progress = await provider.getProgress(
        uid: uid,
        sessionId: sessionId,
      );

      if (progress == null) return;

      final rawSets =
          progress['completedSets'] as Map<String, dynamic>? ?? {};

      final rawExercises =
          progress['completedExercises'] as List<dynamic>? ?? [];

      final rawIndex =
          (progress['exerciseIndex'] as num?)?.toInt() ?? 0;

      _completedSets.clear();
      _completedExercises.clear();

      for (final entry in rawSets.entries) {
        final index = int.tryParse(entry.key);
        final values = entry.value;

        if (index == null ||
            index < 0 ||
            index >= _exercises.length ||
            values is! List) {
          continue;
        }

        final expectedCount =
            _exercises[index].isTimed ? 0 : _exercises[index].sets;

        _completedSets[index] = List<bool>.generate(
          expectedCount,
          (setIndex) =>
              setIndex < values.length && values[setIndex] == true,
        );
      }

      for (final value in rawExercises) {
        if (value is num &&
            value.toInt() >= 0 &&
            value.toInt() < _exercises.length) {
          _completedExercises.add(value.toInt());
        }
      }

      if (mounted) {
        setState(() {
          _exerciseIndex = _exercises.isEmpty
              ? 0
              : rawIndex.clamp(0, _exercises.length - 1);
        });
      }
    } catch (error) {
      debugPrint('Error restoring exercise progress: $error');
    }
  }

  // Save exercise progress.
  Future<void> _persistExerciseProgress() async {
    final uid = _uid;
    final sessionId = _session?['id']?.toString();

    if (uid == null || sessionId == null || sessionId.isEmpty) return;

    final provider = context.read<WorkoutProvider>();

    try {
      final serialisedSets = <String, List<bool>>{};

      for (final entry in _completedSets.entries) {
        serialisedSets[entry.key.toString()] = entry.value;
      }

      await provider.saveProgress(
        uid: uid,
        sessionId: sessionId,
        exerciseIndex: _exerciseIndex,
        completedSets: serialisedSets,
        completedExercises: _completedExercises.toList(),
      );
    } catch (error) {
      debugPrint('Error saving exercise progress: $error');

      if (mounted) {
        _showMessage('Could not save exercise progress.');
      }
    }
  }

  // Start a new workout.
  Future<void> _startWorkout() async {
    final uid = _uid;

    if (uid == null) {
      _showMessage('Please log in to start a workout.');
      return;
    }

    if (_saving) return;

    setState(() => _saving = true);

    final provider = context.read<WorkoutProvider>();

    try {
      await DailyBurnService.instance.initialize(uid: uid);

      final now = DateTime.now();

      final newSession = <String, dynamic>{
        'id': 'workout-${now.microsecondsSinceEpoch}',
        'uid': uid,
        'workoutType': widget.workoutTitle,
        'startedAt': now.toIso8601String(),
        'endedAt': null,
        'durationSeconds': 0,
        'distanceKm': 0.0,
        'calories': 0.0,
        'status': 'in_progress',
      };

      await provider.saveWorkout(uid, newSession);

      if (!mounted) return;

      setState(() {
        _session = newSession;
        _elapsedSeconds = 0;
        _lastSavedSecond = 0;
        _exerciseIndex = 0;
        _completedSets.clear();
        _completedExercises.clear();
        _status = 'in_progress';
      });

      final sessionId = newSession['id'].toString();

      await DailyBurnService.instance.startWorkout(
        sessionId,
        StepCounterService.instance.steps,
      );

      await _persistExerciseProgress();

      if (!mounted) return;

      _startTimer();
    } catch (error) {
      debugPrint('Error starting workout: $error');

      if (mounted) {
        _showMessage('Could not start the workout. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  // Update timer and calories every second.
  void _startTimer() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _status != 'in_progress') {
        timer.cancel();
        return;
      }

      setState(() => _elapsedSeconds++);

      final sessionId = _session?['id']?.toString();

      if (sessionId != null && sessionId.isNotEmpty) {
        final calories =
            DailyBurnService.instance.estimateWorkoutCalories(
          widget.workoutTitle,
          _elapsedSeconds,
        );

        DailyBurnService.instance.updateWorkoutPreview(
          sessionId,
          calories,
        ).catchError((error) {
          debugPrint('Could not update workout calorie preview: $error');
        });
      }

      if (_elapsedSeconds - _lastSavedSecond >= 10) {
        _lastSavedSecond = _elapsedSeconds;

        _saveSession(
          status: 'in_progress',
          durationSeconds: _elapsedSeconds,
        );
      }
    });
  }

  // Pause workout.
  Future<void> _pauseWorkout() async {
    if (_status != 'in_progress') return;

    _timer?.cancel();

    setState(() => _status = 'paused');

    await _saveSession(
      status: 'paused',
      durationSeconds: _elapsedSeconds,
    );

    await _persistExerciseProgress();
  }

  // Resume workout.
  Future<void> _resumeWorkout() async {
    if (_status != 'paused') return;

    await _saveSession(
      status: 'in_progress',
      durationSeconds: _elapsedSeconds,
    );

    if (!mounted) return;

    setState(() => _status = 'in_progress');

    _startTimer();
  }

  // Finish workout and add calories to daily burned calories.
  Future<void> _stopWorkout() async {
    if (_finishing ||
        _session == null ||
        (_status != 'in_progress' && _status != 'paused')) {
      return;
    }

    setState(() => _finishing = true);
    _timer?.cancel();

    try {
      await _persistExerciseProgress();

      final sessionId = _session?['id']?.toString();
      if (sessionId == null || sessionId.isEmpty) {
        throw StateError('Workout session ID is missing.');
      }

      final estimatedCalories =
          DailyBurnService.instance.estimateWorkoutCalories(
        widget.workoutTitle,
        _elapsedSeconds,
      );

      await _saveSession(
        status: 'completed',
        durationSeconds: _elapsedSeconds,
        endedAt: DateTime.now().toIso8601String(),
        calories: estimatedCalories,
      );

      if (!mounted) return;

      await DailyBurnService.instance.completeWorkout(
        sessionId: sessionId,
        calories: estimatedCalories,
        endingSteps: StepCounterService.instance.steps,
      );

      if (!mounted) return;

      setState(() => _status = 'completed');
      _showMessage(
        'Workout completed. $_completedExerciseCount of '
        '${_exercises.length} exercises completed.',
      );
    } catch (error) {
      debugPrint('Error finishing workout: $error');
      if (mounted) {
        _showMessage('Could not finish workout. Your progress is saved where possible.');
      }
    } finally {
      if (mounted) setState(() => _finishing = false);
    }
  }

  // Save workout session to database.
  Future<void> _saveSession({
    required String status,
    required int durationSeconds,
    String? endedAt,
    double? calories,
  }) async {
    final uid = _uid;
    final session = _session;

    if (uid == null || session == null) return;

    final provider = context.read<WorkoutProvider>();

    final updatedSession = <String, dynamic>{
      ...session,
      'status': status,
      'durationSeconds': durationSeconds,
    };

    if (endedAt != null) {
      updatedSession['endedAt'] = endedAt;
    }

    if (calories != null) {
      updatedSession['calories'] = calories;
    }

    try {
      await provider.saveWorkout(
        uid,
        updatedSession,
      );

      if (!mounted) return;

      setState(() {
        _session = updatedSession;
        _lastSavedSecond = durationSeconds;
      });
    } catch (error) {
      debugPrint('Error saving workout session: $error');

      if (mounted) {
        _showMessage('Could not save workout progress.');
      }
    }
  }

  // Mark a set as completed or incomplete.
  Future<void> _toggleSet(int exerciseIndex, int setIndex) async {
    if (_status != 'in_progress') return;

    final sets = _setsFor(exerciseIndex);

    if (setIndex < 0 || setIndex >= sets.length) return;

    setState(() {
      sets[setIndex] = !sets[setIndex];
    });

    await _persistExerciseProgress();
  }

  // Mark a timed exercise as completed.
  Future<void> _completeTimedExercise() async {
    if (_status != 'in_progress') return;

    final exercise = _currentExercise;

    if (exercise == null || !exercise.isTimed) return;

    setState(() {
      _completedExercises.add(_exerciseIndex);
    });

    await _persistExerciseProgress();

    if (!mounted) return;

    _showMessage('${exercise.name} marked complete.');
  }

  // Move to the next exercise.
  Future<void> _nextExercise() async {
    if (_status != 'in_progress' || _exercises.isEmpty) return;

    if (!_isExerciseCompleted(_exerciseIndex)) {
      _showMessage('Complete this exercise before moving on.');
      return;
    }

    if (_exerciseIndex >= _exercises.length - 1) {
      _showMessage('All exercises are completed. Finish the workout.');
      return;
    }

    setState(() => _exerciseIndex++);

    await _persistExerciseProgress();
  }

  String _formatDuration(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final calories = _session == null
        ? 0.0
        : DailyBurnService.instance.estimateWorkoutCalories(
            widget.workoutTitle,
            _elapsedSeconds,
          );

    final exercise = _currentExercise;
    final completedCount = _completedExerciseCount;
    final totalCount = _exercises.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Session'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.fitness_center,
                      size: 72,
                      color: Color(0xFF55B76A),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      widget.workoutTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _status == 'not_started'
                          ? 'Ready to begin?'
                          : _status == 'in_progress'
                              ? 'Workout in progress'
                              : _status == 'paused'
                                  ? 'Workout paused'
                                  : 'Workout completed',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      _formatDuration(_elapsedSeconds),
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (totalCount > 0) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Exercises completed: $completedCount / $totalCount',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: completedCount / totalCount,
                        color: const Color(0xFF55B76A),
                        backgroundColor: Colors.black12,
                      ),
                    ],
                    if (exercise != null) ...[
                      const SizedBox(height: 24),
                      _ExercisePanel(
                        exercise: exercise,
                        index: _exerciseIndex,
                        total: totalCount,
                        completedSets: _setsFor(_exerciseIndex),
                        exerciseCompleted:
                            _isExerciseCompleted(_exerciseIndex),
                        enabled: _status == 'in_progress',
                        onToggleSet: (setIndex) =>
                            _toggleSet(_exerciseIndex, setIndex),
                        onCompleteTimed: _completeTimedExercise,
                        onNext: _nextExercise,
                      ),
                    ],
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _StatCard(
                          label: 'Duration',
                          value: '${_elapsedSeconds ~/ 60} min',
                          icon: Icons.timer_outlined,
                        ),
                        _StatCard(
                          label: 'Calories',
                          value: '${calories.round()} kcal',
                          icon: Icons.local_fire_department_outlined,
                        ),
                      ],
                    ),
                    const SizedBox(height: 36),
                    if (_status == 'not_started')
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _saving ? null : _startWorkout,
                          icon: const Icon(Icons.play_arrow),
                          label: Text(
                            _saving ? 'Starting...' : 'Start Workout',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF55B76A),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                            ),
                          ),
                        ),
                      ),
                    if (_status == 'in_progress')
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _finishing ? null : _pauseWorkout,
                              icon: const Icon(Icons.pause),
                              label: const Text('Pause'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _finishing ? null : _stopWorkout,
                              icon: const Icon(Icons.stop),
                              label: Text(_finishing ? 'Finishing...' : 'Finish'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    if (_status == 'paused')
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _finishing ? null : _resumeWorkout,
                              icon: const Icon(Icons.play_arrow),
                              label: const Text('Resume'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _finishing ? null : _stopWorkout,
                              icon: const Icon(Icons.stop),
                              label: Text(_finishing ? 'Finishing...' : 'Finish'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    if (_status == 'completed')
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Done'),
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _ExercisePanel extends StatelessWidget {
  final WorkoutExercise exercise;
  final int index;
  final int total;
  final List<bool> completedSets;
  final bool exerciseCompleted;
  final bool enabled;
  final ValueChanged<int> onToggleSet;
  final VoidCallback onCompleteTimed;
  final Future<void> Function() onNext;

  const _ExercisePanel({
    required this.exercise,
    required this.index,
    required this.total,
    required this.completedSets,
    required this.exerciseCompleted,
    required this.enabled,
    required this.onToggleSet,
    required this.onCompleteTimed,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'EXERCISE ${index + 1} OF $total',
              style: const TextStyle(
                color: Color(0xFF55B76A),
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              exercise.name,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(exercise.instructions),
            const SizedBox(height: 12),
            if (exercise.isTimed) ...[
              Text(
                'Target duration: ${exercise.durationSeconds} seconds',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              if (exerciseCompleted)
                const Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Exercise completed'),
                  ],
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: enabled ? onCompleteTimed : null,
                    icon: const Icon(Icons.check),
                    label: const Text('Mark Exercise Complete'),
                  ),
                ),
            ] else ...[
              Text(
                '${exercise.sets} sets × ${exercise.reps} reps',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (exercise.restSeconds > 0) ...[
                const SizedBox(height: 4),
                Text(
                  'Rest between sets: ${exercise.restSeconds} seconds',
                ),
              ],
              const SizedBox(height: 12),
              const Text(
                'Mark each set when finished:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              ...List.generate(exercise.sets, (setIndex) {
                final checked = setIndex < completedSets.length &&
                    completedSets[setIndex];

                return CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: checked,
                  onChanged: enabled
                      ? (_) => onToggleSet(setIndex)
                      : null,
                  title: Text('Set ${setIndex + 1}'),
                  subtitle: Text('${exercise.reps} reps'),
                  controlAffinity: ListTileControlAffinity.leading,
                );
              }),
              Text(
                '${completedSets.where((done) => done).length} of '
                '${exercise.sets} sets completed',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: enabled && exerciseCompleted ? onNext : null,
                child: Text(
                  index == total - 1
                      ? 'All Exercises Done'
                      : 'Next Exercise',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Icon(
              icon,
              size: 28,
              color: const Color(0xFF55B76A),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
