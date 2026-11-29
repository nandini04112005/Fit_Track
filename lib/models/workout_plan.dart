import 'package:flutter/material.dart';

class WorkoutExercise {
  final String name;
  final String instructions;
  final int durationSeconds;
  final int sets;
  final int reps;
  final int restSeconds;

  const WorkoutExercise({
    required this.name,
    required this.instructions,
    this.durationSeconds = 0,
    this.sets = 0,
    this.reps = 0,
    this.restSeconds = 0,
  });

  bool get isTimed => durationSeconds > 0;
}

class WorkoutPlan {
  final String id;
  final String title;
  final String subtitle;
  final String duration;
  final String level;
  final IconData icon;
  final List<WorkoutExercise> exercises;

  const WorkoutPlan({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.duration,
    required this.level,
    required this.icon,
    required this.exercises,
  });
}

class WorkoutCatalog {
  static const List<WorkoutPlan> loseWeight = [
    WorkoutPlan(
      id: 'weight_loss_cardio',
      title: 'Cardio Blast',
      subtitle: 'Build endurance with low-impact cardio',
      duration: '15 min',
      level: 'Beginner',
      icon: Icons.directions_run,
      exercises: [
        WorkoutExercise(
          name: 'March in Place',
          instructions: 'March briskly and swing your arms naturally.',
          durationSeconds: 60,
        ),
        WorkoutExercise(
          name: 'Step Jacks',
          instructions: 'Step one foot out at a time while raising your arms.',
          durationSeconds: 45,
        ),
        WorkoutExercise(
          name: 'Standing Knee Raises',
          instructions: 'Raise each knee comfortably, alternating sides.',
          durationSeconds: 45,
        ),
        WorkoutExercise(
          name: 'Recovery March',
          instructions: 'Slow your pace and breathe steadily.',
          durationSeconds: 60,
        ),
      ],
    ),
    WorkoutPlan(
      id: 'weight_loss_circuit',
      title: 'Full Body Circuit',
      subtitle: 'Move your whole body with simple exercises',
      duration: '15 min',
      level: 'Beginner',
      icon: Icons.fitness_center,
      exercises: [
        WorkoutExercise(
          name: 'Bodyweight Squats',
          instructions: 'Sit your hips back and keep your knees comfortable.',
          sets: 2,
          reps: 10,
          restSeconds: 30,
        ),
        WorkoutExercise(
          name: 'Wall Push-ups',
          instructions: 'Keep your body straight as you push away from a wall.',
          sets: 2,
          reps: 10,
          restSeconds: 30,
        ),
        WorkoutExercise(
          name: 'Standing Knee Raises',
          instructions: 'Alternate knees at a controlled pace.',
          durationSeconds: 45,
        ),
      ],
    ),
  ];

  static const List<WorkoutPlan> gainWeight = [
    WorkoutPlan(
      id: 'weight_gain_full_body',
      title: 'Beginner Resistance Workout',
      subtitle: 'Build a foundation with controlled movements',
      duration: '20 min',
      level: 'Beginner',
      icon: Icons.fitness_center,
      exercises: [
        WorkoutExercise(
          name: 'Bodyweight Squats',
          instructions: 'Use a comfortable range of motion and controlled form.',
          sets: 3,
          reps: 10,
          restSeconds: 60,
        ),
        WorkoutExercise(
          name: 'Wall Push-ups',
          instructions: 'Keep your body aligned and move slowly.',
          sets: 3,
          reps: 8,
          restSeconds: 60,
        ),
        WorkoutExercise(
          name: 'Glute Bridges',
          instructions: 'Lift your hips while keeping your feet planted.',
          sets: 3,
          reps: 12,
          restSeconds: 60,
        ),
        WorkoutExercise(
          name: 'Calf Raises',
          instructions: 'Rise onto your toes, pause, and lower slowly.',
          sets: 2,
          reps: 12,
          restSeconds: 45,
        ),
      ],
    ),
  ];

  static const List<WorkoutPlan> buildMuscle = [
    WorkoutPlan(
      id: 'muscle_upper_body',
      title: 'Upper Body Builder',
      subtitle: 'Train your chest, shoulders, arms, and back',
      duration: '25 min',
      level: 'Beginner',
      icon: Icons.fitness_center,
      exercises: [
        WorkoutExercise(
          name: 'Push-ups or Wall Push-ups',
          instructions: 'Choose a variation you can perform with good form.',
          sets: 3,
          reps: 8,
          restSeconds: 75,
        ),
        WorkoutExercise(
          name: 'Backpack Rows',
          instructions: 'Use a securely packed light backpack and pull carefully.',
          sets: 3,
          reps: 10,
          restSeconds: 75,
        ),
        WorkoutExercise(
          name: 'Shoulder Press',
          instructions: 'Use light dumbbells or perform the movement without weights.',
          sets: 2,
          reps: 10,
          restSeconds: 60,
        ),
        WorkoutExercise(
          name: 'Biceps Curls',
          instructions: 'Use light dumbbells or water bottles and avoid swinging.',
          sets: 2,
          reps: 12,
          restSeconds: 45,
        ),
      ],
    ),
    WorkoutPlan(
      id: 'muscle_lower_body',
      title: 'Lower Body Builder',
      subtitle: 'Train your legs and glutes',
      duration: '20 min',
      level: 'Beginner',
      icon: Icons.directions_walk,
      exercises: [
        WorkoutExercise(
          name: 'Bodyweight Squats',
          instructions: 'Keep your feet planted and move with control.',
          sets: 3,
          reps: 10,
          restSeconds: 75,
        ),
        WorkoutExercise(
          name: 'Glute Bridges',
          instructions: 'Raise your hips without arching your lower back.',
          sets: 3,
          reps: 12,
          restSeconds: 60,
        ),
        WorkoutExercise(
          name: 'Reverse Lunges',
          instructions: 'Step back carefully and use support if needed.',
          sets: 2,
          reps: 8,
          restSeconds: 60,
        ),
      ],
    ),
  ];

  static const List<WorkoutPlan> maintainWeight = [
    WorkoutPlan(
      id: 'maintain_balanced',
      title: 'Balanced Full Body',
      subtitle: 'Combine strength and everyday movement',
      duration: '20 min',
      level: 'Beginner',
      icon: Icons.accessibility_new,
      exercises: [
        WorkoutExercise(
          name: 'March in Place',
          instructions: 'Start gently and gradually increase your pace.',
          durationSeconds: 60,
        ),
        WorkoutExercise(
          name: 'Bodyweight Squats',
          instructions: 'Perform controlled repetitions at a comfortable depth.',
          sets: 2,
          reps: 10,
          restSeconds: 45,
        ),
        WorkoutExercise(
          name: 'Wall Push-ups',
          instructions: 'Keep your body aligned and move with control.',
          sets: 2,
          reps: 10,
          restSeconds: 45,
        ),
        WorkoutExercise(
          name: 'Standing Calf Raises',
          instructions: 'Rise onto your toes and lower slowly.',
          sets: 2,
          reps: 12,
          restSeconds: 30,
        ),
        WorkoutExercise(
          name: 'Gentle Stretching',
          instructions: 'Stretch comfortably without bouncing or forcing a position.',
          durationSeconds: 60,
        ),
      ],
    ),
  ];

  static List<WorkoutPlan> forGoal(String? goal) {
    switch (goal?.trim().toLowerCase()) {
      case 'lose weight':
      case 'weight loss':
        return loseWeight;

      case 'gain weight':
      case 'weight gain':
        return gainWeight;

      case 'build muscle':
      case 'muscle building':
        return buildMuscle;

      case 'maintain weight':
      case 'maintenance':
        return maintainWeight;

      default:
        return maintainWeight;
    }
  }
}