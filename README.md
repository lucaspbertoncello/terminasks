# terminasks

Day-by-day kanban dressed as a terminal session. Native desktop app for Windows, Linux and macOS, built with Flutter.

Status: skeleton. The app opens an empty window.

## Requirements

- Flutter 3.50.2 or newer (stable channel)
- Windows: Visual Studio with the "Desktop development with C++" workload

## Commands

```
flutter pub get
flutter run -d windows
flutter analyze
flutter test
dart format --output=none --set-exit-if-changed .
```

## Layout

See [lib/README.md](lib/README.md).

## Data and secrets

The app keeps its data in a local SQLite file, outside this repository. No credential, personal data or database file belongs in the code, in the tests or in the history.
