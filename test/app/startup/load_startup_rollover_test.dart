import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/database/refused_writes.dart';
import '../../support/database/sample_rows.dart';
import '../../support/database/startup_file.dart';
import '../../support/oracle/measured_moment.dart';
import '../../support/tasks/sample_task.dart';

final Day _today = Day(2026, 12, 24);
final Day _yesterday = Day(2026, 12, 23);

/// Three tasks left open yesterday.
final List<Task> _left = [
  for (var index = 0; index < 3; index++)
    sampleTask(id: 'left $index').copyWith(day: _yesterday, dueDay: _yesterday),
];

void main() {
  late StartupFile file;

  setUp(() => file = StartupFile());

  Future<List<Task>> tasksOf(Day day, AppDatabase database) {
    return TasksRepository(database, now: () => measuredMoment).ofDay(day);
  }

  test('what was left open yesterday goes to the late ones of today', () async {
    await file.addTasks(_left);

    final first = await file.loadReady();
    expect(first.movedCount, 3);
    expect(first.rolloverFailure, isNull);
    await first.database.close();

    final again = (await file.loadReady()).database;
    expect(await tasksOf(_yesterday, again), isEmpty);
    final moved = await tasksOf(_today, again);
    expect(
      moved.map((task) => task.id),
      unorderedEquals(_left.map((task) => task.id)),
    );
    expect(moved.map((task) => task.status), everyElement(TaskStatus.late));
  });

  test('opening again on the same day writes nothing', () async {
    await file.addTasks(_left);
    final first = await file.loadReady();
    final rows = await rowsOf(first.database, 'tasks');
    await first.database.close();

    final second = await file.loadReady(
      now: measuredMoment.add(const Duration(hours: 1)),
    );

    expect(second.movedCount, 0);
    expect(second.rolloverFailure, isNull);
    expect(await rowsOf(second.database, 'tasks'), rows);
  });

  for (final (what, statements) in [
    ('about to write in', ['BEGIN IMMEDIATE']),
    ('reading', ['BEGIN', 'SELECT * FROM tasks']),
  ]) {
    test('with another program $what the file, it opens and tells that nothing '
        'moved', () async {
      await file.addTasks(_left);
      final other = file.holdWith(statements);

      final ready = await file.loadReady();

      expect(ready.movedCount, 0);
      expect(ready.rolloverFailure, isWriteFailure(isDiskFull: false));
      expect(await tasksOf(_yesterday, ready.database), unorderedEquals(_left));
      expect(await tasksOf(_today, ready.database), isEmpty);

      // Nothing is left half done: once the file is free, all of them move.
      other.close();
      await ready.database.close();
      expect((await file.loadReady()).movedCount, 3);
    });
  }

  test(
    'with nothing late, another program about to write does not matter',
    () async {
      await file.addTasks([sampleTask()]);
      file.holdWith(['BEGIN IMMEDIATE']);

      final ready = await file.loadReady();

      expect(ready.movedCount, 0);
      expect(ready.rolloverFailure, isNull);
    },
  );

  test(
    'tasks that cannot be read are a failure, and the file let go',
    () async {
      await file.addTasks(_left);
      file.holdWith(['ALTER TABLE tasks RENAME TO lost_tasks']).close();

      final failed = await file.load() as StartupFailed;

      expect(failed.location, file.file.path);
      // On Windows, only a file that nobody holds can be deleted.
      file.file.deleteSync();
    },
  );

  test(
    'a failure before the tasks move leaves them for the next try',
    () async {
      await file.addTasks(_left);
      // The settings of someone else: the value that is missing breaks the
      // reading of the filter, and of nothing before it.
      final other = file.holdWith([
        'DROP TABLE settings',
        'CREATE TABLE settings (key TEXT, value TEXT, updated_at TEXT)',
        "INSERT INTO settings (key) VALUES ('board_filter')",
      ]);
      expect(await file.load(), isA<StartupFailed>());

      other
        ..execute('DELETE FROM settings')
        ..close();

      expect((await file.loadReady()).movedCount, 3);
    },
  );
}
