import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../oracle/oracle_categories.dart';
import '../oracle/oracle_file.dart';
import '../oracle/oracle_routines.dart';
import '../oracle/oracle_tasks.dart';
import '../routines/days_taken.dart';

/// The week with routines that today's app was showing when it was measured:
/// the [tasks] are the saved ones, and [removed] are the ids, among them, of
/// the ones that were deleted from their day.
typedef RoutineScene = ({
  DateTime now,
  List<Category> categories,
  List<RoutinePart> parts,
  List<Task> tasks,
  Set<String> removed,
});

/// Reads the scene of `routine_look.json`.
RoutineScene routineScene() {
  final file = readOracleFile('routine_look.json') as Map<String, Object?>;
  return sceneOf(file, week: file);
}

/// The scene at the moment of [file], an oracle file of a screen, with the
/// parts and the tasks of [week].
RoutineScene sceneOf(
  Map<String, Object?> file, {
  required Map<String, Object?> week,
}) {
  final tasks = oracleEntries(week['tasks']);
  return (
    now: DateTime.parse(file['now'] as String),
    categories: oracleCategories(file['categories']),
    parts: oracleEntries(week['parts']).map(oraclePart).toList(),
    tasks: tasks.map(oracleTask).toList(),
    removed: {
      for (final task in tasks)
        if (task['removed'] == true) task['id'] as String,
    },
  );
}

/// The tasks of [scene] that the week of [openDay] shows: the saved ones that
/// were not removed, of any week, and the days of the routines of that week
/// that nobody touched.
List<Task> tasksOfScene(RoutineScene scene, Day openDay) {
  final monday = openDay.weekStart;
  return [
    for (final task in scene.tasks)
      if (!scene.removed.contains(task.id)) task,
    ...occurrencesBetween(
      scene.parts,
      monday,
      monday.addDays(DateTime.daysPerWeek - 1),
      taken: daysTakenBy(scene.tasks),
    ),
  ];
}
