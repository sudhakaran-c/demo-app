# Trackiva

Trackiva is a clean, responsive task tracking workspace for keeping projects and next steps in view. Built with Flutter Web and Material 3, it includes Dashboard, Awareness Guide, My Tracker, and Status Summary destinations, plus local persistence so changes remain available between sessions.

## Start the app

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome
```

The app is also configured for Android. To build a release APK, run `flutter build apk --release` from `Source-Code/`.

## Project structure

```text
Source-Code/lib/
├── models/       # Task, status, and priority definitions
├── screens/      # Dashboard, guide, tracker, and status pages
├── services/     # Local task persistence
├── theme/        # Material 3 themes
└── widgets/      # Reusable interface components
```

Trackiva saves task data locally with `SharedPreferences`; no backend or account setup is required for this starter. On web, the data stays in that browser’s local storage.
