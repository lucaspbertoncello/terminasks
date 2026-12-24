import 'dart:io';

import 'package:terminasks/app/startup/failure_reason.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/open_app_database.dart';
import 'package:terminasks/data/settings/settings_repository.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/settings/tone.dart';

/// Opens the database in [databaseFile] and reads the saved tone.
///
/// Never throws: any error at all becomes a [StartupFailed]. Without a window
/// to show it, the app would be alive and look dead.
Future<StartupResult> loadStartup({
  required File Function() databaseFile,
  required DateTime Function() now,
}) async {
  String? location;
  AppDatabase? opened;
  try {
    final file = databaseFile();
    location = file.path;
    final database = opened = openAppDatabase(file);
    final settings = SettingsRepository(database, now: now);
    // The first query is the one that opens the file.
    final saved = toneFromSaved(await settings.read(SettingKey.mode));
    return StartupReady(
      database: database,
      tone: saved.tone,
      unknownTone: saved.unknown,
    );
  } on Object catch (error) {
    await _release(opened);
    return StartupFailed(location: location, reason: failureReason(error));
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
