
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DailyIntakeService {
  DailyIntakeService._();

  static final ValueNotifier<double> calories =
      ValueNotifier<double>(0);

  static final ValueNotifier<int> waterMl =
      ValueNotifier<int>(0);

  static String get _today {
    final now = DateTime.now();

    return '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  static String get _user =>
      FirebaseAuth.instance.currentUser?.uid ?? 'guest';

  static String get _calorieKey =>
      'fittrack_daily_calories_${_user}_$_today';

  static String get _waterKey =>
      'fittrack_daily_water_${_user}_$_today';

  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();

    calories.value = prefs.getDouble(_calorieKey) ?? 0;
    waterMl.value = prefs.getInt(_waterKey) ?? 0;
  }

  static Future<void> setCalories(double amount) async {
    calories.value = amount;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setDouble(_calorieKey, amount);
  }

  static Future<void> setWater(int amount) async {
    final safeAmount = amount.clamp(0, 10000);

    waterMl.value = safeAmount;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(_waterKey, safeAmount);
  }
}
