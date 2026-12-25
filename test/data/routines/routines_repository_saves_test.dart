import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/routines/part_rows.dart';
import 'package:terminasks/data/routines/routines_repository.dart';
import 'package:terminasks/data/tasks/task_rows.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';

import '../../support/database/sample_rows.dart';
import '../../support/oracle/oracle_saves.dart';

void main() {
  late AppDatabase database;
  late RoutinesRepository routines;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    routines = RoutinesRepository(database, now: () => savedMoment);
    await insertRow(database, 'categories', {...categoryRow, 'id': 'c1'});
  });
  tearDown(() => database.close());

  Future<void> fill(OracleStore store) async {
    for (final id in {for (final part in store.parts) part.routineId}) {
      await routines.apply(
        RoutineChange(
          routineId: id,
          parts: [
            for (final part in store.parts)
              if (part.routineId == id) part,
          ],
        ),
      );
    }
    for (final (:task, :isRemoved) in store.tasks) {
      final row = newTaskRow(task, createdAt: savedMoment);
      await database
          .into(database.tasksTable)
          .insert(row.copyWith(removed: Value(isRemoved)));
    }
  }

  Future<List<OracleSavedTask>> savedTasks() async {
    final rows = await database.select(database.tasksTable).get();
    return [
      for (final row in rows) (task: taskFromRow(row), isRemoved: row.removed),
    ];
  }

  for (final action in [
    OracleSaveAction.create,
    OracleSaveAction.all,
    OracleSaveAction.stop,
    OracleSaveAction.repeat,
  ]) {
    group(action.name, () {
      for (final save in oracleSaves(action)) {
        test(save.name, () async {
          await fill(save.before);
          expect(await readParts(database), save.before.parts);
          expect(await savedTasks(), unorderedEquals(save.before.tasks));
          final decided = decideOracleSave(save);
          if (decided == null) {
            fail('Nothing was decided');
          }

          await routines.apply(decided.change);

          expect(await readParts(database), save.after.parts);
          expect(await savedTasks(), unorderedEquals(save.after.tasks));
        });
      }
    });
  }
}
