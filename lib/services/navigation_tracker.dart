
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NavigationTracker extends NavigatorObserver {
  static const String _storageKey = 'fittrack_navigation_history';

  String? _currentPage;
  DateTime? _enteredAt;

  Future<void> _pendingWrites = Future<void>.value();

  void _recordVisit(String page) {
    if (_currentPage == page) return;

    final now = DateTime.now();
    final previousPage = _currentPage;
    final previousEnteredAt = _enteredAt;

    _currentPage = page;
    _enteredAt = now;

    _pendingWrites = _pendingWrites.then((_) async {
      if (previousPage != null && previousEnteredAt != null) {
        await _saveEvent({
          'event': 'page_exit',
          'page': previousPage,
          'timestamp': now.toIso8601String(),
          'durationSeconds':
              now.difference(previousEnteredAt).inSeconds,
        });
      }

      await _saveEvent({
        'event': 'page_enter',
        'page': page,
        'timestamp': now.toIso8601String(),
      });

      debugPrint('FITTRACK PAGE VISIT: $page at $now');
    }).catchError((Object error) {
      debugPrint('NAVIGATION TRACKING ERROR: $error');
    });
  }

  Future<void> _saveEvent(Map<String, dynamic> event) async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_storageKey);

    final List<dynamic> history = stored == null
        ? <dynamic>[]
        : jsonDecode(stored) as List<dynamic>;

    history.add(event);

    if (history.length > 500) {
      history.removeRange(0, history.length - 500);
    }

    await prefs.setString(_storageKey, jsonEncode(history));
  }

  Future<List<Map<String, dynamic>>> getHistory() async {
    await _pendingWrites;

    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_storageKey);

    if (stored == null) return [];

    final List<dynamic> history = jsonDecode(stored) as List<dynamic>;

    return history
        .map((event) => Map<String, dynamic>.from(event as Map))
        .toList();
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);

    final page = route.settings.name;
    if (page != null) _recordVisit(page);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);

    final page = previousRoute?.settings.name;
    if (page != null) _recordVisit(page);
  }

  @override
  void didReplace({
    Route<dynamic>? newRoute,
    Route<dynamic>? oldRoute,
  }) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);

    final page = newRoute?.settings.name;
    if (page != null) _recordVisit(page);
  }
}
