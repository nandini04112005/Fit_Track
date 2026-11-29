import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const _key = 'fittrack_theme_mode';
  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  ThemeProvider() { _load(); }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_key) ?? 'system';
    _themeMode = switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      _ => 'system',
    });
  }
}

class FitTrackTheme {
  static const green = Color(0xFF27864A);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: green, brightness: Brightness.light);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF5F8F5),
      cardTheme: const CardThemeData(color: Colors.white, elevation: 0),
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFF5F8F5), foregroundColor: Color(0xFF17231A)),
      textTheme: ThemeData.light().textTheme.apply(bodyColor: const Color(0xFF17231A), displayColor: const Color(0xFF17231A)),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: Colors.white,
        labelStyle: const TextStyle(color: Color(0xFF526156)),
        hintStyle: const TextStyle(color: Color(0xFF68766C)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF70D58D), brightness: Brightness.dark);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF101713),
      cardTheme: const CardThemeData(color: Color(0xFF1C2921), elevation: 0),
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF101713), foregroundColor: Color(0xFFF1F7F2)),
      textTheme: ThemeData.dark().textTheme.apply(bodyColor: const Color(0xFFF1F7F2), displayColor: const Color(0xFFF1F7F2)),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: const Color(0xFF25332A),
        labelStyle: const TextStyle(color: Color(0xFFD0DDD3)),
        hintStyle: const TextStyle(color: Color(0xFFB0BFB4)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
