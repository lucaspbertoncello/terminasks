import 'package:drift/drift.dart';
import 'package:terminasks/data/categories/categories_table.dart';
import 'package:terminasks/data/database/converters/clock_time_converter.dart';
import 'package:terminasks/data/database/converters/day_converter.dart';
import 'package:terminasks/data/database/converters/instant_converter.dart';
import 'package:terminasks/data/notes/notes_table.dart';
import 'package:terminasks/data/routines/routines_table.dart';

/// The tasks, common ones and the saved occurrences of routines.
@DataClassName('TaskRow')
@TableIndex(name: 'tasks_day', columns: {#day})
@TableIndex(name: 'tasks_status_day', columns: {#status, #day})
@TableIndex(
  name: 'tasks_routine_day',
  columns: {#routineId, #day},
  unique: true,
)
@TableIndex(name: 'tasks_category', columns: {#categoryId})
@TableIndex(name: 'tasks_note', columns: {#noteId})
class TasksTable extends Table {
  @override
  String get tableName => 'tasks';

  @override
  bool get isStrict => true;

  /// The UUID of the task or, when it was born on a day of a routine,
  /// `<routine>@<day>`.
  TextColumn get id => text()();

  /// What is to be done.
  TextColumn get title => text()();

  /// More about it, or empty.
  TextColumn get description => text()();

  /// The board the task is on.
  TextColumn get day => text().map(const DayConverter())();

  /// The day of the deadline, which does not move when the task is late.
  TextColumn get dueDay => text().map(const DayConverter())();

  /// Whether it can be done at any moment of the day.
  BoolColumn get noTime => boolean()();

  /// When it starts on [dueDay], or null.
  TextColumn get startTime =>
      text().map(const ClockTimeConverter()).nullable()();

  /// The time of the deadline.
  TextColumn get endTime => text().map(const ClockTimeConverter())();

  /// `todo`, `doing`, `done` or `late`.
  TextColumn get status => text()();

  /// From 1, low, to 4, extreme.
  IntColumn get priority => integer()();

  /// The order inside the column, with room to put a card between two.
  RealColumn get position => real()();

  /// The category, or null.
  TextColumn get categoryId => text().nullable().references(
    CategoriesTable,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// The note, or null.
  TextColumn get noteId => text().nullable().references(
    NotesTable,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// The day the delay started, or null.
  TextColumn get lateFromDay => text().map(const DayConverter()).nullable()();

  /// The day it was done, only on a done task.
  TextColumn get doneOnDay => text().map(const DayConverter()).nullable()();

  /// The routine the task came from, or null on a common task.
  TextColumn get routineId => text().nullable().references(
    RoutinesTable,
    #id,
    onDelete: KeyAction.restrict,
  )();

  /// Whether this occurrence of a routine was deleted: the row stays, so that
  /// the routine does not bring it back.
  BoolColumn get removed => boolean()();

  /// When the task was created.
  TextColumn get createdAt => text().map(const InstantConverter())();

  /// When the task was last changed.
  TextColumn get updatedAt => text().map(const InstantConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (day GLOB '[0-9][0-9][0-9][0-9]-[01][0-9]-[0-3][0-9]')",
    "CHECK (due_day GLOB '[0-9][0-9][0-9][0-9]-[01][0-9]-[0-3][0-9]')",
    'CHECK (late_from_day GLOB '
        "'[0-9][0-9][0-9][0-9]-[01][0-9]-[0-3][0-9]')",
    'CHECK (done_on_day GLOB '
        "'[0-9][0-9][0-9][0-9]-[01][0-9]-[0-3][0-9]')",
    "CHECK (start_time GLOB '[0-2][0-9]:[0-5][0-9]' "
        "AND start_time < '24:00')",
    "CHECK (end_time GLOB '[0-2][0-9]:[0-5][0-9]' AND end_time < '24:00')",
    "CHECK (created_at GLOB '????-??-??T??:??:??.???Z')",
    "CHECK (updated_at GLOB '????-??-??T??:??:??.???Z')",
    'CHECK (length(title) BETWEEN 1 AND 90 AND title = trim(title))',
    'CHECK (length(description) <= 280)',
    'CHECK (priority BETWEEN 1 AND 4)',
    "CHECK (status IN ('todo', 'doing', 'done', 'late'))",
    "CHECK (done_on_day IS NULL OR status = 'done')",
    'CHECK (removed = 0 OR routine_id IS NOT NULL)',
  ];
}
