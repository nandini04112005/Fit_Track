import 'dart:convert';

import 'package:web/web.dart' as web;
import 'package:flutter/foundation.dart';
class WorkoutStore {
  static String _storageKey(String uid) => 'fittrack_workouts_$uid';

  static Future<void> saveWorkout(
    String uid,
    Map<String, dynamic> workout,
  ) async {
    final workouts = await getWorkouts(uid);
    final id = workout['id']?.toString();

    final index = workouts.indexWhere(
      (item) => item['id']?.toString() == id,
    );

    if (index >= 0) {
      workouts[index] = {
        ...workouts[index],
        ...workout,
      };
    } else {
      workouts.add(Map<String, dynamic>.from(workout));
    }

    web.window.localStorage.setItem(
      _storageKey(uid),
      jsonEncode(workouts),
    );
  }

  static Future<List<Map<String, dynamic>>> getWorkouts(
    String uid,
  ) async {
    final stored = web.window.localStorage.getItem(_storageKey(uid));

    if (stored == null || stored.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(stored) as List<dynamic>;

      final workouts = decoded
          .whereType<Map<String, dynamic>>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      workouts.sort((a, b) {
        final aTime =
            DateTime.tryParse(a['startedAt']?.toString() ?? '') ??
                DateTime.fromMillisecondsSinceEpoch(0);

        final bTime =
            DateTime.tryParse(b['startedAt']?.toString() ?? '') ??
                DateTime.fromMillisecondsSinceEpoch(0);

        return bTime.compareTo(aTime);
      });

      return workouts;
    } catch (error) {
      debugPrint('Error reading saved workouts: $error');
      return [];
    }
  }
}