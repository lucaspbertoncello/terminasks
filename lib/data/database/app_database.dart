import 'package:drift/drift.dart';
import 'package:terminasks/data/categories/categories_table.dart';
import 'package:terminasks/data/categories/category_rows.dart';
import 'package:terminasks/data/database/converters/clock_time_converter.dart';
import 'package:terminasks/data/database/converters/day_converter.dart';
import 'package:terminasks/data/database/converters/instant_converter.dart';
import 'package:terminasks/data/database/newer_database_exception.dart';
import 'package:terminasks/data/notes/note_folders_table.dart';
import 'package:terminasks/data/notes/notes_table.dart';
import 'package:terminasks/data/routines/routine_version_weekdays_table.dart';
import 'package:terminasks/data/routines/routine_versions_table.dart';
import 'package:terminasks/data/routines/routines_table.dart';
import 'package:terminasks/data/settings/settings_table.dart';
import 'package:terminasks/data/shared/new_id/new_id.dart';
import 'package:terminasks/data/tasks/tasks_table.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/starting_categories.dart';

part 'app_database.g.dart';

/// The database of the app, with every table it has.
@DriftDatabase(
  tables: [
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
  ///
  /// `now` gives the moment at which a new one gets its first rows.
  AppDatabase(super.executor, {this._now = DateTime.now});

  final DateTime Function() _now;

  /// The version of the format of the data, which each file has written in it.
  // Of the class: drift_dev does not read a loose constant.
  static const int version = 1;

  @override
  int get schemaVersion => version;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => transaction(() async {
      await migrator.createAll();
      await _addStartingCategories();
      // Drift saves the version only after all this. If the app died before it,
      // the next time would try to create the same tables, and never open.
      await customStatement('PRAGMA user_version = $schemaVersion');
    }),
    // It also runs when the file is of a version after this one, and before
    // anything is written in it.
    onUpgrade: (_, from, to) async => throw from > to
        ? const NewerDatabaseException()
        : StateError('Nothing takes the data from version $from to $to.'),
    // SQLite only checks the foreign keys of a connection that asks for it.
    beforeOpen: (details) => customStatement('PRAGMA foreign_keys = ON'),
  );

  Future<void> _addStartingCategories() async {
    final createdAt = _now();
    for (final (index, (:name, :color)) in startingCategories.indexed) {
      final category = Category(id: newId(), name: name, color: color);
      await into(
        categoriesTable,
      ).insert(newCategoryRow(category, position: index, createdAt: createdAt));
    }
  }
}
