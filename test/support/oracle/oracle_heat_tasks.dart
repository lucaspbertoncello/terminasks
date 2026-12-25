import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../routines/days_taken.dart';
import 'oracle_heatmap.dart';
import 'oracle_routines.dart';
import 'oracle_tasks.dart';

/// What the database holds in the heatmap cases, in the form that
/// `boardContainer` takes: [removed] are among [tasks], and no day of a routine
/// that the app works out is in them.
typedef HeatStore = ({
  List<Task> tasks,
  Set<String> removed,
  List<RoutinePart> parts,
});

/// What today's app had saved when the heatmap cases were recorded.
HeatStore oracleHeatStore() {
  final rows = [..._yearRows(), ...oracleHeat('tasks')];
  return (
    tasks: rows.map(oracleTask).toList(),
    removed: {
      for (final row in rows)
        if (row['removed'] == true) row['id'] as String,
    },
    parts: oracleHeat('parts').map(oraclePart).toList(),
  );
}

/// The tasks that the heatmap cases are about: the saved ones that were not
/// removed, and then the days of the routines from 2025 to 24/12/2026 that no
/// saved one takes, not even a removed one.
List<Task> oracleHeatTasks() {
  final store = oracleHeatStore();
  return [
    for (final task in store.tasks)
      if (!store.removed.contains(task.id)) task,
    ...occurrencesBetween(
      store.parts,
      Day(2025, 1, 1),
      Day(2026, 12, 24),
      taken: daysTakenBy(store.tasks),
    ),
  ];
}

// The list `year` has one short row for each task, with the names of the fields
// apart. The rest is filled as the generator of the file did it.
List<Map<String, Object?>> _yearRows() {
  final fields = (oracleHeatValue('yearFields') as List<Object?>)
      .cast<String>();
  return [
    for (final row in oracleHeatRows('year'))
      _whole(Map.fromIterables(fields, row)),
  ];
}

Map<String, Object?> _whole(Map<String, Object?> task) {
  final isDone = task['status'] == TaskStatus.done.code;
  return {
    ...task,
    'description': '',
    'dueDay': task['day'],
    'hasNoTime': task['startTime'] == '08:00' && task['endTime'] == '23:59',
    'lateFromDay': null,
    'doneOnDay': isDone ? task['day'] : null,
  };
}
