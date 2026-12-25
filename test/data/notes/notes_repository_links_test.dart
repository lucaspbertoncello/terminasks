import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/notes/notes_repository.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../../support/database/sample_rows.dart';

void main() {
  test('deleting a note empties what pointed to it, and the tasks are '
      'told', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await insertRows(database, {
      'categories': categoryRow,
      'note_folders': noteFolderRow,
      'notes': noteRow,
      'routines': routineRow,
      'routine_versions': routineVersionRow,
      'routine_version_weekdays': routineVersionWeekdayRow,
      'tasks': taskRow,
    });
    final tasks = TasksRepository(database, now: () => savedMoment);
    final seen = <List<Task>>[];
    final watching = tasks
        .watchBetween(Day(2026, 12, 24), Day(2026, 12, 24))
        .listen(seen.add);
    addTearDown(watching.cancel);
    await pumpEventQueue();
    expect(seen, hasLength(1));

    await NotesRepository(database, now: () => savedMoment).delete('note-1');
    await pumpEventQueue();

    expect(seen, hasLength(2));
    expect((await rowOf(database, 'tasks', 'task-1'))['note_id'], isNull);
    final parts = await rowsOf(database, 'routine_versions');
    expect(parts.single['note_id'], isNull);
  });
}
