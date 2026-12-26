# terminasks

Day-by-day kanban dressed as a terminal session. Native desktop app for Windows, Linux and macOS, built with Flutter.

Status: the day, the week and the year of the tasks, the notes and the copies of the data. The board shows the open day in columns, with filters and a search; the agenda, the whole week by the hour; the heatmap, the year as a map of its days. The mouse and the keyboard create, edit, complete, move on and delete a task, and a fixed one repeats by itself on the days of the week that are chosen. In the agenda, the mouse also takes a block to another hour or another day, stretches it by its foot, and drags the borders of the days and the column of the hours to size them. The categories are edited in the app, which has a light and a dark mode, ten fonts and sounds, and keeps [copies of the data](#data-and-secrets). Short sounds answer what is done and what could not be done.

The notes are in a panel at the right, which `b` opens and closes: loose or in folders, each with a title and a text of topics, items and boxes to mark, saved as it is written. A task can point at a note, and its card opens it.

A link of a note opens with a click while the note is read, and while it is written with a click on its arrow or with Ctrl and a click on its word (Cmd on macOS); the right button on it opens, copies or changes it.

## Keys

What acts on a task is for the one with the cursor. While a text is written, the letters are of the text. In the app, `?` opens this list, with the commands that are typed after `:`.

| Keys | What they do |
| --- | --- |
| `↑` `↓` or `k` `j` | Go to the task above or below |
| `←` `→` or `h` `l` | Go to the column beside, or to the day beside in the agenda |
| `g` `G` | Go to the first or the last task of the column, or of the day in the agenda |
| `Shift` + `←` `→`, or `H` `L` | Move the task to the column beside |
| `x` or `Space` | Complete the task, or open it again |
| `Enter` or `e` | Edit the task |
| `n` or `a` | New task |
| `d` or `Delete` | Delete the task; a fixed one, only on that day |
| `[` `]` | Previous or next day |
| `{` `}` | Previous or next week |
| `1` to `7` | Day of the open week, from Monday |
| `t` | Back to today |
| `v` `V` | Next or previous view |
| `/` | Board: search in the tasks of the day |
| `f` `F` | Board: filter by category, or take every filter away |
| `+` `-` `0` | Agenda: taller or shorter hours, or the standard size |
| Arrows, then `Enter` | Heatmap: change the open day, and show it on the board |
| `b` | Open the notes, or close them from outside of their panel; in it, `Esc` closes them |
| `c` | Light or dark mode |
| `m` | Sound on or off |
| `:` | Command line |
| `Ctrl` + `Enter` (Cmd on macOS) | Save the form |
| `Esc` | Close or cancel |
| `?` | Help |

## Command line

`:` opens the command line, in the status bar. Its commands are in Portuguese, as the app: the list over it says what each one does and narrows while it is typed. Tab completes, Enter runs and Esc closes it.

| To | Commands |
| --- | --- |
| Create a task | `nova <título>` |
| Go to a day or a view | `hoje`, `dia <dd/mm>`, `ver <quadro\|agenda\|heatmap>` |
| Change how the app looks and sounds | `tema <nome>`, `fonte <nome>`, `modo <claro\|escuro>`, `som <on\|off>` |
| Open a panel | `notas`, `categorias`, `fixas`, `copia`, `ajuda` |

Two of the panels change what the tasks are made of. `categorias` creates, renames, colors and deletes the categories. `fixas` lists the tasks that repeat, to edit one, to stop it or to create another.

## Install

Uninstalling the app leaves [the data](#data-and-secrets) in its folder and, for whoever keeps copies in an S3 bucket, the key in the password vault of the system. To take the key away, press `esquecer` in the panel that `:copia` opens, before uninstalling.

### Windows

For Windows 10 or 11, on 64-bit Intel or AMD. Open the installer, `terminasks-<version>-windows-x64-setup.exe`. It is not signed, so the first time Windows covers it with a blue screen: click `Mais informações` and then `Executar assim mesmo`. Where Smart App Control is on, Windows 11 blocks an app that is not signed, with no exception for a single app.

To uninstall it, use the list of apps in the settings of Windows.

### Linux

The package is for Ubuntu 24.04 or newer, on 64-bit Intel or AMD. In the folder where it was saved:

```
sudo apt install ./terminasks-<version>-linux-amd64.deb
```

`sudo apt remove terminasks` uninstalls it.

### macOS

For macOS 13 or newer. Open the image, `terminasks-<version>-macos-universal.dmg`, and drag the app onto `Applications`. It is not signed by a developer that Apple knows, so the first time macOS refuses to open it. Close that warning with `OK`, never with the button that moves the app to the trash. Then, within an hour:

1. Open the Apple menu, `Ajustes do Sistema`, `Privacidade e Segurança`, and go down to `Segurança`.
2. Click `Abrir`, and then `Abrir Mesmo Assim`.
3. Type the password of the computer and click `OK`.

To uninstall it, move the app to the trash.

### Builds for tests

The published versions are in [the releases](../../releases). While that page is empty, what there is to install is the build for tests. Each run of the checks keeps its installers, as `terminasks-installer-windows`, `terminasks-installer-linux` and `terminasks-installer-macos`, at the foot of its page on GitHub, for whoever is signed in. That build is another app: it has a name and [data](#data-and-secrets) of its own, and stays beside the published one. On Linux its package is `terminasks-teste`.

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

On Windows, this opens and closes the built app several times, checks its window and saves three photos of it (`opened.png`, `reopened.png` and `written.png`). It forgets where the window was left, and expects the app in the dark. The last time, it presses the keys of the computer to write a task named `smoke` and random characters, which stays on the open day, in the data of the builds for tests. The app built like this is one of them, so all of it stays away from [the real data](#data-and-secrets). Outside GitHub, it refuses a build with the number of a version. Do not type meanwhile:

```
flutter build windows --release
powershell -NoProfile -ExecutionPolicy Bypass -File tool/smoke/windows.ps1 -Exe build/windows/x64/runner/Release/terminasks.exe -Shots build/shots
```

Every push runs these checks on GitHub and builds the app for the three systems (`.github/workflows/checks.yml`).

## Release a version

A tag in git publishes a version: GitHub runs the checks, builds the three installers with the number of the tag, and puts them in [the releases](../../releases). The number is not written in any file. These are the four commands, in the folder of the project, for version `0.1.0`:

1. See which e-mail goes in the tag, where anyone can read it:

   ```
   git config user.email
   ```

   It prints one address. If it does not end in `@users.noreply.github.com`, stop: that is a personal address. The one to use is in `Settings`, `Emails`, on GitHub, and `git config user.email "<that address>"` changes it.

2. Bring what is in `main` on GitHub. It changes no file in the folder:

   ```
   git fetch origin main
   ```

   It prints a line that ends in `main -> FETCH_HEAD`.

3. Create the tag on the last commit of that `main`, whatever branch the folder is in:

   ```
   git tag -a v0.1.0 -m "What changed, in a few words" origin/main
   ```

   It prints nothing. The message is the title of the version, the one that the app shows when it tells that there is a new one: write it in Portuguese. To say more in the page of the version, add another `-m "..."` before `origin/main`.

4. Send the tag. This is what publishes:

   ```
   git push origin v0.1.0
   ```

   It prints a line with `[new tag] v0.1.0 -> v0.1.0`. In the `Actions` tab of GitHub, a run with the name of the tag starts. When all of it is green, the version is in the releases, with its three files.

A tag is `v` and three numbers, as `v0.1.0`: the checks refuse any other. The next one is always greater.

### If the checks refuse it

First see whether the version is in [the releases](../../releases).

- **It is not there, and something has to be fixed.** Delete the tag on GitHub and in the folder, fix it in `main`, and start again from the second command, with the same number:

  ```
  git push origin --delete v0.1.0
  git tag -d v0.1.0
  ```

  The first prints a line with `[deleted] v0.1.0`; the second, `Deleted tag 'v0.1.0'` and the start of its number. Do not leave a tag with no version: the checks take it for a published one, and compare the format of the database with it.
- **It is not there, and it was only the machine of GitHub,** as a download that failed. In the page of the run, click `Re-run failed jobs`.
- **It is there.** Someone may already have it: that number is never used again. Fix it in `main` and release the next one, `v0.1.1`.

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

A published version asks GitHub, once each time it opens, whether there is a new version, and nothing else leaves the computer for that.

Once a day, the app puts a copy of the data in `copias`, inside that folder, and keeps the 14 newest. With the key of an S3 bucket, typed in the panel that `:copia` opens, the copies go there too. When the data do not open, press `restaurar uma cópia` on the screen that says so: the chosen copy takes their place, and they stay among the copies, as `antes de restaurar`. The key stays only in the password vault of the system, never in a file, in a log or in a message, and its secret never leaves the computer: it only signs the requests.

No credential, personal data or database file belongs in the code, in the tests or in the history.

## Licenses of what comes with the app

| What | License | Where its text is |
| --- | --- | --- |
| Nine of the fonts | SIL Open Font License 1.1 | `OFL.txt`, in the folder of each one in `assets/fonts/` |
| Ubuntu Mono | Ubuntu Font Licence 1.0 | `assets/fonts/ubuntu_mono/UFL.txt` |
| Flutter, SQLite and the other libraries | Of each one | `NOTICES.Z`, a text packed with gzip that the build writes |

The installed app has all of them, in its folder `flutter_assets`.
