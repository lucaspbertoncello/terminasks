import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/app/startup/load_startup.dart';
import 'package:terminasks/app/startup/startup_gate.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/data/database/open_app_database.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shell/app_shell.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

import '../../support/fakes/fake_app_window.dart';
import '../../support/fakes/fake_backup_folder.dart';
import '../../support/fakes/recorded_errors.dart';
import '../../support/input/press_tone_key.dart';
import '../../support/pump/pump_themed.dart';

void main() {
  late Directory folder;
  late File file;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('terminasks-tone-');
    file = File('${folder.path}/terminasks/terminasks.sqlite');
  });
  tearDown(() => folder.deleteSync(recursive: true));

  testWidgets('the chosen tone is there when the app opens again', (
    tester,
  ) async {
    useScreen(tester);

    // The database answers from another isolate, in real time.
    await tester.runAsync(() async {
      final first = await _open(tester, file);
      expect(_toneOnScreen(tester), Tone.dark);
      await pressToneKey(tester);
      await _waitForSaved(file, 'light');
      await _close(tester, first);

      final second = await _open(tester, file);
      expect(_toneOnScreen(tester), Tone.light);
      await _close(tester, second);
    });
  });
}

/// Opens the app over the database in [file], as `main` does.
Future<StartupReady> _open(WidgetTester tester, File file) async {
  final errors = RecordedErrors();
  Future<StartupResult> load() {
    return loadStartup(
      databaseFile: () => file,
      now: DateTime.now,
      report: errors.report,
    );
  }

  final ready = await load() as StartupReady;
  await tester.pumpWidget(
    StartupGate(
      first: _withCopyOfToday(ready),
      load: load,
      now: DateTime.now,
      asksForLessMotion: () => false,
      window: FakeAppWindow(),
      report: errors.report,
      playSound: (_) {},
    ),
  );
  await tester.pump();
  return ready;
}

/// What [ready] opened, with nothing to copy: the disk would only answer after
/// the end of the test.
StartupReady _withCopyOfToday(StartupReady ready) {
  return StartupReady(
    database: ready.database,
    backups: FakeBackupFolder(copies: [BackupCopy.madeAt(DateTime.now())]),
    tone: ready.tone,
    unknownTone: ready.unknownTone,
    filter: ready.filter,
    today: ready.today,
    movedCount: ready.movedCount,
    rolloverFailure: ready.rolloverFailure,
  );
}

/// Takes the app off the screen and waits until nothing holds the file.
Future<void> _close(WidgetTester tester, StartupReady ready) async {
  await tester.pumpWidget(const SizedBox());
  await ready.database.close();
}

Tone _toneOnScreen(WidgetTester tester) {
  return TerminalTheme.of(tester.element(find.byType(AppShell))).tone;
}

/// Waits until another connection reads [mode] in [file].
Future<void> _waitForSaved(File file, String mode) async {
  final reader = sqlite3.open(file.path, mode: OpenMode.readOnly);
  // The app may be writing at that very moment.
  waitWhenBusy(reader);
  try {
    final waited = Stopwatch()..start();
    while (waited.elapsed < const Duration(seconds: 5)) {
      final rows = reader.select(
        "SELECT value FROM settings WHERE key = 'mode'",
      );
      if (rows.length == 1 && rows.first['value'] == mode) {
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
  } finally {
    reader.close();
  }
  fail('The tone $mode was not saved.');
}
