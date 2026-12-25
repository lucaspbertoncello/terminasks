import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/open_app_database.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/database/refused_writes.dart';
import '../../support/database/sample_rows.dart';
import '../../support/tasks/sample_task.dart';

final Day _today = Day(2026, 12, 24);

/// A task left on [date] of December, with its deadline there.
Task _leftOn(int date, {TaskStatus status = TaskStatus.todo}) {
  final day = Day(2026, 12, date);
  return sampleTask(id: 'left $date')
      .copyWith(day: day, dueDay: day, status: status);
}

/// [task] among the late ones of today, at [position].
Task _moved(Task task, double position) {
  return task.copyWith(
    day: _today,
    status: TaskStatus.late,
    lateFromDay: () => task.lateFromDay ?? task.dueDay,
    position: position,
  );
}

void main() {
  late AppDatabase database;
  late TasksRepository tasks;

  void use(AppDatabase opened) {
    database = opened;
    addTearDown(opened.close);
    tasks = TasksRepository(opened, now: () => savedMoment);
  }

  Future<void> addAll(Iterable<Task> list) async {
    for (final task in list) {
      await tasks.add(task);
    }
  }

  /// Saves one task of each kind that the rollover leaves where it is.
  Future<void> addWhatStays() async {
    await insertRow(database, 'routines', routineRow);
    await addAll([
      _leftOn(21, status: TaskStatus.done),
      _leftOn(22).copyWith(routineId: () => 'routine-1'),
      sampleTask(),
    ]);
  }

  Future<List<Task>> everyTask() {
    return tasks.watchBetween(Day(2026, 1, 1), Day(2026, 12, 31)).first;
  }

  group('in memory', () {
    setUp(() => use(AppDatabase(NativeDatabase.memory())));

    test('three days of delay go at once, below the late ones', () async {
      final late = [
        // The lowest one is neither the first nor the last.
        for (final (id, position) in [
          ('late 1', -4.0),
          ('late 2', 2.5),
          ('late 3', 1.0),
        ])
          sampleTask(id: id)
              .copyWith(status: TaskStatus.late, position: position),
      ];
      final left = [
        _leftOn(23),
        _leftOn(21, status: TaskStatus.doing),
        // Already late when the app was last open.
        _leftOn(
          22,
          status: TaskStatus.late,
        ).copyWith(lateFromDay: () => Day(2026, 12, 20)),
      ];
      // Below all of them, in another column and on another day.
      final others = [
        sampleTask(id: 'todo').copyWith(position: 40),
        sampleTask(id: 'tomorrow').copyWith(
          day: Day(2026, 12, 25),
          status: TaskStatus.late,
          position: 50,
        ),
      ];
      await addAll([...late, ...left, ...others]);

      final moved = await tasks.rollOverTo(_today);

      expect(moved, [
        _moved(left[1], 3.5),
        _moved(left[2], 4.5),
        _moved(left[0], 5.5),
      ]);
      expect(
        await everyTask(),
        unorderedEquals([...late, ...moved, ...others]),
      );
    });

    test('starts at 0 when nothing is late today', () async {
      await tasks.add(_leftOn(23));

      expect(await tasks.rollOverTo(_today), [_moved(_leftOn(23), 0)]);
    });

    test('leaves the done, the routines and the ones of today', () async {
      await addWhatStays();
      final before = await rowsOf(database, 'tasks');

      expect(await tasks.rollOverTo(_today), isEmpty);
      expect(await rowsOf(database, 'tasks'), before);
    });

    test('finds nothing more the second time', () async {
      await addAll([_leftOn(22), _leftOn(23)]);
      await tasks.rollOverTo(_today);
      final before = await rowsOf(database, 'tasks');

      expect(await tasks.rollOverTo(_today), isEmpty);
      expect(await rowsOf(database, 'tasks'), before);
    });

    test('asked twice at once, moves the tasks only once', () async {
      await tasks.add(_leftOn(23));

      expect(
        await Future.wait([tasks.rollOverTo(_today), tasks.rollOverTo(_today)]),
        [
          [_moved(_leftOn(23), 0)],
          isEmpty,
        ],
      );
    });

    test('moves none when the third write is refused', () async {
      final left = [_leftOn(21), _leftOn(22), _leftOn(23)];
      await addAll(left);
      await database.customStatement(
        "CREATE TRIGGER refusal BEFORE UPDATE ON tasks WHEN old.id = 'left 23' "
        "BEGIN SELECT RAISE(ABORT, 'refused'); END",
      );

      await expectLater(
        tasks.rollOverTo(_today),
        throwsA(isWriteFailure(isDiskFull: false)),
      );
      expect(await everyTask(), unorderedEquals(left));
    });
  });

  group('with another program about to write in the file', () {
    late Database other;

    setUp(() async {
      final folder = Directory.systemTemp.createTempSync('terminasks-tasks-');
      addTearDown(() => folder.deleteSync(recursive: true));
      final file = File('${folder.path}/terminasks.sqlite');
      use(openAppDatabase(file, now: () => savedMoment));
      // Creates the file, for the other program to take.
      await everyTask();
      other = sqlite3.open(file.path);
      addTearDown(other.close);
    });

    test('finds nothing to move without waiting for it', () async {
      await addWhatStays();
      other.execute('BEGIN IMMEDIATE');

      expect(await tasks.rollOverTo(_today), isEmpty);
    });

    test('moves none when it does not let go', () async {
      await tasks.add(_leftOn(23));
      other.execute('BEGIN IMMEDIATE');

      await expectLater(
        tasks.rollOverTo(_today),
        throwsA(isWriteFailure(isDiskFull: false)),
      );
      expect(await everyTask(), [_leftOn(23)]);
    });
  });
}
