import 'dart:io';

import 'package:terminasks/app/startup/failure_reason.dart';
import 'package:terminasks/app/startup/lost_data.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/data/backup/backup_folder.dart';
import 'package:terminasks/data/backup/backup_swap.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/open_app_database.dart';
import 'package:terminasks/data/logs/report_error_provider.dart';
import 'package:terminasks/data/settings/settings_repository.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/saved_filter.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/saved_sound.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/views/app_view.dart';

/// Opens the database in [databaseFile], reads what was saved of how the app
/// looks, and takes what was left open to the late ones of the day that [now]
/// gives.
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
  var hasEndedSwap = false;
  try {
    final file = databaseFile();
    final copies = backups = BackupFolder(database: file);
    // Before the database: in an empty place, it would begin an empty one.
    hasEndedSwap = await finishSwap(file);
    final isLost = await hasLostData(copies, report: report);
    final database = opened = openAppDatabase(file, now: now);
    // The first query is the one that opens the file.
    final saved = await _readSaved(SettingsRepository(database, now: now));
    final today = Day.of(now());
    // Always the last step: a failure after it would lose the count, and the
    // next try would find nothing to move.
    final rollover = await _rollOver(
      TasksRepository(database, now: now),
      today,
      report,
    );
    return _readyWith(
      saved,
      database: database,
      backups: copies,
      today: today,
      rollover: rollover,
      hasLostData: isLost,
      hasEndedSwap: hasEndedSwap,
    );
  } on Object catch (error, stackTrace) {
    report(error, stackTrace);
    await _release(opened);
    return _failedBy(error, backups, hasEndedSwap: hasEndedSwap);
  }
}

/// What there is to show of data that did not open because of [error].
StartupFailed _failedBy(
  Object error,
  BackupFolder? backups, {
  required bool hasEndedSwap,
}) {
  return StartupFailed(
    backups: backups,
    reason: failureReason(error),
    hasEndedSwap: hasEndedSwap,
  );
}

/// How the app looked when it was last used.
typedef _Saved = ({
  Tone tone,
  String? unknownTone,
  AppFont font,
  String? unknownFont,
  BoardFilter filter,
  AppView view,
  AgendaSize agendaSize,
  HeatChoice heatChoice,
  bool isSoundOn,
});

/// How many tasks went to the late ones, or why none did.
typedef _Rollover = ({int movedCount, WriteFailure? failure});

/// Puts together what the app opens with.
StartupReady _readyWith(
  _Saved saved, {
  required AppDatabase database,
  required BackupFolder backups,
  required Day today,
  required _Rollover rollover,
  required bool hasLostData,
  required bool hasEndedSwap,
}) {
  return StartupReady(
    database: database,
    backups: backups,
    tone: saved.tone,
    unknownTone: saved.unknownTone,
    font: saved.font,
    unknownFont: saved.unknownFont,
    filter: saved.filter,
    view: saved.view,
    agendaSize: saved.agendaSize,
    heatChoice: saved.heatChoice,
    isSoundOn: saved.isSoundOn,
    today: today,
    movedCount: rollover.movedCount,
    rolloverFailure: rollover.failure,
    hasLostData: hasLostData,
    hasEndedSwap: hasEndedSwap,
  );
}

/// Reads how the app looked when it was last used. What was never saved, or
/// cannot be read, is the default.
Future<_Saved> _readSaved(SettingsRepository settings) async {
  final (:tone, unknown: unknownTone) = toneFromSaved(
    await settings.read(SettingKey.mode),
  );
  final (:font, unknown: unknownFont) = fontFromSaved(
    await settings.read(SettingKey.font),
  );
  return (
    tone: tone,
    unknownTone: unknownTone,
    font: font,
    unknownFont: unknownFont,
    filter: filterFromSaved(await settings.read(SettingKey.boardFilter)),
    view: appViewFromSaved(await settings.read(SettingKey.view)),
    agendaSize: AgendaSize.fromSaved(
      hourHeight: await settings.read(SettingKey.agendaRowHeight),
      dayWidths: await settings.read(SettingKey.agendaDayWidth),
    ),
    heatChoice: HeatChoice.fromSaved(
      measure: await settings.read(SettingKey.heatMeasure),
      unit: await settings.read(SettingKey.heatUnit),
      categories: await settings.read(SettingKey.heatCategories),
    ),
    isSoundOn: soundFromSaved(await settings.read(SettingKey.sound)),
  );
}

/// Takes to [today] what was left open before it, or tells why nothing moved:
/// the app opens all the same.
Future<_Rollover> _rollOver(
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
