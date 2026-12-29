<div align="center">

<img src="macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_128.png" width="88" alt="">

# terminasks

**A day-by-day kanban dressed as a terminal session.**<br>
Native desktop app for Windows, macOS and Linux.

[![Latest version](https://img.shields.io/github/v/release/lucaspbertoncello/terminasks?label=version&color=D97757)](https://github.com/lucaspbertoncello/terminasks/releases/latest)
[![Checks](https://github.com/lucaspbertoncello/terminasks/actions/workflows/checks.yml/badge.svg?branch=main)](https://github.com/lucaspbertoncello/terminasks/actions/workflows/checks.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-8A8A80)](LICENSE)

[**Download**](https://github.com/lucaspbertoncello/terminasks/releases/latest) · [Install](docs/install.md) · [Keys and commands](docs/usage.md) · [Develop](docs/development.md)

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/images/board-light.png">
  <img src="docs/images/board-dark.png" alt="The board of a day: columns of late, to do, doing and done tasks, with the date in big digits and the keys at the foot">
</picture>

</div>

Each day has a board of its own. What was not finished yesterday is waiting today, marked as late; a task that repeats stays on its day. Everything works with the mouse, and everything works without it: `j` `k` to move, `n` for a new task, `x` to complete, `:` for a command.

The app is in Brazilian Portuguese. It needs no account, and the tasks stay on your computer.

## What it does

- **Board:** the open day in four columns, with filters, a search, deadlines that count down and tasks that repeat on the days of the week you choose.
- **Agenda:** the whole week by the hour. Drag a block to another time or day, or stretch it.
- **Heatmap:** the year as a map of its days, by tasks done, hours or completion.
- **Notes:** folders, topics and boxes to mark, in a panel at the side. A task can point at a note.
- **Command line:** `:nova Pagar a luz @18 !alta +pessoal` creates a task without opening a form.
- **Your way:** light and dark modes, ten fonts, sounds that can be turned off.
- **Copies:** one a day, kept on the computer and, if you want, in an S3 bucket of yours.

| Agenda | Heatmap |
| --- | --- |
| ![The week by the hour](docs/images/agenda.png) | ![The year as a map of its days](docs/images/heatmap.png) |
| **Notes** | **Command line** |
| ![A note open beside the board](docs/images/notes.png) | ![The list of commands over the board](docs/images/command.png) |

## Download

The three installers are in [the latest version](https://github.com/lucaspbertoncello/terminasks/releases/latest).

| System | File | Needs |
| --- | --- | --- |
| Windows | `...-windows-x64-setup.exe` | Windows 10 or 11, 64-bit Intel or AMD |
| macOS | `...-macos-universal.dmg` | macOS 13 or newer, Apple or Intel chip |
| Linux | `...-linux-amd64.deb` | Ubuntu 24.04 or newer, 64-bit Intel or AMD |

The app has no paid signature, so Windows and macOS warn the first time it opens: [how to open it](docs/install.md).

## Main keys

| Keys | What they do |
| --- | --- |
| `h` `j` `k` `l` or the arrows | Move between the tasks |
| `n` | New task |
| `Enter` | Edit |
| `x` | Complete, or open again |
| `[` `]` and `t` | Previous day, next day, today |
| `v` | Board, agenda, heatmap |
| `b` | Notes |
| `:` | Command line |
| `?` | All the keys |

The whole list is in [docs/usage.md](docs/usage.md).

## Your data

Everything is in one SQLite file on your computer. The app goes to the internet for two things only: to ask GitHub whether there is a new version, and to send copies to your S3 bucket, if you set one. Where the file is, and how the copies work: [docs/data.md](docs/data.md).

## Build it

With [Flutter](https://docs.flutter.dev/install) 3.50.4 and the tools of [your system](docs/development.md#requirements):

```
git clone https://github.com/lucaspbertoncello/terminasks.git
cd terminasks
flutter pub get
flutter run -d windows
```

Use `macos` or `linux` in the place of `windows`. What is built like this is a build for tests, with data of its own, beside the installed app.

| Page | What it has |
| --- | --- |
| [docs/development.md](docs/development.md) | Requirements, tests and generated files |
| [lib/README.md](lib/README.md) | The four layers of the code, and who may import whom |
| [docs/releasing.md](docs/releasing.md) | How a version is published |

## License

The code is under the [MIT License](LICENSE). What comes with the app keeps its own:

| What | License | Where its text is |
| --- | --- | --- |
| Nine of the fonts | SIL Open Font License 1.1 | `OFL.txt`, in the folder of each one in `assets/fonts/` |
| Ubuntu Mono | Ubuntu Font Licence 1.0 | `assets/fonts/ubuntu_mono/UFL.txt` |
| Flutter, SQLite and the other libraries | Of each one | `NOTICES.Z`, a text packed with gzip that the build writes |
| Visual C++ runtime, in the Windows app (`msvcp140.dll`, `vcruntime140.dll` and others) | Microsoft Software License Terms | In the license terms of Visual Studio, on the site of Microsoft |

The installed app has the texts of the fonts and of the libraries, in its folder `flutter_assets`.
