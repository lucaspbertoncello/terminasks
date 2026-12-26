import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/routines/routines_repository.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/end_repetition.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../../support/database/refused_writes.dart';
import '../../support/database/routine_tables.dart';
import '../../support/database/sample_new_note.dart';
import '../../support/database/sample_rows.dart';
import '../../support/routines/sample_part.dart';
import '../../support/tasks/sample_draft.dart';
import '../../support/tasks/sample_task.dart';

final Day _today = Day(2026, 12, 24);

void main() {
  late AppDatabase database;
  late RoutinesRepository routines;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    routines = RoutinesRepository(database, now: () => savedMoment);
    await insertRows(database, {
      'categories': {...categoryRow, 'id': 'c1'},
      'note_folders': noteFolderRow,
      'notes': noteRow,
    });
  });

  Future<List<Object?>> noteIds() async {
    return [for (final row in await rowsOf(database, 'notes')) row['id']];
  }

  /// The note of each part of the routine, by the day it starts.
  Future<List<String?>> partNotes() async {
    return [
      for (final part in await routines.partsOf('r1')) part.content.noteId,
    ];
  }

  for (final (name, change, ofPart, ofTask) in [
    (
      'a part',
      RoutineChange(
        routineId: 'r1',
        parts: [samplePart(noteId: 'n1')],
      ),
      'n1',
      null,
    ),
    (
      'a rewritten task',
      RoutineChange(
        routineId: 'r1',
        parts: [samplePart()],
        updated: [taskWithNewNote],
      ),
      null,
      'n1',
    ),
    (
      'the task that is born',
      RoutineChange(
        routineId: 'r1',
        parts: [samplePart()],
        created: taskWithNewNote,
      ),
      null,
      'n1',
    ),
  ]) {
    test('saves the new note at the root when only $name points at '
        'it', () async {
      final tasks = TasksRepository(database, now: () => savedMoment);
      if (change.created == null) {
        await tasks.add(sampleTask());
      }

      await routines.apply(change, note: sampleNewNote);

      expect(
        await rowOf(database, 'notes', 'n1'),
        sampleNewNoteRow(at: savedAt),
      );
      expect(await partNotes(), [ofPart]);
      expect((await tasks.find('t1'))?.noteId, ofTask);
    });
  }

  test('saves no note when the end of a routine on a day that is gone leaves '
      'nothing to point at it', () async {
    final part = samplePart();
    await routines.apply(RoutineChange(routineId: 'r1', parts: [part]));
    final draft = sampleDraft(
      day: Day(2026, 12, 23),
      note: (id: 'n1', isNew: true),
    );
    final end = endRepetition(
      occurrenceOf(part, draft.day),
      draft,
      parts: [part],
      dayTasks: const [],
      newTaskId: 't9',
      today: _today,
    );

    await routines.apply(
      end?.change ?? (throw StateError('Nothing was ended')),
      note: draft.newNote,
    );

    expect(await noteIds(), ['note-1']);
    final parts = await routines.partsOf('r1');
    expect(parts.single.untilDay, draft.day);
  });

  test('a refused task leaves nothing, not even the note', () async {
    final before = await routineTables(database);

    await expectLater(
      routines.apply(
        RoutineChange(
          routineId: 'r1',
          parts: [samplePart(noteId: 'n1')],
          created: taskWithNewNote.copyWith(
            title: 'a' * (maxTaskTitleLength + 1),
          ),
        ),
        note: sampleNewNote,
      ),
      throwsA(isWriteFailure(isDiskFull: false)),
    );

    expect(await noteIds(), ['note-1']);
    expect(await routineTables(database), before);
  });
}
