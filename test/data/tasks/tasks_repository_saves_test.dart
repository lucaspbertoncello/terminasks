import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/routines/part_rows.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/tasks/edit_task.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../../support/database/oracle_store_rows.dart';
import '../../support/database/sample_rows.dart';
import '../../support/oracle/oracle_saves.dart';

/// The task open in the form of [save].
Task _openOf(OracleSave save) {
  return save.open ?? (throw StateError('No task is open'));
}

void main() {
  late AppDatabase database;
  late TasksRepository tasks;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    tasks = TasksRepository(database, now: () => savedMoment);
    await insertRow(database, 'categories', {...categoryRow, 'id': 'c1'});
  });

  Future<void> expectSaved(OracleStore store) async {
    expect(await readParts(database), store.parts);
    expect(await oracleTasksOf(database), unorderedEquals(store.tasks));
  }

  group('saving a single day of a routine leaves what today app does:', () {
    for (final save in oracleSaves(OracleSaveAction.onlyThisDay)) {
      test(save.name, () async {
        await saveOracleStore(database, save.before);
        final open = _openOf(save);
        expect(await tasks.find(open.id), open);
        final edited = editTask(open, save.draft, today: save.today);

        await tasks.save(edited ?? (throw StateError('Nothing was edited')));

        await expectSaved(save.after);
      });
    }
  });

  group('deleting a single day of a routine leaves what today app does:', () {
    for (final save in oracleSaves(OracleSaveAction.onlyThisDayOut)) {
      test(save.name, () async {
        await saveOracleStore(database, save.before);

        await tasks.delete(_openOf(save).id);

        await expectSaved(save.after);
      });
    }
  });
}
