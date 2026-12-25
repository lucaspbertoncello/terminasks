# lib

Four layers, each split by subject (`<layer>/<subject>/`). Nothing lives loose, except `main.dart`.

| Layer | What it holds | May import |
| --- | --- | --- |
| `domain/` | Pure rules. Plain Dart: no Flutter, no database, no state library | nothing |
| `data/` | Tables, queries and repositories | `domain` |
| `ui/` | Screens and components. Draws and forwards what the person did | `domain`; reaches `data` only through providers, never `data/database/` |
| `app/` | Wires the three together and opens the window | all |

A folder is created with its first file. `test/` mirrors this tree.

`test/architecture/` checks this table against every import and export in `lib/`.
