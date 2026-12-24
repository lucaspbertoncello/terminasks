import 'package:drift/drift.dart';
import 'package:terminasks/data/database/converters/day_converter.dart';
import 'package:terminasks/data/database/converters/instant_converter.dart';

/// The copies of the database that were made, to know which went up.
@DataClassName('BackupRunRow')
class BackupRunsTable extends Table {
  @override
  String get tableName => 'backup_runs';

  @override
  bool get isStrict => true;

  /// The UUID of the copy.
  TextColumn get id => text()();

  /// The day of the copy.
  TextColumn get day => text().map(const DayConverter())();

  /// `daily` or `pre_migration`.
  TextColumn get reason => text()();

  /// The name of the file, on the disk and in the bucket.
  TextColumn get fileName => text()();

  /// When the copy was made.
  TextColumn get createdAt => text().map(const InstantConverter())();

  /// When it went up, or null while it is only on the disk.
  TextColumn get uploadedAt =>
      text().map(const InstantConverter()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (day GLOB '[0-9][0-9][0-9][0-9]-[01][0-9]-[0-3][0-9]')",
    "CHECK (created_at GLOB '????-??-??T??:??:??.???Z')",
    "CHECK (uploaded_at GLOB '????-??-??T??:??:??.???Z')",
    "CHECK (reason IN ('daily', 'pre_migration'))",
  ];
}
