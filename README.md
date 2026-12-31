# Trackiva

Trackiva is a clean, responsive task tracking workspace for keeping projects and next steps in view. Its welcoming Dashboard explains awareness tracking and offers quick starts for creating a tracker record or exploring definitions. Built with Flutter Web and Material 3, it includes Dashboard, Awareness Guide, My Tracker, and Status Summary destinations, plus local persistence.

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

Awareness Guide resources are bundled in `Source-Code/assets/data/awareness_resources.json` and organized into Definitions, Rights, Responsibilities, and Guidance. The matching JSON Schema documents each resource’s required fields.
