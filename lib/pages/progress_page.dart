
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/workout_provider.dart';
import 'home_page.dart';

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final uid = FirebaseAuth.instance.currentUser?.uid;

      if (uid != null) {
        Provider.of<WorkoutProvider>(
          context,
          listen: false,
        ).loadWorkouts(uid);
      }
    });
  }

  String _duration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }

    return '$minutes min';
  }

  String _dateLabel(dynamic value) {
    if (value == null) return 'Date unavailable';

    DateTime? date;

    if (value is DateTime) {
      date = value;
    } else if (value is String) {
      date = DateTime.tryParse(value);
    }

    if (date == null) return 'Date unavailable';

    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final provider = Provider.of<WorkoutProvider>(context);
    final workouts = provider.workouts;

    final completedWorkouts = workouts.where((workout) {
      return workout['status'] == 'completed';
    }).toList();

    final analytics = provider.analytics;

    final totalWorkouts =
        (analytics['totalWorkouts'] as num?)?.toInt() ??
            completedWorkouts.length;

    final totalDuration =
        (analytics['totalDurationSeconds'] as num?)?.toInt() ?? 0;

    final totalCalories =
        (analytics['totalCalories'] as num?)?.toDouble() ?? 0.0;

    final totalHours = totalDuration / 3600;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: AppBar(
        title: const Text(
          'My Progress',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: colors.onSurface,
        elevation: 0,
      ),

      body: provider.loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : provider.error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: colors.error,
                          size: 45,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          provider.error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: colors.onSurface),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {
                            final uid =
                                FirebaseAuth.instance.currentUser?.uid;

                            if (uid != null) {
                              provider.loadWorkouts(uid);
                            }
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    final uid =
                        FirebaseAuth.instance.currentUser?.uid;

                    if (uid != null) {
                      await provider.loadWorkouts(uid);
                    }
                  },
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _sectionTitle(context, 'Your Fitness Summary'),

                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              context,
                              icon: Icons.fitness_center,
                              title: 'Workouts',
                              value: '$totalWorkouts',
                              color: fitGreen,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMetricCard(
                              context,
                              icon: Icons.timer,
                              title: 'Total Time',
                              value:
                                  '${totalHours.toStringAsFixed(1)} hrs',
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              context,
                              icon: Icons.local_fire_department,
                              title: 'Calories',
                              value: totalCalories.toStringAsFixed(0),
                              color: Colors.redAccent,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMetricCard(
                              context,
                              icon: Icons.calendar_today,
                              title: 'Activities',
                              value: '${completedWorkouts.length}',
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      _sectionTitle(context, 'Weekly Activity'),

                      const SizedBox(height: 16),

                      _buildWeeklyActivity(
                        context,
                        completedWorkouts,
                      ),

                      const SizedBox(height: 28),

                      _sectionTitle(context, 'Workout History'),

                      const SizedBox(height: 12),

                      if (completedWorkouts.isEmpty)
                        _buildEmptyHistory(context)
                      else
                        ...completedWorkouts.map((workout) {
                          final workoutType =
                              workout['workoutType']?.toString() ??
                                  'Workout';

                          final duration =
                              (workout['durationSeconds'] as num?)
                                      ?.toInt() ??
                                  0;

                          final calories =
                              (workout['calories'] as num?)
                                      ?.toDouble() ??
                                  0.0;

                          return _buildWorkoutHistoryCard(
                            context,
                            workoutType: workoutType,
                            date: _dateLabel(workout['startedAt']),
                            duration: _duration(duration),
                            calories: calories,
                          );
                        }),
                    ],
                  ),
                ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }

  Widget _buildMetricCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),

          const SizedBox(height: 14),

          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyHistory(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(
            Icons.fitness_center,
            size: 45,
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(height: 10),
          Text(
            'No completed workouts yet.',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Complete a workout to see your progress here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutHistoryCard(
    BuildContext context, {
    required String workoutType,
    required String date,
    required String duration,
    required double calories,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 50,
            width: 50,
            decoration: BoxDecoration(
              color: fitGreen.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.fitness_center,
              color: fitGreen,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  workoutType,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  date,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '$duration • ${calories.toStringAsFixed(0)} kcal',
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.onSurface,
                  ),
                ),
              ],
            ),
          ),

          const Icon(
            Icons.check_circle,
            color: fitGreen,
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyActivity(
    BuildContext context,
    List<Map<String, dynamic>> workouts,
  ) {
    final colors = Theme.of(context).colorScheme;

    final now = DateTime.now();

    final weekStart = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));

    final weeklyCounts = List<int>.filled(7, 0);

    for (final workout in workouts) {
      final value = workout['startedAt'];

      DateTime? date;

      if (value is DateTime) {
        date = value;
      } else if (value is String) {
        date = DateTime.tryParse(value);
      }

      if (date == null) continue;

      final difference = DateTime(
        date.year,
        date.month,
        date.day,
      ).difference(weekStart).inDays;

      if (difference >= 0 && difference < 7) {
        weeklyCounts[difference]++;
      }
    }

    final maxCount = weeklyCounts.fold<int>(
      0,
      (previous, current) =>
          current > previous ? current : previous,
    );

    const dayNames = [
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final count = weeklyCounts[index];

                final barHeight = maxCount == 0
                    ? 8.0
                    : 100.0 * count / maxCount;

                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '$count',
                        style: TextStyle(
                          fontSize: 11,
                          color: colors.onSurfaceVariant,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Container(
                        height: barHeight,
                        width: 18,
                        decoration: BoxDecoration(
                          color: count > 0
                              ? fitGreen
                              : colors.outlineVariant,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        dayNames[index],
                        style: TextStyle(
                          fontSize: 11,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 14),

          Text(
            'Completed workouts this week',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
