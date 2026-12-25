import 'package:drift/drift.dart' show Value;
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/tasks/task_rows.dart';

import '../oracle/oracle_saves.dart';
import 'sample_rows.dart';
import 'save_parts.dart';

/// Saves the parts and the tasks of [store], at [savedMoment].
Future<void> saveOracleStore(AppDatabase database, OracleStore store) async {
  await saveParts(database, store.parts, now: () => savedMoment);
  for (final (:task, :isRemoved) in store.tasks) {
    final row = newTaskRow(task, createdAt: savedMoment);
    await database
        .into(database.tasksTable)
        .insert(row.copyWith(removed: Value(isRemoved)));
  }
}

/// Every task saved in [database], the removed ones too, in no order.
Future<List<OracleSavedTask>> oracleTasksOf(AppDatabase database) async {
  final rows = await database.select(database.tasksTable).get();
  return [
    for (final row in rows) (task: taskFromRow(row), isRemoved: row.removed),
  ];
}
