import 'package:drift/drift.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/routines/part_rows.dart';
import 'package:terminasks/data/tasks/task_rows.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// The tasks from [first] to [last], both included, in no order: the saved
/// ones, without the removed, and the days of the routines that nobody touched.
Future<List<Task>> readTasksBetween(AppDatabase database, Day first, Day last) {
  // A change between the two reads would give the tasks of before it with the
  // routines of after it. A transaction would hold it too, but it also asks to
  // write.
  return database.exclusively(() async {
    final query = database.select(database.tasksTable)
      ..where((row) => row.day.isBetweenValues(first.code, last.code));
    final rows = await query.get();
    final parts = await readParts(database, within: (first: first, last: last));
    return [
      for (final row in rows)
        if (!row.removed) taskFromRow(row),
      ...occurrencesBetween(parts, first, last, taken: _daysTakenBy(rows)),
    ];
  });
}

/// The removed ones count too: without them, the routine would bring back what
/// was deleted from its day.
Set<RoutineDay> _daysTakenBy(List<TaskRow> rows) {
  return {
    for (final row in rows)
      if (row.routineId case final routineId?)
        (routineId: routineId, day: row.day),
  };
}
