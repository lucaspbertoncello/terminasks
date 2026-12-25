import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/routines/routines_repository.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/routines/weekdays.dart';

import '../../support/database/refused_writes.dart';
import '../../support/database/routine_tables.dart';
import '../../support/database/sample_rows.dart';
import '../../support/routines/sample_part.dart';
import '../../support/tasks/sample_task.dart';

void main() {
  final today = Day(2026, 12, 24);
  final open = occurrenceOf(samplePart(), today);
  late AppDatabase database;
  late RoutinesRepository routines;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await insertRow(database, 'categories', {...categoryRow, 'id': 'c1'});
    var now = savedMoment;
    routines = RoutinesRepository(database, now: () => now);
    await routines.apply(
      RoutineChange(
        routineId: 'r1',
        parts: [
          samplePart(untilDay: Day(2026, 12, 31)),
          samplePart(id: 'p2', sinceDay: Day(2027, 1, 1)),
        ],
      ),
    );
    final tasks = TasksRepository(database, now: () => now);
    await tasks.add(open);
    await tasks.add(sampleTask());
    now = savedMoment.add(const Duration(minutes: 4));
  });

  /// A change with a write of each kind. The task that is born, in
  /// [categoryId], is the last one.
  RoutineChange changeOfAll({String? categoryId}) {
    return RoutineChange(
      routineId: 'r1',
      parts: [
        samplePart(untilDay: Day(2026, 12, 23), weekdays: Weekdays.workdays),
        samplePart(id: 'p3', sinceDay: Day(2026, 12, 28)),
      ],
      updated: [sampleTask().copyWith(title: 'Podar')],
      created: sampleTask(id: 't2').copyWith(categoryId: () => categoryId),
      dropsOpenSince: today,
    );
  }

  Future<void> expectNothingSavedOf(RoutineChange change) async {
    final before = await routineTables(database);

    await expectLater(
      routines.apply(change),
      throwsA(isWriteFailure(isDiskFull: false)),
    );

    expect(await routineTables(database), before);
  }

  test('saves nothing when the last write is refused', () async {
    await database.customStatement(
      'CREATE TRIGGER refusal BEFORE INSERT ON tasks '
      "BEGIN SELECT RAISE(ABORT, 'refused'); END",
    );
    await expectNothingSavedOf(changeOfAll());

    await database.customStatement('DROP TRIGGER refusal');
    await expectLater(routines.apply(changeOfAll()), completes);
  });

  test('saves nothing in a category that does not exist', () async {
    await expectNothingSavedOf(changeOfAll(categoryId: 'missing'));
  });
}
