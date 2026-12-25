import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/tasks/task.dart';

import 'oracle_file.dart';
import 'oracle_routines.dart';
import 'oracle_tasks.dart';

/// The entries of the list [name] of `agenda_rules.json`.
List<Map<String, Object?>> oracleAgenda(String name) {
  final rules = readOracleFile('agenda_rules.json') as Map<String, Object?>;
  return oracleEntries(rules[name]);
}

/// The tasks that [week], a week of `agenda_rules.json`, gives to the agenda:
/// the saved ones that were not removed, and then the occurrences of its parts
/// on the days that no saved one takes.
List<Task> oracleWeekTasks(Map<String, Object?> week) {
  final rows = oracleEntries(week['tasks']);
  final monday = oracleDay(week['openDay']).weekStart;
  final occurrences = occurrencesBetween(
    oracleEntries(week['parts']).map(oraclePart),
    monday,
    monday.addDays(DateTime.daysPerWeek - 1),
    taken: {
      for (final task in rows.map(oracleTask))
        if (task.routineId case final routineId?)
          (routineId: routineId, day: task.day),
    },
  );
  return [
    for (final row in rows)
      if (row['removed'] != true) oracleTask(row),
    ...occurrences,
  ];
}
