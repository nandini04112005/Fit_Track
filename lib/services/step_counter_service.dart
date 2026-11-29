import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StepCounterService {
  StepCounterService._();

  static final StepCounterService instance = StepCounterService._();

  final StreamController<int> _controller =
      StreamController<int>.broadcast();
  final StreamController<String> _errorController =
      StreamController<String>.broadcast();

  Stream<int> get stepsStream => _controller.stream;
  Stream<String> get errorStream => _errorController.stream;

  StreamSubscription<StepCount>? _subscription;

  int _steps = 0;
  int get steps => _steps;

  String? _activeDate;
  String? _activeKey;
  bool _started = false;
  bool _starting = false;

  String _dateKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> start() async {
    if (kIsWeb) {
      throw UnsupportedError(
        'Step counting is supported on Android devices with a step-counter sensor.',
      );
    }

    if (_started || _starting) return;
    _starting = true;

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw StateError('Please sign in before starting step tracking.');
      }

      final permission = await Permission.activityRecognition.request();

      if (!permission.isGranted) {
        if (permission.isPermanentlyDenied) {
          throw StateError(
            'Activity recognition permission is permanently denied. '
            'Open Settings > Apps > FitTrack > Permissions and allow Physical activity.',
          );
        }
        throw StateError(
          'Physical activity permission is required to count steps.',
        );
      }

      final prefs = await SharedPreferences.getInstance();
      final today = _dateKey();

      _activeDate = today;
      _activeKey = 'fittrack_steps_${user.uid}_$today';
      _steps = prefs.getInt(_activeKey!) ?? 0;
      _controller.add(_steps);

      await _subscription?.cancel();

      _subscription = Pedometer.stepCountStream.listen(
        (event) {
          _handleSensorReading(event).catchError((Object error) {
            debugPrint('FitTrack step update error: $error');
            _errorController.add(error.toString());
          });
        },
        onError: (Object error) {
          debugPrint('FitTrack pedometer sensor error: $error');
          _errorController.add(
            'The phone could not read its step-counter sensor. '
            'Check whether your device supports step counting.',
          );
        },
        cancelOnError: false,
      );

      _started = true;
    } catch (error) {
      _started = false;
      rethrow;
    } finally {
      _starting = false;
    }
  }

  Future<void> _handleSensorReading(StepCount event) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final prefs = await SharedPreferences.getInstance();
    final today = _dateKey();

    final rawKey = 'fittrack_last_raw_${user.uid}';
    final rawDateKey = 'fittrack_raw_date_${user.uid}';

    // A new date starts a new daily total. The current sensor value becomes
    // today's baseline, because TYPE_STEP_COUNTER is cumulative since reboot.
    if (_activeDate != today) {
      _activeDate = today;
      _activeKey = 'fittrack_steps_${user.uid}_$today';
      _steps = prefs.getInt(_activeKey!) ?? 0;

      await prefs.setInt(rawKey, event.steps);
      await prefs.setString(rawDateKey, today);
      await prefs.setInt(_activeKey!, _steps);

      _controller.add(_steps);
      return;
    }

    final previousRaw = prefs.getInt(rawKey);
    final previousDate = prefs.getString(rawDateKey);

    if (previousRaw == null || previousDate != today) {
      // First-ever reading for this date establishes the baseline.
      // Steps taken before FitTrack first starts cannot be recovered here.
      await prefs.setInt(rawKey, event.steps);
      await prefs.setString(rawDateKey, today);
      await prefs.setInt(_activeKey!, _steps);
      _controller.add(_steps);
      return;
    }

    if (event.steps >= previousRaw) {
      final difference = event.steps - previousRaw;
      _steps += difference;
    } else {
      debugPrint('FitTrack: step sensor counter reset.');
    }

    await prefs.setInt(rawKey, event.steps);
    await prefs.setString(rawDateKey, today);
    await prefs.setInt(_activeKey!, _steps);

    _controller.add(_steps);
  }

  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
    _started = false;
  }

  Future<void> dispose() async {
    await stop();
    await _controller.close();
    await _errorController.close();
  }
}
