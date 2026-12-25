import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../../support/database/sample_rows.dart';
import '../../support/database/table_rules.dart';

void main() {
  late AppDatabase database;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    await insertRows(database, {
      'categories': categoryRow,
      'note_folders': noteFolderRow,
      'notes': noteRow,
      'routines': routineRow,
    });
  });
  tearDown(() => database.close());

  Future<void> insert([SampleRow changes = const {}]) {
    return insertRow(database, 'tasks', {...taskRow, ...changes});
  }

  test('takes a task', () async {
    await insert();

    expect(
      await database.select(database.tasksTable).getSingle(),
      TaskRow(
        id: 'task-1',
        title: 'buy seeds',
        description: 'basil and mint',
        day: Day(2026, 12, 24),
        dueDay: Day(2026, 12, 26),
        noTime: false,
        startTime: ClockTime(9, 0),
        endTime: ClockTime(10, 0),
        status: 'todo',
        priority: 2,
        position: 1.5,
        categoryId: 'category-1',
        noteId: 'note-1',
        lateFromDay: Day(2026, 12, 23),
        removed: false,
        createdAt: savedMoment,
        updatedAt: savedMoment,
      ),
    );
  });

  testDayColumns(insert, ['day', 'due_day', 'late_from_day', 'done_on_day']);
  testTimeColumns(insert, ['start_time', 'end_time']);
  testInstantColumns(insert, ['created_at', 'updated_at']);
  testEmptyColumns(
    insert,
    table: 'tasks',
    row: taskRow,
    optional: {
      'start_time',
      'category_id',
      'note_id',
      'late_from_day',
      'done_on_day',
      'routine_id',
    },
  );
  testContentRules(insert);

  for (final status in ['todo', 'doing', 'done', 'late']) {
    test('takes the status $status', () async {
      await expectLater(insert({'status': status}), completes);
    });
  }

  test('refuses a status out of the four', () async {
    await expectLater(
      insert({'status': 'paused'}),
      refusedByCheck("status IN ('todo', 'doing', 'done', 'late')"),
    );
  });

  test('takes the day of completion of a done task', () async {
    await insert({'status': 'done', 'done_on_day': '2026-12-25'});

    final row = await database.select(database.tasksTable).getSingle();
    expect(row.doneOnDay, Day(2026, 12, 25));
  });

  test('refuses a day of completion on a task that is not done', () async {
    await expectLater(
      insert({'done_on_day': '2026-12-25'}),
      refusedByCheck("done_on_day IS NULL OR status = 'done'"),
    );
  });

  test('takes the removed occurrence of a routine', () async {
    await expectLater(
      insert({'routine_id': 'routine-1', 'removed': 1}),
      completes,
    );
  });

  test('refuses a common task marked as removed', () async {
    await expectLater(
      insert({'removed': 1}),
      refusedByCheck('removed = 0 OR routine_id IS NOT NULL'),
    );
  });

  for (final column in ['no_time', 'removed']) {
    test('refuses a $column that is not 0 or 1', () async {
      await expectLater(
        insert({'routine_id': 'routine-1', column: 2}),
        // The check that drift writes for a boolean goes by the column name.
        refusedByCheck(column),
      );
    });
  }

  for (final column in ['category_id', 'note_id', 'routine_id']) {
    test('refuses a $column that does not exist', () async {
      await expectLater(
        insert({column: 'missing'}),
        refusedWith(foreignKeyFailed),
      );
    });
  }

  final optionalTargets = {'categories': 'category_id', 'notes': 'note_id'};
  for (final MapEntry(key: target, value: column) in optionalTargets.entries) {
    test('loses its $column when the row in $target is deleted', () async {
      await insert();

      await database.customStatement('DELETE FROM $target');

      final rows = await rowsOf(database, 'tasks');
      expect(rows.single[column], isNull);
    });
  }

  test('keeps its routine from being deleted', () async {
    await insert({'routine_id': 'routine-1'});

    await expectLater(
      database.customStatement('DELETE FROM routines'),
      refusedWith(foreignKeyFailed),
    );
    expect(await rowsOf(database, 'routines'), hasLength(1));
  });

  test('refuses a routine twice on the same day', () async {
    await insert({'routine_id': 'routine-1'});

    await expectLater(
      insert({'id': 'task-2', 'routine_id': 'routine-1'}),
      refusedWith('UNIQUE constraint failed: tasks.routine_id, tasks.day'),
    );
  });

  test('takes a routine on two days', () async {
    await insert({'routine_id': 'routine-1'});

    await expectLater(
      insert({'id': 'task-2', 'routine_id': 'routine-1', 'day': '2026-12-25'}),
      completes,
    );
  });

  test('takes two common tasks on the same day', () async {
    await insert();

    await expectLater(insert({'id': 'task-2'}), completes);
  });

  test('refuses the same id twice', () async {
    await insert();

    await expectLater(
      insert(),
      refusedWith('UNIQUE constraint failed: tasks.id'),
    );
  });
}
