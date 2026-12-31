# Trackiva

Trackiva is a responsive task and project tracker built with Flutter Web and Material 3. The starter workspace includes an overview dashboard, task list, project summaries, task creation, completion controls, and local persistence.

## Run the web app

```powershell
flutter pub get
flutter run -d chrome
```

## Structure

```text
lib/
├── models/       # Task and status data models
├── screens/      # Overview, tasks, and project pages
├── services/     # SharedPreferences task repository
├── theme/        # Material 3 light and dark themes
└── widgets/      # Reusable task and UI components
```

Tasks are stored in browser local storage through `SharedPreferences` on web and the platform preferences store on mobile. This starter does not connect to a remote backend.
