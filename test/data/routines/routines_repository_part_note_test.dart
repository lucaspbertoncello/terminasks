import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/routines/routines_repository.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/edit_routine.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';

import '../../support/database/sample_rows.dart';
import '../../support/routines/sample_part.dart';
import '../../support/tasks/sample_draft.dart';

final Day _today = Day(2026, 12, 24);

/// The save of [draft] on the whole routine of [part], from [_today] on.
RoutineChange _editOf(RoutinePart part, TaskDraft draft) {
  final save = editRoutine(
    occurrenceOf(part, _today),
    draft,
    Weekdays.everyDay,
    parts: [part],
    newPartId: 'p2',
    today: _today,
  );
  return save?.change ?? (throw StateError('Nothing was edited'));
}

void main() {
  late AppDatabase database;
  late DateTime now;
  late RoutinesRepository routines;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    now = savedMoment;
    routines = RoutinesRepository(database, now: () => now);
    await insertRows(database, {
      'categories': {...categoryRow, 'id': 'c1'},
      'note_folders': noteFolderRow,
      'notes': noteRow,
    });
    await insertRow(database, 'categories', {
      ...categoryRow,
      'id': 'c2',
      'name': 'house',
      'name_key': 'house',
    });
  });

  test('a part cut in two keeps its note in both', () async {
    final part = samplePart(noteId: 'note-1');
    await routines.apply(RoutineChange(routineId: 'r1', parts: [part]));

    await routines.apply(
      _editOf(part, sampleDraft(note: (id: 'note-1', isNew: false))),
    );

    final parts = await routines.partsOf('r1');
    expect(
      [for (final part in parts) (part.id, part.content.noteId)],
      [('p1', 'note-1'), ('p2', 'note-1')],
    );
  });

  group('a part that starts on the cut, when only its note changes,', () {
    final before = _editOf(
      samplePart(sinceDay: _today),
      sampleDraft(note: (id: 'note-1', isNew: false)),
    ).parts.single;

    setUp(() async {
      await routines.apply(RoutineChange(routineId: 'r1', parts: [before]));
      now = laterMoment;
    });

    for (final (name, chosen, noteId) in [
      ('takes the new one', (id: 'n1', isNew: true), 'n1'),
      ('is left with none', null, null),
    ]) {
      test('$name in the same row', () async {
        final row = await rowOf(database, 'routine_versions', 'p1');
        expect(row['note_id'], 'note-1');
        final draft = sampleDraft(note: chosen);

        await routines.apply(_editOf(before, draft), note: draft.newNote);

        expect(await rowsOf(database, 'routine_versions'), [
          {...row, 'note_id': noteId, 'updated_at': savedLater},
        ]);
      });
    }
  });
}
