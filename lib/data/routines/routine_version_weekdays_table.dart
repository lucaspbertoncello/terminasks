import 'package:drift/drift.dart';
import 'package:terminasks/data/routines/routine_versions_table.dart';

/// The days of the week of each part of a routine, one row for each day.
@DataClassName('RoutineVersionWeekdayRow')
class RoutineVersionWeekdaysTable extends Table {
  @override
  String get tableName => 'routine_version_weekdays';

  @override
  bool get isStrict => true;

  /// The part, which takes its weekdays with it when deleted.
  TextColumn get routineVersionId => text().references(
    RoutineVersionsTable,
    #id,
    onDelete: KeyAction.cascade,
  )();

  /// From 1, Monday, to 7, Sunday.
  IntColumn get weekday => integer()();

  @override
  Set<Column<Object>> get primaryKey => {routineVersionId, weekday};

  @override
  List<String> get customConstraints => ['CHECK (weekday BETWEEN 1 AND 7)'];
}
