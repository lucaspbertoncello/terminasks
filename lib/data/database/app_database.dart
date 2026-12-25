import 'package:drift/drift.dart';
import 'package:terminasks/data/backup/backup_runs_table.dart';
import 'package:terminasks/data/categories/categories_table.dart';
import 'package:terminasks/data/database/converters/clock_time_converter.dart';
import 'package:terminasks/data/database/converters/day_converter.dart';
import 'package:terminasks/data/database/converters/instant_converter.dart';
import 'package:terminasks/data/notes/note_folders_table.dart';
import 'package:terminasks/data/notes/notes_table.dart';
import 'package:terminasks/data/routines/routine_version_weekdays_table.dart';
import 'package:terminasks/data/routines/routine_versions_table.dart';
import 'package:terminasks/data/routines/routines_table.dart';
import 'package:terminasks/data/settings/settings_table.dart';
import 'package:terminasks/data/tasks/tasks_table.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';

part 'app_database.g.dart';

/// The database of the app, with every table it has.
@DriftDatabase(
  tables: [
    BackupRunsTable,
    CategoriesTable,
    NoteFoldersTable,
    NotesTable,
    RoutineVersionWeekdaysTable,
    RoutineVersionsTable,
    RoutinesTable,
    SettingsTable,
    TasksTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Creates the database over an executor, which says where the data is.
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // SQLite only checks the foreign keys of a connection that asks for it.
    beforeOpen: (details) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
