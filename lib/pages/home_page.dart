import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/step_counter_service.dart';
import '../services/daily_intake_service.dart';
import '../services/profile_store.dart';
import '../services/daily_burn_service.dart';
import 'nutrition_page.dart';
import 'workout_page.dart';
import 'progress_page.dart';
import 'water_tracking_page.dart';
import 'profile_page.dart';

const Color fitGreen = Color(0xFF55B76A);
const Color fitBackground = Color(0xFFF6F8F6);
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    DailyIntakeService.initialize();
  }

  // Open Profile from the dashboard avatar.
  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProfilePage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardContent(onProfileTap: _openProfile),
      const WorkoutPage(),
      const ProgressPage(),
      const NutritionPage(),
      const WaterTrackingPage(),
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        indicatorColor: fitGreen.withValues(alpha: 0.15),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: fitGreen),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center, color: fitGreen),
            label: 'Workout',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights, color: fitGreen),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_outlined),
            selectedIcon: Icon(Icons.restaurant, color: fitGreen),
            label: 'Nutrition',
          ),
          NavigationDestination(
            icon: Icon(Icons.water_drop_outlined),
            selectedIcon: Icon(Icons.water_drop, color: fitGreen),
            label: 'Water',
          ),
        ],
      ),
    );
  }
}
class DashboardContent extends StatefulWidget {
  final VoidCallback onProfileTap;

  const DashboardContent({
    super.key,
    required this.onProfileTap,
  });

  @override
  State<DashboardContent> createState() =>
      _DashboardContentState();
}

class _DashboardContentState extends State<DashboardContent> {
  final StepCounterService _stepCounter =
      StepCounterService.instance;

  StreamSubscription<int>? _stepBurnSubscription;
  Timer? _quoteRefreshTimer;

  String? _stepError;

  DateTime _quoteDate = DateTime.now();


  static const List<Map<String, String>> _dailyQuotes = [
    {
      'quote':
          'The only bad workout is the one that did not happen.',
      'author': 'Fitness Motivation',
    },
    {
      'quote':
          'Your body can stand almost anything. It is your mind you have to convince.',
      'author': 'Fitness Motivation',
    },
    {
      'quote': 'Small progress is still progress. Keep going!',
      'author': 'Daily Motivation',
    },
    {
      'quote':
          'Take care of your body. It is the only place you have to live.',
      'author': 'Jim Rohn',
    },
    {
      'quote': 'Success starts with self-discipline.',
      'author': 'Daily Motivation',
    },
    {
      'quote': 'One workout at a time. One day at a time.',
      'author': 'Fitness Motivation',
    },
    {
      'quote':
          'Do something today that your future self will thank you for.',
      'author': 'Daily Motivation',
    },
    {
      'quote': 'You do not have to be extreme, just consistent.',
      'author': 'Fitness Motivation',
    },
    {
      'quote': 'The secret of getting ahead is getting started.',
      'author': 'Mark Twain',
    },
    {
      'quote': 'Make yourself stronger than your excuses.',
      'author': 'Daily Motivation',
    },
    {
      'quote': 'Every step brings you closer to your goal.',
      'author': 'Fitness Motivation',
    },
    {
      'quote': 'Believe in yourself and keep showing up.',
      'author': 'Daily Motivation',
    },
    {
      'quote': 'A little progress each day adds up to big results.',
      'author': 'Daily Motivation',
    },
    {
      'quote': 'Your only competition is who you were yesterday.',
      'author': 'Fitness Motivation',
    },
  ];

  Map<String, String> get _todayQuote {
    final now = DateTime.now();

    final dayOfYear =
        now.difference(DateTime(now.year, 1, 1)).inDays;

    return _dailyQuotes[dayOfYear % _dailyQuotes.length];
  }

  bool _isSameDate(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  void _startQuoteRefresh() {
    _quoteRefreshTimer = Timer.periodic(
      const Duration(minutes: 1),
      (timer) {
        final now = DateTime.now();

        if (!_isSameDate(_quoteDate, now)) {
          if (!mounted) return;

          setState(() {
            _quoteDate = now;
          });
        }
      },
    );
  }

  @override
  void initState() {
    super.initState();

    DailyIntakeService.initialize();
    _initializeBurnTracking();
    _startQuoteRefresh();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await _stepCounter.start();

        await DailyBurnService.instance.updateSteps(
          _stepCounter.steps,
        );
      } catch (e) {
        if (mounted) {
          setState(() {
            _stepError = e.toString();
          });
        }
      }
    });
  }

  Future<void> _initializeBurnTracking() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) return;

    await DailyBurnService.instance.initialize(uid: uid);

    await DailyBurnService.instance.updateSteps(
      _stepCounter.steps,
    );

    await _stepBurnSubscription?.cancel();

    _stepBurnSubscription =
        _stepCounter.stepsStream.listen((steps) {
      DailyBurnService.instance.updateSteps(steps);
    });
  }

  Future<Map<String, dynamic>?> _loadDashboardProfile(
    String uid,
  ) async {
    return ProfileStore.getProfile(uid);
  }

  String _getDisplayName(
    Map<String, dynamic>? profile,
    User? user,
  ) {
    final savedName =
        profile?['name']?.toString().trim() ?? '';

    if (savedName.isNotEmpty) return savedName;

    final firebaseName = user?.displayName?.trim() ?? '';

    if (firebaseName.isNotEmpty) return firebaseName;

    final email = user?.email ?? '';

    if (email.contains('@')) {
      return email.split('@').first;
    }

    return 'Athlete';
  }

  Widget _buildGreeting() {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, userSnapshot) {
        final user = userSnapshot.data;

        if (user == null) {
          return const Text(
            'Hello, Athlete!',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          );
        }

        return FutureBuilder<Map<String, dynamic>?>(
          future: _loadDashboardProfile(user.uid),
          builder: (context, profileSnapshot) {
            final displayName = _getDisplayName(
              profileSnapshot.data,
              user,
            );

            return Text(
              'Hello, $displayName!',
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _stepBurnSubscription?.cancel();
    _quoteRefreshTimer?.cancel();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // HEADER

        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'FITTRACK',
                    style: TextStyle(
                      color: fitGreen,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 6),

                  _buildGreeting(),

                  const SizedBox(height: 5),

                  Text(
                    'Ready to reach your goals today?',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: widget.onProfileTap,
              child: const CircleAvatar(
                radius: 25,
                backgroundColor: Color(0xFFDDF2E0),
                child: Icon(
                  Icons.person,
                  color: fitGreen,
                  size: 30,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 25),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: const Color(0xFF245C3A),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "TODAY'S ACTIVITY",
                style: TextStyle(
                  color: Colors.white70,
                  letterSpacing: 1.2,
                ),
              ),

              const SizedBox(height: 15),

              const Text(
                'QUOTE OF THE DAY',
                style: TextStyle(
                  color: Color(0xFFB9E7C1),
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                  letterSpacing: 1.2,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                _todayQuote['quote']!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                '— ${_todayQuote['author']}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                ),
              ),

              const SizedBox(height: 22),

              Row(
                children: [
                  Expanded(
                    child: ValueListenableBuilder<double>(
                      valueListenable:
                          DailyBurnService.caloriesBurned,
                      builder: (context, burned, child) {
                        return ActivityStat(
                          icon: Icons.local_fire_department,
                          value: burned.round().toString(),
                          label: 'Burned',
                        );
                      },
                    ),
                  ),

                  Expanded(
                    child: StreamBuilder<int>(
                      stream: _stepCounter.stepsStream,
                      initialData: _stepCounter.steps,
                      builder: (context, snapshot) {
                        return ActivityStat(
                          icon: Icons.directions_walk,
                          value: (snapshot.data ?? 0).toString(),
                          label: 'Steps',
                        );
                      },
                    ),
                  ),

                  const Expanded(
                    child: ActivityStat(
                      icon: Icons.timer_outlined,
                      value: 'Active',
                      label: 'Today',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),
        const SectionHeading(title: 'Daily Goals'),

        const SizedBox(height: 12),
        StreamBuilder<int>(
          stream: _stepCounter.stepsStream,
          initialData: _stepCounter.steps,
          builder: (context, snapshot) {
            final steps = snapshot.data ?? 0;

            return GoalCard(
              icon: Icons.directions_walk,
              title: 'Steps',
              amount: '$steps / 8,000',
              progress: (steps / 8000).clamp(0.0, 1.0),
            );
          },
        ),

        if (_stepError != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'Step tracking: $_stepError',
              style: TextStyle(
                color: colors.error,
                fontSize: 12,
              ),
            ),
          ),
        ValueListenableBuilder<double>(
          valueListenable: DailyBurnService.caloriesBurned,
          builder: (context, burned, child) {
            return ValueListenableBuilder<double>(
              valueListenable: DailyBurnService.dailyTarget,
              builder: (context, target, child) {
                final safeTarget = target <= 0 ? 1.0 : target;

                return GoalCard(
                  icon: Icons.local_fire_department,
                  title: 'Calories burned',
                  amount:
                      '${burned.round()} / ${target.round()} kcal',
                  progress:
                      (burned / safeTarget).clamp(0.0, 1.0),
                );
              },
            );
          },
        ),

        ValueListenableBuilder<double>(
          valueListenable: DailyIntakeService.calories,
          builder: (context, calories, child) {
            const goal = 2000.0;

            return GoalCard(
              icon: Icons.restaurant,
              title: 'Calories consumed',
              amount:
                  '${calories.round()} / ${goal.round()} kcal',
              progress:
                  (calories / goal).clamp(0.0, 1.0),
            );
          },
        ),
        ValueListenableBuilder<int>(
          valueListenable: DailyIntakeService.waterMl,
          builder: (context, water, child) {
            const goal = 2000;

            return GoalCard(
              icon: Icons.water_drop,
              title: 'Water intake',
              amount: '$water / $goal ml',
              progress:
                  (water / goal).clamp(0.0, 1.0),
            );
          },
        ),

        const SizedBox(height: 20),

        // RECOMMENDED WORKOUT

        const SectionHeading(title: 'Recommended Workout'),

        const SizedBox(height: 12),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2F3E5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.fitness_center,
                  color: fitGreen,
                  size: 30,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Full Body Workout',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      '20 min • Beginner',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios,
                size: 17,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ActivityStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const ActivityStat({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icon,
          color: const Color(0xFFB9E7C1),
          size: 25,
        ),

        const SizedBox(height: 8),

        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class SectionHeading extends StatelessWidget {
  final String title;

  const SectionHeading({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
class GoalCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String amount;
  final double progress;

  const GoalCard({
    super.key,
    required this.icon,
    required this.title,
    required this.amount,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: fitGreen),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              Text(
                amount,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            borderRadius: BorderRadius.circular(10),
            backgroundColor: colors.surfaceContainerHighest,
            color: fitGreen,
          ),
        ],
      ),
    );
  }
}