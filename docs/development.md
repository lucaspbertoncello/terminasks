# Developing terminasks

## Requirements

- Flutter 3.50.4 (stable channel), exactly: `pubspec.yaml` pins it, and the checks install the same one
- Windows: Visual Studio with the "Desktop development with C++" workload
- Linux: `sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev libstdc++-12-dev`
- macOS: Xcode

## Commands

In the place of `windows`, `linux` and `macos` run the app on the other systems.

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

On Windows, this opens and closes the built app several times, checks its window and saves three photos of it (`opened.png`, `reopened.png` and `written.png`). It forgets where the window was left, and expects the app in the dark. The last time, it presses the keys of the computer to write a task named `smoke` and random characters, which stays on the open day, in the data of the builds for tests. The app built like this is one of them, so all of it stays away from [the real data](data.md). Outside GitHub, it refuses a build with the number of a version. Do not type meanwhile:

```
flutter build windows --release
powershell -NoProfile -ExecutionPolicy Bypass -File tool/smoke/windows.ps1 -Exe build/windows/x64/runner/Release/terminasks.exe -Shots build/shots
```

Every push runs these checks on GitHub and builds the app for the three systems (`.github/workflows/checks.yml`).

No credential, personal data or database file belongs in the code, in the tests or in the history.

## Layout

See [lib/README.md](../lib/README.md).
