import 'dart:io';

import 'package:terminasks/app/startup/failure_reason.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/data/backup/backup_folder.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/open_app_database.dart';
import 'package:terminasks/data/logs/report_error_provider.dart';
import 'package:terminasks/data/settings/settings_repository.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/board/saved_filter.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';

/// Opens the database in [databaseFile], reads the saved tone and filter, and
/// takes what was left open to the late ones of the day that [now] gives.
///
/// Tells [report] why the data did not open, or why nothing moved.
///
/// Never throws: any error at all becomes a [StartupFailed]. Without a window
/// to show it, the app would be alive and look dead.
Future<StartupResult> loadStartup({
  required File Function() databaseFile,
  required DateTime Function() now,
  required ReportError report,
}) async {
  BackupFolder? backups;
  AppDatabase? opened;
  try {
    final file = databaseFile();
    final copies = backups = BackupFolder(database: file);
    final database = opened = openAppDatabase(file, now: now);
    final settings = SettingsRepository(database, now: now);
    // The first query is the one that opens the file.
    final saved = toneFromSaved(await settings.read(SettingKey.mode));
    final filter = filterFromSaved(await settings.read(SettingKey.boardFilter));
    final today = Day.of(now());
    // Always the last step: a failure after it would lose the count, and the
    // next try would find nothing to move.
    final (:movedCount, :failure) = await _rollOver(
      TasksRepository(database, now: now),
      today,
      report,
    );
    return StartupReady(
      database: database,
      backups: copies,
      tone: saved.tone,
      unknownTone: saved.unknown,
      filter: filter,
      today: today,
      movedCount: movedCount,
      rolloverFailure: failure,
    );
  } on Object catch (error, stackTrace) {
    report(error, stackTrace);
    await _release(opened);
    return StartupFailed(backups: backups, reason: failureReason(error));
  }
}

/// Takes to [today] what was left open before it, or tells why nothing moved:
/// the app opens all the same.
Future<({int movedCount, WriteFailure? failure})> _rollOver(
  TasksRepository tasks,
  Day today,
  ReportError report,
) async {
  try {
    final moved = await tasks.rollOverTo(today);
    return (movedCount: moved.length, failure: null);
  } on WriteFailure catch (failure, stackTrace) {
    // It does not go through the queue of writes, which would tell of it.
    report(failure, stackTrace);
    return (movedCount: 0, failure: failure);
  }
}

/// Closes a database that failed, so that nothing holds the file.
Future<void> _release(AppDatabase? database) async {
  try {
    await database?.close();
  } on Object {
    // The failure to tell is the one before, which brought us here.
  }
}
