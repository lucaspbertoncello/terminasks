# Data and secrets

The app keeps its data in a local SQLite file, outside this repository. Only a published version, built with a number, opens the real one: the version in `pubspec.yaml` is always `0.0.0`, and what is built with it is a build for tests, with a folder of its own.

| System | Published version | Build for tests |
| --- | --- | --- |
| Windows | `%APPDATA%\terminasks` | `%APPDATA%\terminasks-teste` |
| Linux | `~/.local/share/terminasks` | `~/.local/share/terminasks-teste` |
| macOS | `~/Library/Application Support/terminasks` | `~/Library/Application Support/terminasks-teste` |

On Linux, `$XDG_DATA_HOME` takes the place of `~/.local/share` when it is set.

## Errors

An error that nobody expected leaves a trace in `erros.log`, in that same folder: `%APPDATA%\terminasks\erros.log` in the published version on Windows, for instance. Each entry has the time, the version (`teste` in a build for tests), the kind of the error, the code that SQLite or the system gave, and the path in the code, with the name of the read when that path does not tell it. It never has the message of the error, nor anything of a task or of a note. At 256 KB the file becomes `erros-anterior.log`, in the place of the one before, and a new one starts. It never leaves the computer.

## New versions

A published version asks GitHub, once each time it opens, whether there is a new version, and nothing else leaves the computer for that.

## Copies

Once a day, the app puts a copy of the data in `copias`, inside that folder, and keeps the 14 newest. With the key of an S3 bucket, typed in the panel that `:copia` opens, the copies go there too. When the data do not open, press `restaurar uma cópia` on the screen that says so: the chosen copy takes their place, and they stay among the copies, as `antes de restaurar`. The key stays only in the password vault of the system, never in a file, in a log or in a message, and its secret never leaves the computer: it only signs the requests.
