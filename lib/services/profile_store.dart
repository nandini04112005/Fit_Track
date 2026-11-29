import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'storage/profile_store_mobile.dart'
    if (dart.library.js_interop) 'storage/profile_store_web.dart' as local;


class ProfileStore {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static DocumentReference<Map<String, dynamic>> _document(String uid) =>
      _firestore.collection('users').doc(uid);

  static Future<Map<String, dynamic>?> getProfile(String uid) async {
    Map<String, dynamic>? cached;
    try {
      cached = await local.ProfileStore.getProfile(uid);
    } catch (error) {
      debugPrint('LOCAL PROFILE READ ERROR: $error');
    }

    try {
      final snapshot = await _document(uid).get();
      final cloud = snapshot.data();

      if (cloud == null) {
        if (cached != null) {
          await _document(uid).set(cached, SetOptions(merge: true));
          return cached;
        }
        return null;
      }

      // Migrate fields that were previously stored only on this device.
      final merged = <String, dynamic>{
        ...?cached,
        ...cloud,
        'uid': uid,
      };
      // A legacy local completed profile is stronger evidence than a stale
      // false flag written when the account was first created.
      if (cached?['onboardingCompleted'] == true ||
          cached?['onboardingCompleted'] == 1) {
        merged['onboardingCompleted'] = true;
      }
      final missingCloudFields = <String, dynamic>{};
      cached?.forEach((key, value) {
        if (!cloud.containsKey(key) && value != null) {
          missingCloudFields[key] = value;
        }
      });
      if (cached?['onboardingCompleted'] == true ||
          cached?['onboardingCompleted'] == 1) {
        missingCloudFields['onboardingCompleted'] = true;
      }
      if (missingCloudFields.isNotEmpty) {
        await _document(uid).set(missingCloudFields, SetOptions(merge: true));
      }

      try {
        await local.ProfileStore.saveProfile(uid, merged);
      } catch (error) {
        debugPrint('LOCAL PROFILE CACHE WRITE ERROR: $error');
      }
      return merged;
    } catch (error) {
      debugPrint('FIRESTORE PROFILE READ ERROR; USING LOCAL CACHE: $error');
      return cached;
    }
  }

  static Future<void> saveProfile(
    String uid,
    Map<String, dynamic> values,
  ) async {
    final existing = await getProfile(uid) ?? <String, dynamic>{};
    final merged = <String, dynamic>{
      ...existing,
      ...values,
      'uid': uid,
      'updatedAt': values['updatedAt'] ?? DateTime.now().toIso8601String(),
    };

    await local.ProfileStore.saveProfile(uid, merged);
    await _document(uid).set(merged, SetOptions(merge: true));
  }

  static Future<bool> hasCompletedOnboarding(String uid) async {
    final profile = await getProfile(uid);
    final value = profile?['onboardingCompleted'];
    return value == true || value == 1;
  }
}
