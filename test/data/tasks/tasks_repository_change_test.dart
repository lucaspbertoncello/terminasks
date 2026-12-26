import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../../support/database/sample_rows.dart';
import '../../support/tasks/sample_task.dart';

/// [taskRow] as an occurrence that was deleted from its day.
final SampleRow _removedRow = {
  ...taskRow,
  'routine_id': 'routine-1',
  'removed': 1,
};

void main() {
  late AppDatabase database;
  late DateTime now;
  late TasksRepository tasks;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    now = savedMoment;
    tasks = TasksRepository(database, now: () => now);
    await insertRows(database, {
      'categories': categoryRow,
      'note_folders': noteFolderRow,
      'notes': noteRow,
      'routines': routineRow,
    });
  });
  tearDown(() => database.close());

  Future<Task> taskOf(String id) async {
    final task = await tasks.find(id);
    return task ?? (throw StateError('There is no $id'));
  }

  test('saves only what the task knows, and the moment', () async {
    final task = sampleTask().copyWith(noteId: () => 'note-1');
    await tasks.add(task);
    final before = await rowOf(database, 'tasks', 't1');
    expect(before['note_id'], 'note-1');
    now = DateTime.utc(2026, 12, 24, 17, 40);

    await tasks.save(task.copyWith(title: 'Podar'));

    expect(await rowsOf(database, 'tasks'), [
      {...before, 'title': 'Podar', 'updated_at': '2026-12-24T17:40:00.000Z'},
    ]);
  });

  test('empties the optional fields', () async {
    await insertRow(database, 'tasks', taskRow);
    final emptied = (await taskOf('task-1')).copyWith(
      startTime: () => null,
      categoryId: () => null,
      noteId: () => null,
      lateFromDay: () => null,
    );

    await tasks.save(emptied);

    expect(await taskOf('task-1'), emptied);
  });

  test('saving a task that is gone writes nothing', () async {
    await tasks.add(sampleTask());
    await tasks.delete('t1');

    await tasks.save(sampleTask());

    expect(await rowsOf(database, 'tasks'), isEmpty);
  });

  test('saving or deleting what was removed leaves its row', () async {
    await insertRow(database, 'tasks', _removedRow);

    await tasks.save(sampleTask(id: 'task-1'));
    await tasks.delete('task-1');

    expect(await rowsOf(database, 'tasks'), [_removedRow]);
  });

  test('saving or deleting one leaves the other as it was', () async {
    await tasks.add(sampleTask());
    await tasks.add(sampleTask(id: 't2'));
    final other = (await rowsOf(database, 'tasks')).last;
    expect(other['id'], 't2');
    now = DateTime.utc(2026, 12, 24, 17, 40);

    await tasks.save(sampleTask().copyWith(title: 'Podar'));
    expect((await rowsOf(database, 'tasks')).last, other);

    await tasks.delete('t1');
    expect(await rowsOf(database, 'tasks'), [other]);
  });

  test('of two saves in a row, the second one stays', () async {
    await tasks.add(sampleTask());

    await Future.wait([
      tasks.save(sampleTask().copyWith(title: 'first')),
      tasks.save(sampleTask().copyWith(title: 'second')),
    ]);

    expect((await taskOf('t1')).title, 'second');
  });
}
