# terminasks

Day-by-day kanban dressed as a terminal session. Native desktop app for Windows, Linux and macOS, built with Flutter.

Status: the board, the agenda, the heatmap and the list of the notes. The app shows the tasks of the open day in their columns, the ones of the whole week by the hour, or the year as a map of its days, with the filters and the search on the board; `v` and `V` go from one view to the next and to the one before. The mouse and the keyboard create, edit, complete, move on and delete them, and a fixed task repeats by itself on the days of the week that are chosen.

## Install

### Windows

Open the installer, `terminasks-<version>-windows-x64-setup.exe`. It is not signed, so the first time Windows covers it with a blue screen: click `Mais informações` and then `Executar assim mesmo`. Where Smart App Control is on, Windows 11 blocks an app that is not signed, with no exception for a single app.

### Linux

The package is for Ubuntu 24.04 or newer, on 64-bit Intel or AMD. In the folder where it was saved:

```
sudo apt install ./terminasks-<version>-linux-amd64.deb
```

`sudo apt remove terminasks` uninstalls it. The data stays.

### macOS

Open the image, `terminasks-<version>-macos-universal.dmg`, and drag the app onto `Applications`. It is not signed by a developer that Apple knows, so the first time macOS refuses to open it. Close that warning with `OK`, never with the button that moves the app to the trash. Then, within an hour:

1. Open the Apple menu, `Ajustes do Sistema`, `Privacidade e Segurança`, and go down to `Segurança`.
2. Click `Abrir`, and then `Abrir Mesmo Assim`.
3. Type the password of the computer and click `OK`.

To uninstall it, move the app to the trash. The data stays.

### Builds for tests

There is no published version yet. Each run of the checks keeps the installers of the build for tests, as `terminasks-installer-windows`, `terminasks-installer-linux` and `terminasks-installer-macos`, at the foot of its page on GitHub, for whoever is signed in. That build is another app: it has a name and [data](#data-and-secrets) of its own, and stays beside the published one. On Linux its package is `terminasks-teste`.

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

On Windows, this opens and closes the built app several times, checks its window and saves three photos of it (`opened.png`, `reopened.png` and `written.png`). It forgets where the window was left, and expects the app in the dark. The last time, it presses the keys of the computer to write a task named `smoke` and random characters, which stays on the open day, in the data of the builds for tests. The app built like this is one of them, so all of it stays away from [the real data](#data-and-secrets). Outside GitHub, it refuses a build with the number of a version. Do not type meanwhile:

```
flutter build windows --release
powershell -NoProfile -ExecutionPolicy Bypass -File tool/smoke/windows.ps1 -Exe build/windows/x64/runner/Release/terminasks.exe -Shots build/shots
```

Every push runs these checks on GitHub and builds the app for the three systems (`.github/workflows/checks.yml`).

## Layout

See [lib/README.md](lib/README.md).

## Data and secrets

The app keeps its data in a local SQLite file, outside this repository. Only a published version, built with a number, opens the real one: the version in `pubspec.yaml` is always `0.0.0`, and what is built with it is a build for tests, with a folder of its own.

| System | Published version | Build for tests |
| --- | --- | --- |
| Windows | `%APPDATA%\terminasks` | `%APPDATA%\terminasks-teste` |
| Linux | `~/.local/share/terminasks` | `~/.local/share/terminasks-teste` |
| macOS | `~/Library/Application Support/terminasks` | `~/Library/Application Support/terminasks-teste` |

On Linux, `$XDG_DATA_HOME` takes the place of `~/.local/share` when it is set.

An error that nobody expected leaves a trace in `erros.log`, in that same folder: `%APPDATA%\terminasks\erros.log` in the published version on Windows, for instance. Each entry has the time, the version (`teste` in a build for tests), the kind of the error, the code that SQLite or the system gave, and the path in the code, with the name of the read when that path does not tell it. It never has the message of the error, nor anything of a task or of a note. At 256 KB the file becomes `erros-anterior.log`, in the place of the one before, and a new one starts. It never leaves the computer.

Once a day, the app puts a copy of the data in `copias`, inside that folder, and keeps the 14 newest. With the key of an S3 bucket, typed in the panel that `:copia` opens, the copies go there too. The key stays only in the password vault of the system, never in a file, in a log or in a message, and its secret never leaves the computer: it only signs the requests.

No credential, personal data or database file belongs in the code, in the tests or in the history.
