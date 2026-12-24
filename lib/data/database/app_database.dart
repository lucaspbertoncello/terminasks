import 'package:drift/drift.dart';
import 'package:terminasks/data/database/converters/instant_converter.dart';
import 'package:terminasks/data/settings/settings_table.dart';

part 'app_database.g.dart';

/// The database of the app, with every table it has.
@DriftDatabase(tables: [SettingsTable])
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
