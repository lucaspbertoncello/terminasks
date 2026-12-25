import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/database/sample_rows.dart';
import '../../support/database/save_parts.dart';
import '../../support/routines/sample_part.dart';
import '../../support/tasks/sample_task.dart';

const String _later = '2026-12-24T17:40:00.000Z';
final DateTime _laterMoment = DateTime.utc(2026, 12, 24, 17, 40);

void main() {
  final today = Day(2026, 12, 24);
  final yesterday = Day(2026, 12, 23);
  final part = samplePart(weekdays: Weekdays.workdays);
  final occurrence = occurrenceOf(part, today);
  late AppDatabase database;
  late DateTime now;
  late TasksRepository tasks;

  Future<void> save(RoutinePart part) {
    return saveParts(database, [part], now: () => now);
  }

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    now = savedMoment;
    tasks = TasksRepository(database, now: () => now);
    await insertRow(database, 'categories', {...categoryRow, 'id': 'c1'});
    await save(part);
  });

  group('save', () {
    test('a day is born when it is first saved, and then only '
        'changes', () async {
      now = _laterMoment;
      await tasks.save(occurrence.copyWith(title: 'Podar'));
      final born = (await rowsOf(database, 'tasks')).single;
      expect(born['created_at'], _later);
      expect(born['updated_at'], _later);
      expect(born['removed'], 0);

      now = _laterMoment.add(const Duration(minutes: 1));
      await tasks.save(occurrence.copyWith(title: 'Colher'));

      expect(await rowsOf(database, 'tasks'), [
        {...born, 'title': 'Colher', 'updated_at': '2026-12-24T17:41:00.000Z'},
      ]);
    });

    test('of two in a row on a day that nobody touched, leaves one row with '
        'the second', () async {
      final second = occurrence.copyWith(title: 'second');

      await Future.wait([
        tasks.save(occurrence.copyWith(title: 'first')),
        tasks.save(second),
      ]);

      expect(await rowsOf(database, 'tasks'), hasLength(1));
      expect(await tasks.find(occurrence.id), second);
    });

    test('does not bring back a removed day', () async {
      await tasks.delete(occurrence.id);
      final before = await rowsOf(database, 'tasks');

      await tasks.save(occurrence);

      expect(await rowsOf(database, 'tasks'), before);
    });

    test('writes nothing on a day that the routine no longer has', () async {
      await save(samplePart(untilDay: yesterday, weekdays: Weekdays.workdays));

      await tasks.save(occurrence);

      expect(await rowsOf(database, 'tasks'), isEmpty);
    });
  });

  for (final (name, task) in [
    ('an ordinary task', sampleTask()),
    ('a day of a routine', occurrence),
  ]) {
    test('a save asked right after the deletion of $name does not bring it '
        'back', () async {
      await tasks.add(task);

      await Future.wait([tasks.delete(task.id), tasks.save(task)]);

      expect(await tasks.find(task.id), isNull);
    });
  }

  group('delete', () {
    test('keeps the row of a done day, still done', () async {
      final done = occurrence.copyWith(
        status: TaskStatus.done,
        doneOnDay: () => today,
      );
      await tasks.save(done);
      final before = (await rowsOf(database, 'tasks')).single;
      now = _laterMoment;

      await tasks.delete(done.id);

      expect(await rowsOf(database, 'tasks'), [
        {...before, 'removed': 1, 'updated_at': _later},
      ]);
      expect(await tasks.ofDay(today), isEmpty);
    });

    test('keeps the row of the ordinary task that became the first of its '
        'routine', () async {
      await tasks.add(sampleTask().copyWith(routineId: () => 'r1'));

      await tasks.delete('t1');

      expect((await rowsOf(database, 'tasks')).single['removed'], 1);
      expect(await tasks.ofDay(today), isEmpty);
    });

    test('does nothing the second time', () async {
      await tasks.delete(occurrence.id);
      final before = await rowsOf(database, 'tasks');
      expect(before, hasLength(1));
      now = _laterMoment;

      await tasks.delete(occurrence.id);

      expect(await rowsOf(database, 'tasks'), before);
    });

    test('writes nothing on a day that the routine does not have', () async {
      await tasks.delete('r1@2026-12-26');

      expect(await rowsOf(database, 'tasks'), isEmpty);
    });
  });

  test('the rollover sees no day of a routine, saved or not', () async {
    await tasks.save(
      occurrenceOf(part, yesterday).copyWith(status: TaskStatus.doing),
    );
    final before = await rowsOf(database, 'tasks');

    expect(await tasks.rollOverTo(today), isEmpty);

    expect(await rowsOf(database, 'tasks'), before);
  });
}
