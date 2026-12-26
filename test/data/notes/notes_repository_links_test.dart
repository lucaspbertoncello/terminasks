import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/notes/notes_repository.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../../support/database/sample_rows.dart';
import '../../support/database/save_parts.dart';
import '../../support/routines/sample_part.dart';
import '../../support/tasks/sample_task.dart';

/// The note of each of [tasks], by its id.
Map<String, String?> _notesOf(List<Task> tasks) {
  return {for (final task in tasks) task.id: task.noteId};
}

void main() {
  test('deleting a note empties what pointed to it, and the tasks are '
      'told', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await insertRows(database, {
      'categories': {...categoryRow, 'id': 'c1'},
      'note_folders': noteFolderRow,
      'notes': noteRow,
    });
    final tasks = TasksRepository(database, now: () => savedMoment);
    await tasks.add(sampleTask().copyWith(noteId: () => 'note-1'));
    final part = samplePart(noteId: 'note-1');
    await saveParts(database, [part], now: () => savedMoment);
    final seen = <List<Task>>[];
    final watching = tasks
        .watchBetween(Day(2026, 12, 24), Day(2026, 12, 24))
        .listen(seen.add);
    addTearDown(watching.cancel);
    await pumpEventQueue();
    expect(seen, hasLength(1));
    expect(_notesOf(seen.last), {'t1': 'note-1', 'r1@2026-12-24': 'note-1'});

    await NotesRepository(database, now: () => savedMoment).delete('note-1');
    await pumpEventQueue();

    expect(seen, hasLength(2));
    expect(_notesOf(seen.last), {'t1': null, 'r1@2026-12-24': null});
    expect((await rowOf(database, 'tasks', 't1'))['note_id'], isNull);
    final parts = await rowsOf(database, 'routine_versions');
    expect(parts.single['note_id'], isNull);
  });
}
