
import 'dart:convert';


import 'package:web/web.dart' as web;

class ProfileStore {
  static String _key(String uid) => 'fittrack_profile_$uid';

  static Future<Map<String, dynamic>?> getProfile(
    String uid,
  ) async {
    final value = web.window.localStorage.getItem(_key(uid));

    if (value == null) return null;

    return Map<String, dynamic>.from(
      jsonDecode(value) as Map,
    );
  }

  static Future<void> saveProfile(
    String uid,
    Map<String, dynamic> values,
  ) async {
    final existing =
        await getProfile(uid) ?? <String, dynamic>{};

    final merged = <String, dynamic>{
      ...existing,
      ...values,
      'uid': uid,
    };

    web.window.localStorage.setItem(
      _key(uid),
      jsonEncode(merged),
    );
  }

  static Future<bool> hasCompletedOnboarding(
    String uid,
  ) async {
    final profile = await getProfile(uid);

    return profile?['onboardingCompleted'] == true ||
        profile?['onboardingCompleted'] == 1;
  }
}
