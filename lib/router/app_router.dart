import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fitness_app/pages/fitness_questions_setup_page.dart';
import 'package:fitness_app/pages/home_page.dart';
import 'package:fitness_app/pages/logine_page.dart';
import 'package:fitness_app/pages/registration_page.dart';
import 'package:fitness_app/pages/welcome.dart';
import 'package:fitness_app/services/auth_service.dart';
import 'package:fitness_app/services/navigation_tracker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final navigationTracker = NavigationTracker();

final _authService = AuthService();

class AuthRefreshListenable extends ChangeNotifier {
  AuthRefreshListenable() {
    _subscription = FirebaseAuth.instance.authStateChanges().listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription<User?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final _authRefreshListenable = AuthRefreshListenable();

final router = GoRouter(
  observers: [navigationTracker],
  refreshListenable: _authRefreshListenable,
  redirect: (context, state) async {
    final location = state.matchedLocation;
    final user = FirebaseAuth.instance.currentUser;

    final isWelcome = location == '/';
    final isLogin = location == '/login';
    final isRegister = location == '/register';
    final isFitnessSetup = location == '/fitness-setup';

    // Signed-out users may visit only public routes.
    if (user == null) {
      if (isWelcome || isLogin || isRegister) {
        return null;
      }

      return '/';
    }

    // Check whether the signed-in user has completed onboarding.
    final onboardingCompleted =
        await _authService.hasCompletedOnboarding();

    if (!onboardingCompleted) {
      if (isFitnessSetup) return null;
      return '/fitness-setup';
    }

    // Users who have completed onboarding should go to Home.
    if (isWelcome || isLogin || isRegister || isFitnessSetup) {
      return '/homepage';
    }

    return null;
  },
  routes: [
    GoRoute(
      path: '/',
      name: 'welcome',
      builder: (context, state) => const Welcome(),
    ),
    GoRoute(
      path: '/register',
      name: 'register',
      builder: (context, state) => const RegistrationPage(),
    ),
    GoRoute(
      path: '/fitness-setup',
      name: 'fitness-setup',
      builder: (context, state) => const FitnessSetupQuestionsPage(),
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/homepage',
      name: 'homepage',
      builder: (context, state) => const HomePage(),
    ),
  ],
);