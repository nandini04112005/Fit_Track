# FitTrack – persistence and recovery repair

## What changed

- User profiles now use Firestore document `users/{FirebaseAuth uid}` as the
  cross-device source of truth.
- Existing mobile SQLite/browser local profile data is retained as an offline
  cache and migrated into Firestore when the profile document is first read.
- Onboarding completion is read from the saved profile. A completed legacy
  local profile promotes a stale cloud `onboardingCompleted: false` flag to
  `true`, preventing the fitness questionnaire from appearing again on that
  device.
- Profile edits save to the same profile service used by onboarding.
- Workout finish is guarded against repeated taps, and asynchronous pedometer
  and calorie-preview errors are now consumed and logged.

## Required Firebase setup

This project now writes profile data to Firestore at:

`users/{uid}`

Deploy the included `firestore.rules` to the Firestore database used by the
Firebase project configured in `lib/firebase_options.dart`. The rules allow an
authenticated user to read and write only their own `users/{uid}` document.

From a terminal with Firebase CLI configured for the correct Firebase project:

```bash
firebase deploy --only firestore:rules
```

If your Firebase project already has custom Firestore rules, merge the user
profile rule into your existing rules instead of blindly replacing them.

## Run the app

```bash
fvm flutter clean
fvm flutter pub get
fvm flutter analyze
fvm flutter run
```

## Important migration limitation

If a returning user's fitness answers exist only in the old local database on
the same device, the app migrates them to Firestore automatically. If the user
has only an email in Firebase Authentication/Firestore and their previous
fitness answers were never saved locally or remotely, those answers cannot be
reconstructed. That account must complete the questionnaire once; subsequent
logins will load the saved profile and go directly to Home.

## Persistence scope

- Fitness profile: Firestore + local cache.
- Workout sessions and exercise progress: local Drift/SQLite database.
- Daily calories and water: date- and user-scoped SharedPreferences.
- Daily steps: date- and user-scoped SharedPreferences, updated from the device
  pedometer while the app/device supplies sensor readings.
- Theme: SharedPreferences through ThemeProvider.
- Authentication: Firebase Authentication persistence.

Workout history remains on the device in this repair. Moving workout sessions
and progress across devices requires a separate Firestore sync implementation.
