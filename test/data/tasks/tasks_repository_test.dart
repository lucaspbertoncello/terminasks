import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/database/sample_rows.dart';
import '../../support/tasks/sample_task.dart';

const String _later = '2026-12-24T17:40:00.000Z';

/// [sampleTask] with a value in every field, done late on [day].
Task _fullTask({required Day day}) {
  return sampleTask().copyWith(
    description: 'As duas do canto',
    day: day,
    dueDay: Day(2026, 12, 22),
    hasNoTime: true,
    status: TaskStatus.done,
    priority: TaskPriority.extreme,
    position: -1.25,
    categoryId: () => 'category-1',
    lateFromDay: () => Day(2026, 12, 21),
    doneOnDay: () => day,
    routineId: () => 'routine-1',
  );
}

void main() {
  final day = Day(2026, 12, 24);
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

  Future<SampleRow> rowOf(String id) async {
    final rows = await rowsOf(database, 'tasks');
    return rows.singleWhere((row) => row['id'] == id);
  }

  group('add', () {
    final samples = {
      'every field filled': _fullTask(day: day),
      'the five optional fields empty': sampleTask().copyWith(
        startTime: () => null,
      ),
      for (final status in TaskStatus.values)
        'the status ${status.code}': sampleTask().copyWith(status: status),
      for (final priority in TaskPriority.values)
        'the priority ${priority.level}': sampleTask().copyWith(
          priority: priority,
        ),
    };
    for (final MapEntry(key: name, value: task) in samples.entries) {
      test('gives back the task with $name', () async {
        await tasks.add(task);

        expect(await tasks.find(task.id), task);
        expect(await tasks.ofDay(day), [task]);
      });
    }

    test('fills what the task does not know, at a single moment', () async {
      // A clock that goes on at each look.
      final ticking = TasksRepository(
        database,
        now: () => now = now.add(const Duration(minutes: 4)),
      );
      await ticking.add(_fullTask(day: day));

      final row = await rowOf('t1');
      expect(row['removed'], 0);
      expect(row['note_id'], isNull);
      expect(row['created_at'], _later);
      expect(row['updated_at'], _later);
    });

    test('takes the longest title and description, in emoji', () async {
      final task = sampleTask().copyWith(
        title: '🌱' * (maxTaskTitleLength ~/ 2),
        description: 'a' * maxTaskDescriptionLength,
      );
      expect(task.title, hasLength(maxTaskTitleLength));
      await tasks.add(task);

      expect(await tasks.find(task.id), task);
    });
  });

  group('reading', () {
    test('finds nothing under an id that does not exist', () async {
      expect(await tasks.find('missing'), isNull);
    });

    test('skips what was removed', () async {
      await insertRow(database, 'tasks', {
        ...taskRow,
        'routine_id': 'routine-1',
        'removed': 1,
      });

      expect(await tasks.find('task-1'), isNull);
      expect(await tasks.ofDay(day), isEmpty);
      expect(await tasks.watchBetween(day, day).first, isEmpty);
    });

    test('brings only the days that were asked, both ends included', () async {
      for (var date = 20; date <= 26; date++) {
        await tasks.add(
          sampleTask(id: 'day $date').copyWith(day: Day(2026, 12, date)),
        );
      }

      final week = await tasks
          .watchBetween(Day(2026, 12, 22), Day(2026, 12, 24))
          .first;
      expect(
        week.map((task) => task.id),
        unorderedEquals(['day 22', 'day 23', 'day 24']),
      );
      expect((await tasks.ofDay(day)).single.id, 'day 24');
    });

    test('tells again after each write', () async {
      final seen = StreamIterator(tasks.watchBetween(day, day));
      addTearDown(seen.cancel);
      Future<List<Task>> next() async {
        expect(await seen.moveNext(), isTrue);
        return seen.current;
      }

      expect(await next(), isEmpty);
      await tasks.add(sampleTask());
      expect(await next(), [sampleTask()]);
      final edited = sampleTask().copyWith(title: 'Podar');
      await tasks.save(edited);
      expect(await next(), [edited]);
      await tasks.delete('t1');
      expect(await next(), isEmpty);
    });
  });
}
