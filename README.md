# terminasks

Day-by-day kanban dressed as a terminal session. Native desktop app for Windows, Linux and macOS, built with Flutter.

Status: the board. The app shows the tasks of the open day in their columns, with the week, the filters and the search. Tasks are created, edited, moved and deleted with the mouse or the keyboard, and a fixed task repeats by itself on the days of the week that are chosen.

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

After changing a table, these write the generated files again. The checks fail when one of them is out of date:

```
dart run build_runner build
dart run drift_dev schema dump lib/data/database/app_database.dart drift_schemas/
dart run drift_dev schema generate drift_schemas/ test/data/database/generated/
dart format .
```

On Windows, this opens and closes the built app several times, checks its window and saves two photos of it. It forgets where the window was left, and expects the app in the dark:

```
flutter build windows --release
powershell -NoProfile -ExecutionPolicy Bypass -File tool/smoke/windows.ps1 -Exe build/windows/x64/runner/Release/terminasks.exe -Shots build/shots
```

Every push runs these checks on GitHub and builds the app for the three systems (`.github/workflows/checks.yml`).

## Layout

See [lib/README.md](lib/README.md).

## Data and secrets

The app keeps its data in a local SQLite file, outside this repository. No credential, personal data or database file belongs in the code, in the tests or in the history.
