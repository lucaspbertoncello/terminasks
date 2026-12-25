import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/routines/routines_repository.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/database/sample_rows.dart';
import '../../support/routines/sample_part.dart';
import '../../support/tasks/sample_task.dart';

const String _later = '2026-12-24T17:40:00.000Z';
final DateTime _laterMoment = DateTime.utc(2026, 12, 24, 17, 40);

void main() {
  final today = Day(2026, 12, 24);
  late AppDatabase database;
  late DateTime now;
  late RoutinesRepository routines;
  late TasksRepository tasks;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    now = savedMoment;
    routines = RoutinesRepository(database, now: () => now);
    tasks = TasksRepository(database, now: () => now);
    await insertRows(database, {
      'categories': {...categoryRow, 'id': 'c1'},
      'note_folders': noteFolderRow,
      'notes': noteRow,
    });
  });
  tearDown(() => database.close());

  Future<SampleRow> rowOf(String table, String id) async {
    final rows = await rowsOf(database, table);
    return rows.singleWhere((row) => row['id'] == id);
  }

  test('a routine stopped before it starts stays with no part, and with what '
      'was done of it', () async {
    final done = sampleTask(id: 'r1@2026-12-24').copyWith(
      status: TaskStatus.done,
      doneOnDay: () => today,
      routineId: () => 'r1',
    );
    await routines.apply(
      RoutineChange(
        routineId: 'r1',
        parts: [samplePart(sinceDay: Day(2026, 12, 28))],
      ),
    );
    await tasks.add(done);

    await routines.apply(
      RoutineChange(routineId: 'r1', parts: const [], dropsOpenSince: today),
    );

    expect(await rowsOf(database, 'routines'), hasLength(1));
    expect(await rowsOf(database, 'routine_version_weekdays'), isEmpty);
    expect(await routines.partsOf('r1'), isEmpty);
    expect(await tasks.find(done.id), done);
  });

  test('a rewritten task keeps when it was created and its note', () async {
    await insertRow(database, 'tasks', {...taskRow, 'category_id': null});
    final task = await tasks.find('task-1');
    now = _laterMoment;

    await routines.apply(
      RoutineChange(
        routineId: 'r1',
        parts: [samplePart()],
        updated: [?task?.copyWith(title: 'buy pots')],
      ),
    );

    expect(await rowsOf(database, 'tasks'), [
      {
        ...taskRow,
        'category_id': null,
        'title': 'buy pots',
        'updated_at': _later,
      },
    ]);
  });

  test('saves the whole change at a single moment', () async {
    await tasks.add(sampleTask());
    // A clock that goes on at each look.
    final ticking = RoutinesRepository(
      database,
      now: () => now = now.add(const Duration(minutes: 4)),
    );

    await ticking.apply(
      RoutineChange(
        routineId: 'r1',
        parts: [samplePart()],
        updated: [sampleTask()],
        created: sampleTask(id: 't2'),
      ),
    );

    for (final (table, id) in [
      ('routines', 'r1'),
      ('routine_versions', 'p1'),
      ('tasks', 't1'),
      ('tasks', 't2'),
    ]) {
      expect((await rowOf(table, id))['updated_at'], _later, reason: id);
    }
  });
}
