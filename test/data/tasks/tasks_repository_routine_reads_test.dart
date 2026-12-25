import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/routines/routines_repository.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/database/sample_rows.dart';
import '../../support/database/save_parts.dart';
import '../../support/routines/sample_part.dart';
import '../../support/tasks/sample_task.dart';

void main() {
  final today = Day(2026, 12, 24);
  final part = samplePart(weekdays: Weekdays.workdays);
  final occurrence = occurrenceOf(part, today);
  late AppDatabase database;
  late TasksRepository tasks;

  Future<void> save(RoutinePart part) {
    return saveParts(database, [part], now: () => savedMoment);
  }

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    tasks = TasksRepository(database, now: () => savedMoment);
    await insertRow(database, 'categories', {...categoryRow, 'id': 'c1'});
    await save(part);
  });

  group('find', () {
    test('gives the day that nobody touched', () async {
      expect(await tasks.find(occurrence.id), occurrence);
    });

    test('gives the saved one', () async {
      final doing = occurrence.copyWith(status: TaskStatus.doing);
      await tasks.save(doing);

      expect(await tasks.find(occurrence.id), doing);
    });

    test('gives nothing for the removed one', () async {
      await tasks.delete(occurrence.id);

      expect(await tasks.find(occurrence.id), isNull);
    });

    test('gives nothing on a day that the routine does not have', () async {
      expect(await tasks.find('r1@2026-12-26'), isNull);
      expect(await tasks.find('r1@2026-11-30'), isNull);
      expect(await tasks.find('r2@2026-12-24'), isNull);
    });

    test('gives a day taken by a task with another id only by that '
        'id', () async {
      final first = sampleTask().copyWith(routineId: () => 'r1');
      await tasks.add(first);

      expect(await tasks.find(occurrence.id), isNull);
      expect(await tasks.find('t1'), first);
    });
  });

  group('watching', () {
    late List<List<Task>> seen;

    Future<void> watchToday() async {
      seen = [];
      final subscription = tasks.watchBetween(today, today).listen(seen.add);
      addTearDown(subscription.cancel);
      await pumpEventQueue();
      expect(seen, [
        [occurrence],
      ]);
    }

    test('tells again when a routine changes', () async {
      await watchToday();

      await save(samplePart(weekdays: Weekdays([DateTime.monday])));
      await pumpEventQueue();

      expect(seen.skip(1), [isEmpty]);
    });

    // The next two write straight to a table: a change saved by the app may
    // touch the others too.
    test('tells again when only the row of a part changes', () async {
      await watchToday();

      await database
          .update(database.routineVersionsTable)
          .write(const RoutineVersionsTableCompanion(title: Value('Podar')));
      await pumpEventQueue();

      expect(seen.skip(1), [
        [occurrence.copyWith(title: 'Podar')],
      ]);
    });

    test('tells again when only the weekdays of a part change', () async {
      await watchToday();

      final thursday = database.delete(database.routineVersionWeekdaysTable)
        ..where((row) => row.weekday.equals(DateTime.thursday));
      await thursday.go();
      await pumpEventQueue();

      expect(seen.skip(1), [isEmpty]);
    });

    // Drift gives a single stream to two queries with the same text.
    test('tells when only a task changes, with the parts watched '
        'before', () async {
      final parts = RoutinesRepository(
        database,
        now: () => savedMoment,
      ).watchParts();
      addTearDown(parts.listen((_) {}).cancel);
      await pumpEventQueue();
      await watchToday();

      await tasks.add(sampleTask());
      await pumpEventQueue();

      expect(seen.skip(1), [
        unorderedEquals([sampleTask(), occurrence]),
      ]);
    });

    test('goes on after a read that failed', () async {
      final errors = <Object>[];
      final lists = <List<Task>>[];
      final subscription = tasks
          .watchBetween(today, today)
          .listen(lists.add, onError: errors.add);
      addTearDown(subscription.cancel);
      await pumpEventQueue();
      await database.customStatement('ALTER TABLE tasks RENAME TO lost');
      database.markTablesUpdated([database.tasksTable]);
      await pumpEventQueue();
      expect(errors, hasLength(1));

      await database.customStatement('ALTER TABLE lost RENAME TO tasks');
      await tasks.delete(occurrence.id);
      await pumpEventQueue();

      expect(errors, hasLength(1));
      expect(lists, [
        [occurrence],
        isEmpty,
      ]);
    });
  });
}
