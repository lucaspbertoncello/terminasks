import 'package:drift/drift.dart';
import 'package:terminasks/data/categories/categories_table.dart';
import 'package:terminasks/data/database/converters/clock_time_converter.dart';
import 'package:terminasks/data/database/converters/day_converter.dart';
import 'package:terminasks/data/database/converters/instant_converter.dart';
import 'package:terminasks/data/notes/notes_table.dart';
import 'package:terminasks/data/routines/routines_table.dart';

/// The parts of the routines: what each asks for from one day to another.
@DataClassName('RoutineVersionRow')
@TableIndex(
  name: 'routine_versions_routine_since',
  columns: {#routineId, #sinceDay},
)
class RoutineVersionsTable extends Table {
  @override
  String get tableName => 'routine_versions';

  @override
  bool get isStrict => true;

  /// The UUID of the part.
  TextColumn get id => text()();

  /// The routine of the part, which takes its parts with it when deleted.
  TextColumn get routineId =>
      text().references(RoutinesTable, #id, onDelete: KeyAction.cascade)();

  /// The first day of the part.
  TextColumn get sinceDay => text().map(const DayConverter())();

  /// The last day of the part, or null when it has no end.
  TextColumn get untilDay => text().map(const DayConverter()).nullable()();

  /// What is to be done.
  TextColumn get title => text()();

  /// More about it, or empty.
  TextColumn get description => text()();

  /// The category, or null.
  TextColumn get categoryId => text().nullable().references(
    CategoriesTable,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// From 1, low, to 4, extreme.
  IntColumn get priority => integer()();

  /// The note, or null.
  TextColumn get noteId => text().nullable().references(
    NotesTable,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// Whether it can be done at any moment of the day.
  BoolColumn get noTime => boolean()();

  /// When it starts.
  TextColumn get startTime => text().map(const ClockTimeConverter())();

  /// When it ends.
  TextColumn get endTime => text().map(const ClockTimeConverter())();

  /// When the part was created.
  TextColumn get createdAt => text().map(const InstantConverter())();

  /// When the part was last changed.
  TextColumn get updatedAt => text().map(const InstantConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (since_day GLOB '[0-9][0-9][0-9][0-9]-[01][0-9]-[0-3][0-9]')",
    "CHECK (until_day GLOB '[0-9][0-9][0-9][0-9]-[01][0-9]-[0-3][0-9]')",
    "CHECK (start_time GLOB '[0-2][0-9]:[0-5][0-9]' "
        "AND start_time < '24:00')",
    "CHECK (end_time GLOB '[0-2][0-9]:[0-5][0-9]' AND end_time < '24:00')",
    "CHECK (created_at GLOB '????-??-??T??:??:??.???Z')",
    "CHECK (updated_at GLOB '????-??-??T??:??:??.???Z')",
    'CHECK (length(title) BETWEEN 1 AND 90 AND title = trim(title))',
    'CHECK (length(description) <= 280)',
    'CHECK (priority BETWEEN 1 AND 4)',
    'CHECK (until_day >= since_day)',
    'CHECK (start_time < end_time)',
  ];
}
