import 'package:drift/drift.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/routine_content.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';

/// The saved parts, of the oldest routine first and then by the day each one
/// starts.
///
/// With [routineId], only the ones of that routine; with [within], only the
/// ones that have some day of that stretch, both ends included.
Future<List<RoutinePart>> readParts(
  AppDatabase database, {
  String? routineId,
  ({Day first, Day last})? within,
}) async {
  final query = _selectParts(database, routineId: routineId, within: within);
  return _partsFromRows(database, await query.get());
}

/// Every saved part, in the order of [readParts], now and after each change.
Stream<List<RoutinePart>> watchEveryPart(AppDatabase database) {
  return _selectParts(database)
      .watch()
      .map((rows) => _partsFromRows(database, rows));
}

/// The columns that [part] knows, and when it changed.
///
/// The others, as the note, are left out: an update does not touch them. The
/// weekdays are in [weekdayRows].
RoutineVersionsTableCompanion changedPartRow(
  RoutinePart part, {
  required DateTime updatedAt,
}) {
  final content = part.content;
  return RoutineVersionsTableCompanion(
    id: Value(part.id),
    routineId: Value(part.routineId),
    sinceDay: Value(part.sinceDay),
    untilDay: Value(part.untilDay),
    title: Value(content.title),
    description: Value(content.description),
    categoryId: Value(content.categoryId),
    priority: Value(content.priority.level),
    noTime: Value(content.hasNoTime),
    startTime: Value(content.startTime),
    endTime: Value(content.endTime),
    updatedAt: Value(updatedAt),
  );
}

/// The whole row of a new [part], with no note.
RoutineVersionsTableCompanion newPartRow(
  RoutinePart part, {
  required DateTime createdAt,
}) {
  return changedPartRow(
    part,
    updatedAt: createdAt,
  ).copyWith(createdAt: Value(createdAt));
}

/// One row for each day of the week of [part].
List<RoutineVersionWeekdayRow> weekdayRows(RoutinePart part) {
  return [
    for (final weekday in part.content.weekdays.inOrder)
      RoutineVersionWeekdayRow(routineVersionId: part.id, weekday: weekday),
  ];
}

/// One row for each weekday of each part.
///
/// It is a single `SELECT`: with two, a change between them would leave a part
/// with no weekday.
Selectable<TypedResult> _selectParts(
  AppDatabase database, {
  String? routineId,
  ({Day first, Day last})? within,
}) {
  final routines = database.routinesTable;
  final parts = database.routineVersionsTable;
  final weekdays = database.routineVersionWeekdaysTable;
  final query =
      database.select(parts).join([
        innerJoin(
          routines,
          routines.id.equalsExp(parts.routineId),
          useColumns: false,
        ),
        innerJoin(weekdays, weekdays.routineVersionId.equalsExp(parts.id)),
      ])..orderBy([
        OrderingTerm(expression: routines.createdAt),
        OrderingTerm(expression: routines.id),
        OrderingTerm(expression: parts.sinceDay),
      ]);
  if (routineId != null) {
    query.where(parts.routineId.equals(routineId));
  }
  if (within != null) {
    query.where(
      parts.sinceDay.isSmallerOrEqualValue(within.last.code) &
          (parts.untilDay.isNull() |
              parts.untilDay.isBiggerOrEqualValue(within.first.code)),
    );
  }
  return query;
}

List<RoutinePart> _partsFromRows(AppDatabase database, List<TypedResult> rows) {
  // It keeps the order in which the parts came.
  final weekdaysOf = <RoutineVersionRow, List<int>>{};
  for (final row in rows) {
    final part = row.readTable(database.routineVersionsTable);
    final day = row.readTable(database.routineVersionWeekdaysTable);
    weekdaysOf.putIfAbsent(part, () => []).add(day.weekday);
  }
  return [
    for (final MapEntry(key: row, value: days) in weekdaysOf.entries)
      _partFromRow(row, Weekdays(days)),
  ];
}

RoutinePart _partFromRow(RoutineVersionRow row, Weekdays weekdays) {
  return RoutinePart(
    id: row.id,
    routineId: row.routineId,
    sinceDay: row.sinceDay,
    untilDay: row.untilDay,
    content: RoutineContent(
      title: row.title,
      description: row.description,
      categoryId: row.categoryId,
      priority: TaskPriority.values.singleWhere(
        (priority) => priority.level == row.priority,
      ),
      startTime: row.startTime,
      endTime: row.endTime,
      hasNoTime: row.noTime,
      weekdays: weekdays,
    ),
  );
}
