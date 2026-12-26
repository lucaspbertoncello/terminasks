import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/app/startup/load_startup.dart';
import 'package:terminasks/app/startup/startup_gate.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/data/database/open_app_database.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/version/app_build.dart';

import '../fakes/fake_app_window.dart';
import '../fakes/fake_backup_folder.dart';
import '../fakes/fake_link_opener.dart';
import '../fakes/fake_secret_store.dart';
import '../fakes/recorded_errors.dart';

/// Opens the app over the database in [file], as `main` does.
///
/// The database answers from another isolate, in real time: a test does all of
/// this inside `runAsync`.
Future<StartupReady> openSavedApp(WidgetTester tester, File file) async {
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
      openLink: FakeLinkOpener().open,
      vault: FakeSecretStore(),
      appBuild: const AppBuild.test(),
      readLatestVersion: () async => null,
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
    font: ready.font,
    unknownFont: ready.unknownFont,
    filter: ready.filter,
    view: ready.view,
    agendaSize: ready.agendaSize,
    heatChoice: ready.heatChoice,
    isSoundOn: ready.isSoundOn,
    today: ready.today,
    movedCount: ready.movedCount,
    rolloverFailure: ready.rolloverFailure,
    hasLostData: ready.hasLostData,
  );
}

/// Takes the app off the screen and waits until nothing holds the file.
Future<void> closeSavedApp(WidgetTester tester, StartupReady ready) async {
  await tester.pumpWidget(const SizedBox());
  await ready.database.close();
}

/// Waits until another connection reads [value] under [key] in [file].
Future<void> waitForSaved(File file, SettingKey key, String value) async {
  final reader = sqlite3.open(file.path, mode: OpenMode.readOnly);
  // The app may be writing at that very moment.
  waitWhenBusy(reader);
  try {
    final waited = Stopwatch()..start();
    while (waited.elapsed < const Duration(seconds: 5)) {
      final rows = reader.select('SELECT value FROM settings WHERE key = ?', [
        key.code,
      ]);
      if (rows.length == 1 && rows.first['value'] == value) {
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
  } finally {
    reader.close();
  }
  fail('"$value" was not saved under "${key.code}".');
}
