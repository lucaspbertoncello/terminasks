# terminasks: code repository

Flutter 3.50.4 desktop app (Windows, Linux, macOS). This repository is **public**.

## Before writing code

- If `CLAUDE.local.md` exists, read it first: it points to the private planning notes (requirements, design system, code rules, git flow), which take precedence over this file.
- Read `lib/README.md`: the four layers and who may import whom.

## Always

- Code, comments and commits in English. Text shown on screen in Portuguese.
- One responsibility per file, at most 200 lines. Search for an existing function, class or component before creating one.
- `domain` is plain Dart. The screen never talks to the database.
- No color, font, curve or animation duration outside `lib/ui/theme/`. A component's own measure is a named constant in its file; a duration that is a rule is a named constant in its subject.
- Tests first. `flutter analyze` with no warnings.
- No webview, in any form.
- Never commit a credential, a personal path, personal data or a database file. Add files one by one, never `git add .`.
- Conventional Commits with scope, title up to 72 characters. Nothing goes to `main` except a branch that is green on the three systems, joined with a merge commit: no squash, no rebase.

## Checks

```
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test --concurrency=2
```

After changing `tool/`, which only GitHub runs from end to end:

```
for f in tool/ci/*.sh $(git ls-files -co --exclude-standard 'tool/release/*.sh' 'tool/release/**/*.sh' 'tool/smoke/*.sh'); do bash -n "$f" || exit 1; done
powershell -NoProfile -Command 'Get-ChildItem tool/smoke/*.ps1 | ForEach-Object { $e = $null; [void][System.Management.Automation.Language.Parser]::ParseFile($_.FullName, [ref]$null, [ref]$e); if ($e) { $e; exit 1 } }'
```
