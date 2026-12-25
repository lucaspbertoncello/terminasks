import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/routines/routines_repository.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/routines/change/stop_routine.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/routines/weekdays.dart';

import '../../support/database/routine_tables.dart';
import '../../support/database/sample_rows.dart';
import '../../support/routines/sample_part.dart';
import '../../support/tasks/sample_task.dart';

void main() {
  final today = Day(2026, 12, 24);
  final tomorrow = Day(2026, 12, 25);

  test('changing and stopping a routine touches no row of another, nor an '
      'ordinary task', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await insertRow(database, 'categories', {...categoryRow, 'id': 'c1'});
    var now = savedMoment;
    final routines = RoutinesRepository(database, now: () => now);
    final tasks = TasksRepository(database, now: () => now);
    final others = [
      samplePart(id: 'o1', routineId: 'r2', untilDay: Day(2026, 12, 23)),
      samplePart(id: 'o2', routineId: 'r2', sinceDay: today),
    ];
    await routines.apply(RoutineChange(routineId: 'r2', parts: others));
    await tasks.add(occurrenceOf(others.last, today));
    await tasks.add(occurrenceOf(others.last, tomorrow));
    await database.customStatement(
      "UPDATE tasks SET removed = 1 WHERE id = 'r2@2026-12-25'",
    );
    await tasks.add(sampleTask().copyWith(day: tomorrow, dueDay: tomorrow));
    final before = await routineTables(database);
    now = savedMoment.add(const Duration(minutes: 4));

    final open = occurrenceOf(samplePart(), today);
    await routines.apply(
      RoutineChange(routineId: 'r1', parts: [samplePart()], created: open),
    );
    final fewerDays = samplePart(weekdays: Weekdays.workdays);
    await routines.apply(
      RoutineChange(routineId: 'r1', parts: [fewerDays], updated: [open]),
    );
    final stopped = stopRoutine(open, parts: [fewerDays], today: today);
    await routines.apply(stopped.change);

    final after = await routineTables(database);
    for (final MapEntry(key: table, value: rows) in before.entries) {
      expect(after[table], containsAll(rows), reason: table);
    }
    expect(after['tasks'], hasLength(3));
    expect(await routines.partsOf('r2'), others);
  });
}
