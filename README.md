# terminasks

Day-by-day kanban dressed as a terminal session. Native desktop app for Windows, Linux and macOS, built with Flutter.

Status: skeleton. The app opens an empty window.

## Requirements

- Flutter 3.50.4 (stable channel), exactly: `pubspec.yaml` pins it, and the checks install the same one
- Windows: Visual Studio with the "Desktop development with C++" workload

## Commands

```
flutter pub get
flutter run -d windows
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

On Windows, this opens the built app, checks its window, saves a photo of it and closes it:

```
flutter build windows --release
powershell -NoProfile -ExecutionPolicy Bypass -File tool/smoke/windows.ps1 -Exe build/windows/x64/runner/Release/terminasks.exe -Shots build/shots
```

Every push runs these checks on GitHub and builds the app for the three systems (`.github/workflows/checks.yml`).

## Layout

See [lib/README.md](lib/README.md).

## Data and secrets

The app keeps its data in a local SQLite file, outside this repository. No credential, personal data or database file belongs in the code, in the tests or in the history.
