import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/app/startup/load_startup.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/open_app_database.dart';
import 'package:terminasks/data/settings/settings_repository.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../fakes/recorded_errors.dart';
import '../oracle/measured_moment.dart';

/// The file of the database that the app opens, in a folder of its own.
///
/// What a test opens is closed, and the folder deleted, when the test ends. The
/// clock stands at [measuredMoment].
final class StartupFile {
  /// Creates the folder. The file is created by the first who opens it.
  StartupFile() {
    final folder = Directory.systemTemp.createTempSync('terminasks-startup-');
    addTearDown(() => folder.deleteSync(recursive: true));
    file = File('${folder.path}/terminasks.sqlite');
  }

  /// Where the database is.
  late final File file;

  /// What the openings reported.
  final RecordedErrors errors = RecordedErrors();

  /// Opens the file as the app does, at [now] when it is given.
  Future<StartupResult> load({DateTime? now}) {
    final moment = now ?? measuredMoment;
    return loadStartup(
      databaseFile: () => file,
      now: () => moment,
      report: errors.report,
    );
  }

  /// Opens a file that has to open.
  Future<StartupReady> loadReady({DateTime? now}) async {
    final ready = await load(now: now) as StartupReady;
    addTearDown(ready.database.close);
    return ready;
  }

  /// Saves [tasks] in the closed file.
  Future<void> addTasks(Iterable<Task> tasks) {
    return _change((database) async {
      final repository = TasksRepository(database, now: () => measuredMoment);
      for (final task in tasks) {
        await repository.add(task);
      }
    });
  }

  /// Saves [value] under [key] in the closed file.
  Future<void> saveSetting(SettingKey key, String value) {
    return _change(
      (database) => SettingsRepository(
        database,
        now: () => measuredMoment,
      ).write(key, value),
    );
  }

  /// Takes the file as another program would, with [statements].
  Database holdWith(List<String> statements) {
    final other = sqlite3.open(file.path);
    addTearDown(other.close);
    statements.forEach(other.execute);
    return other;
  }

  Future<void> _change(
    Future<void> Function(AppDatabase database) change,
  ) async {
    final database = openAppDatabase(file, now: () => measuredMoment);
    try {
      await change(database);
    } finally {
      await database.close();
    }
  }
}
