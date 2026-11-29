import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/workout_plan.dart';
import '../services/profile_store.dart';
import 'home_page.dart';
import 'workout_session_page.dart';

class WorkoutPage extends StatefulWidget {
  const WorkoutPage({super.key});

  @override
  State<WorkoutPage> createState() => _WorkoutPageState();
}

class _WorkoutPageState extends State<WorkoutPage> {
  bool _loading = true;
  bool _openingWorkout = false;
  String? _fitnessGoal;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFitnessGoal();
  }

  Future<void> _loadFitnessGoal() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = 'Please log in to see your personalized workouts.';
      });
      return;
    }

    try {
      final profile = await ProfileStore.getProfile(uid);

      if (!mounted) return;

      setState(() {
        _fitnessGoal = profile?['fitnessGoal']?.toString();
        _loading = false;
      });
    } catch (error) {
      debugPrint('Could not load fitness goal: $error');

      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = 'Could not load your fitness goal. Please try again.';
      });
    }
  }

  Future<void> _openWorkout(WorkoutPlan workout) async {
    if (_openingWorkout) return;

    setState(() => _openingWorkout = true);

    try {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => WorkoutSessionPage(
            workoutTitle: workout.title,
            plan: workout,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _openingWorkout = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadFitnessGoal,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final workouts = WorkoutCatalog.forGoal(_fitnessGoal);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Workouts For You',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          _fitnessGoal == null || _fitnessGoal!.trim().isEmpty
              ? 'Personalized workouts for general fitness'
              : 'Your goal: $_fitnessGoal',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF245C3A),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'YOUR FITNESS JOURNEY',
                style: TextStyle(color: Colors.white70, letterSpacing: 1),
              ),
              SizedBox(height: 10),
              Text(
                'Train with a purpose.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Choose a plan and progress at your own pace.',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        const Text(
          'Recommended Workouts',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...workouts.map(
          (workout) => Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2F3E5),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    workout.icon,
                    color: fitGreen,
                    size: 29,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        workout.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        workout.subtitle,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        '${workout.duration} • ${workout.level} • '
                        '${workout.exercises.length} exercises',
                        style: const TextStyle(
                          color: fitGreen,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Start ${workout.title}',
                  onPressed: _openingWorkout
                      ? null
                      : () => _openWorkout(workout),
                  icon: const Icon(
                    Icons.play_circle_fill,
                    color: fitGreen,
                    size: 32,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
