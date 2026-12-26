import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/routines/routines_repository.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/notes/new_note.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/database/sample_rows.dart';
import '../../support/routines/sample_part.dart';
import '../../support/tasks/sample_task.dart';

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
    final task = sampleTask().copyWith(noteId: () => 'note-1');
    await tasks.add(task);
    final before = await rowOf(database, 'tasks', 't1');
    expect(before['note_id'], 'note-1');
    now = laterMoment;

    await routines.apply(
      RoutineChange(
        routineId: 'r1',
        parts: [samplePart()],
        updated: [task.copyWith(title: 'Podar')],
      ),
    );

    expect(await rowsOf(database, 'tasks'), [
      {...before, 'title': 'Podar', 'updated_at': savedLater},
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
        created: sampleTask(id: 't2').copyWith(noteId: () => 'n1'),
      ),
      note: NewNote(id: 'n1'),
    );

    for (final (table, id) in [
      ('routines', 'r1'),
      ('routine_versions', 'p1'),
      ('tasks', 't1'),
      ('tasks', 't2'),
      ('notes', 'n1'),
    ]) {
      expect(
        (await rowOf(database, table, id))['updated_at'],
        savedLater,
        reason: id,
      );
    }
  });
}
