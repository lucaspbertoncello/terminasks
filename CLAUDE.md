# terminasks: code repository

Flutter desktop app (Windows, Linux, macOS). This repository is **public**.

## Before writing code

- If `CLAUDE.local.md` exists, read it first: it points to the private planning notes (requirements, design system, code rules, git flow), which take precedence over this file.
- Read `lib/README.md`: the four layers and who may import whom.

## Always

- Code, comments and commits in English. Text shown on screen in Portuguese.
- One responsibility per file, at most 200 lines. Search for an existing function, class or component before creating one.
- `domain` is plain Dart. The screen never talks to the database.
- No color, size, duration or font written inline: everything comes from the theme.
- Tests first. `flutter analyze` with no warnings.
- No webview, in any form.
- Never commit a credential, a personal path, personal data or a database file. Add files one by one, never `git add .`.
- Conventional Commits with scope, title up to 72 characters. Nothing goes to `main` except through a pull request merged with a merge commit.

## Checks

```
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```
