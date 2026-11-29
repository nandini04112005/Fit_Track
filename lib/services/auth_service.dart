
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'profile_store.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  bool _googleInitialized = false;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Initialize Google Sign-In for Android.
  Future<void> _initializeGoogleSignIn() async {
    if (_googleInitialized) return;

    await _googleSignIn.initialize();
    _googleInitialized = true;
  }

  // Create a local profile if one does not exist.
  Future<void> _ensureUserProfile(User user) async {
    final profile = await ProfileStore.getProfile(user.uid);

    if (profile == null) {
      await ProfileStore.saveProfile(user.uid, {
        'name': user.displayName ?? '',
        'email': user.email ?? '',
        'onboardingCompleted': false,
        'createdAt': DateTime.now().toIso8601String(),
      });
      return;
    }

    // Existing accounts may have only an email in Firestore. Do not overwrite
    // a migrated onboarding flag or reset an already completed profile.
    final updates = <String, dynamic>{};
    if ((profile['name']?.toString().isEmpty ?? true) &&
        (user.displayName?.isNotEmpty ?? false)) {
      updates['name'] = user.displayName;
    }
    if ((profile['email']?.toString().isEmpty ?? true) &&
        (user.email?.isNotEmpty ?? false)) {
      updates['email'] = user.email;
    }
    if (updates.isNotEmpty) {
      await ProfileStore.saveProfile(user.uid, updates);
    }
  }

  // Register with email and password.
  Future<UserCredential> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user!;

      await user.updateDisplayName(name.trim());

      // Local profile storage must not invalidate a successful registration.
      try {
        await _ensureUserProfile(user);
        await ProfileStore.saveProfile(user.uid, {
          'name': name.trim(),
          'email': user.email ?? email.trim(),
        });
      } catch (e) {
        debugPrint('LOCAL PROFILE SAVE ERROR: $e');
      }

      debugPrint('REGISTER SUCCESS: ${user.uid}');
      return credential;
    } on FirebaseAuthException catch (e) {
      debugPrint('REGISTER AUTH ERROR: ${e.code} - ${e.message}');
      rethrow;
    }
  }

  // Login with email and password.
  Future<UserCredential> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      debugPrint('FIREBASE AUTH SUCCESS: ${credential.user?.uid}');

      try {
        await _ensureUserProfile(credential.user!);
      } catch (e) {
        debugPrint('LOCAL PROFILE LOAD/SAVE ERROR: $e');
      }

      return credential;
    } on FirebaseAuthException catch (e) {
      debugPrint('FIREBASE AUTH ERROR: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('LOGIN ERROR: $e');
      rethrow;
    }
  }

  // Google Sign-In: Chrome uses Firebase popup; Android uses GoogleSignIn.
  Future<UserCredential> signInWithGoogle() async {
    try {
      late final UserCredential userCredential;

      if (kIsWeb) {
        final provider = GoogleAuthProvider();
        provider.addScope('email');
        provider.addScope('profile');

        userCredential = await _auth.signInWithPopup(provider);
      } else {
        await _initializeGoogleSignIn();

        final googleUser = await _googleSignIn.authenticate();
        final googleAuth = googleUser.authentication;

        final googleCredential = GoogleAuthProvider.credential(
          idToken: googleAuth.idToken,
        );

        userCredential =
            await _auth.signInWithCredential(googleCredential);
      }

      final user = userCredential.user;

      if (user != null) {
        try {
          await _ensureUserProfile(user);
        } catch (e) {
          debugPrint('LOCAL PROFILE SAVE ERROR: $e');
        }
      }

      debugPrint('GOOGLE LOGIN SUCCESS: ${user?.uid}');
      return userCredential;
    } on FirebaseAuthException catch (e) {
      debugPrint('GOOGLE FIREBASE AUTH ERROR: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('GOOGLE LOGIN ERROR: $e');
      rethrow;
    }
  }

  // Check whether fitness setup has been completed.
  Future<bool> hasCompletedOnboarding() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    return ProfileStore.hasCompletedOnboarding(user.uid);
  }

  // Save fitness details to local storage.
  Future<void> saveFitnessProfile({
    required String fitnessGoal,
    required int age,
    required String gender,
    required double heightCm,
    required double currentWeightKg,
    required double targetWeightKg,
    required String activityLevel,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError(
        'You must be logged in to save your fitness profile.',
      );
    }

    await ProfileStore.saveProfile(user.uid, {
      'fitnessGoal': fitnessGoal,
      'age': age,
      'gender': gender,
      'heightCm': heightCm,
      'currentWeightKg': currentWeightKg,
      'targetWeightKg': targetWeightKg,
      'activityLevel': activityLevel,
      'onboardingCompleted': true,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  // Sign out of Firebase and Google.
  Future<void> signOut() async {
    await _auth.signOut();

    if (!kIsWeb) {
      try {
        await _googleSignIn.signOut();
      } catch (e) {
        debugPrint('GOOGLE SIGN-OUT INFO: $e');
      }
    }
  }
}
