# Trackiva

Trackiva is a responsive task and project tracker built with Flutter Web and Material 3. The welcoming Dashboard explains awareness tracking and offers quick starts to create a tracker record or explore key definitions. The workspace includes Dashboard, Awareness Guide, My Tracker, and Status Summary destinations, task completion controls, and local persistence.

## Run the web app

```powershell
flutter pub get
flutter run -d chrome
```

## Structure

```text
lib/
├── models/       # Task and status data models
├── screens/      # Dashboard, guide, tracker, and status pages
├── services/     # SharedPreferences task repository
├── theme/        # Material 3 light and dark themes
└── widgets/      # Reusable task and UI components
```

Tasks are stored in browser local storage through `SharedPreferences` on web and the platform preferences store on mobile. This starter does not connect to a remote backend.

Awareness resources are bundled JSON grouped into Definitions, Rights, Responsibilities, and Guidance. Each resource has an ID, title, summary, detailed explanation, tags, and ISO date in `lastUpdated`. The schema contract is documented in `assets/data/awareness_resources.schema.json`.

Guidance resources include step IDs and plain-language checklist text. Completed step IDs are saved locally with `SharedPreferences` so reading progress survives app restarts.
