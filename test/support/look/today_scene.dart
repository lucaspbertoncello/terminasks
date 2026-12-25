import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../oracle/oracle_categories.dart';
import '../oracle/oracle_file.dart';
import '../oracle/oracle_tasks.dart';

/// What today's app was showing when it was measured. The [crowd] is there only
/// in the state `boardFull`, with the other tasks.
typedef TodayScene = ({
  DateTime now,
  List<Category> categories,
  List<Task> tasks,
  List<Task> crowd,
});

/// Reads the scene of `board_look.json`.
TodayScene todayScene() {
  final file = readOracleFile('board_look.json') as Map<String, Object?>;
  return (
    now: DateTime.parse(file['now'] as String),
    categories: oracleCategories(file['categories']),
    tasks: oracleEntries(file['tasks']).map(oracleTask).toList(),
    crowd: oracleEntries(file['crowd']).map(oracleTask).toList(),
  );
}
