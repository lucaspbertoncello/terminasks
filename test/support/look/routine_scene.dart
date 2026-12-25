import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../oracle/oracle_categories.dart';
import '../oracle/oracle_file.dart';
import '../oracle/oracle_routines.dart';
import '../oracle/oracle_tasks.dart';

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
  final tasks = oracleEntries(file['tasks']);
  return (
    now: DateTime.parse(file['now'] as String),
    categories: oracleCategories(file['categories']),
    parts: oracleEntries(file['parts']).map(oraclePart).toList(),
    tasks: tasks.map(oracleTask).toList(),
    removed: {
      for (final task in tasks)
        if (task['removed'] as bool) task['id'] as String,
    },
  );
}
