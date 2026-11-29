# FitTrack

FitTrack is a Flutter fitness tracking application with Firebase authentication, workout sessions, progress, water tracking, a live Android step counter, and daily food/calorie logging.

## Run the project

From the project root:

```powershell
fvm flutter pub get
fvm flutter analyze
fvm flutter run
```

For live step tracking, connect a physical Android phone and run:

```powershell
fvm flutter devices
fvm flutter run -d YOUR_DEVICE_ID
```

Grant the **Physical activity** permission when Android asks. The app uses the phone's step-counter sensor. Chrome does not expose the phone's pedometer sensor, so the live step counter is not available in the web build. A compatible device with a step-counter sensor is required.

The Android step counter is cumulative since device boot. FitTrack stores a daily baseline and calculates the steps observed for the current day. If step tracking is enabled for the first time partway through a day, steps taken before the first sensor reading cannot be reconstructed without a health-history integration.

## Theme

Open **Profile → Appearance → App theme** and choose System default, Light, or Dark. The selection is stored locally.

## Food and calories

Open the **Food** tab, choose a food, enter the amount eaten in grams, and select **Calculate & add calories**. Calories are estimated using the selected food's kcal per 100 g. For foods not in the list, select **Add a food not in the list** and enter the kcal per 100 g from its nutrition label. Entries are saved locally per signed-in user and calendar day.

Nutrition values are estimates and can vary by recipe, brand, ingredients, and cooking method. This is a food log, not medical nutrition advice.

## Existing services

Firebase configuration is retained in `lib/firebase_options.dart` and `firebase.json`. Do not commit private service credentials or production signing keys to a public repository.
