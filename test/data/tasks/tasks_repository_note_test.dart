import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../../support/database/refused_writes.dart';
import '../../support/database/sample_new_note.dart';
import '../../support/database/sample_rows.dart';
import '../../support/database/save_parts.dart';
import '../../support/routines/sample_part.dart';
import '../../support/tasks/sample_task.dart';

void main() {
  final today = Day(2026, 12, 24);
  // Its title is one letter longer than the database takes.
  final refused = taskWithNewNote.copyWith(
    title: 'a' * (maxTaskTitleLength + 1),
  );
  late AppDatabase database;
  late DateTime now;
  late TasksRepository tasks;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    now = savedMoment;
    tasks = TasksRepository(database, now: () => now);
    await insertRows(database, {
      'categories': {...categoryRow, 'id': 'c1'},
      'note_folders': noteFolderRow,
    });
  });

  for (final (name, before, write) in [
    ('add', <Task>[], () => tasks.add(taskWithNewNote, note: sampleNewNote)),
    (
      'save',
      [sampleTask()],
      () => tasks.save(taskWithNewNote, note: sampleNewNote),
    ),
  ]) {
    test('$name saves the new note at the root and the task that points at it, '
        'at a single moment', () async {
      for (final task in before) {
        await tasks.add(task);
      }
      // A clock that goes on at each look.
      tasks = TasksRepository(
        database,
        now: () => now = now.add(const Duration(minutes: 4)),
      );

      await write();

      expect(await rowsOf(database, 'notes'), [
        sampleNewNoteRow(at: savedLater),
      ]);
      expect(await tasks.find('t1'), taskWithNewNote);
      final row = await rowOf(database, 'tasks', 't1');
      expect(row['updated_at'], savedLater);
    });
  }

  test('a refused new task leaves no note behind', () async {
    await expectLater(
      tasks.add(refused, note: sampleNewNote),
      throwsA(isWriteFailure(isDiskFull: false)),
    );

    expect(await rowsOf(database, 'notes'), isEmpty);
    expect(await rowsOf(database, 'tasks'), isEmpty);
  });

  test('a refused change leaves no note behind, and the task as it '
      'was', () async {
    await tasks.add(sampleTask());

    await expectLater(
      tasks.save(refused, note: sampleNewNote),
      throwsA(isWriteFailure(isDiskFull: false)),
    );

    expect(await rowsOf(database, 'notes'), isEmpty);
    expect(await tasks.find('t1'), sampleTask());
  });

  test('a refused note saves no task', () async {
    await refuseWrites(database, 'notes');

    await expectLater(
      tasks.add(taskWithNewNote, note: sampleNewNote),
      throwsA(isWriteFailure(isDiskFull: false)),
    );

    expect(await rowsOf(database, 'tasks'), isEmpty);
  });

  test('saving a task that is gone creates no note', () async {
    await tasks.save(taskWithNewNote, note: sampleNewNote);

    expect(await rowsOf(database, 'notes'), isEmpty);
    expect(await rowsOf(database, 'tasks'), isEmpty);
  });

  test('a change with no note leaves the task without the one it '
      'had', () async {
    await tasks.add(taskWithNewNote, note: sampleNewNote);

    await tasks.save(sampleTask());

    expect((await rowOf(database, 'tasks', 't1'))['note_id'], isNull);
    expect(await rowsOf(database, 'notes'), hasLength(1));
  });

  group('of a routine whose part has a note', () {
    final part = samplePart(noteId: 'note-1');
    final occurrence = occurrenceOf(part, today);

    setUp(() async {
      await insertRow(database, 'notes', noteRow);
      await saveParts(database, [part], now: () => now);
    });

    test('a day points at it, also once it is saved', () async {
      final open = await tasks.find(occurrence.id);
      expect(open?.noteId, 'note-1');

      await tasks.save(occurrence.copyWith(title: 'Podar'));

      final row = await rowOf(database, 'tasks', occurrence.id);
      expect(row['note_id'], 'note-1');
    });

    test('another note on a single day changes no other day', () async {
      await tasks.save(
        occurrence.copyWith(noteId: () => 'n1'),
        note: sampleNewNote,
      );

      final tomorrow = today.addDays(1);
      expect((await tasks.ofDay(today)).single.noteId, 'n1');
      expect((await tasks.ofDay(tomorrow)).single.noteId, 'note-1');
    });
  });
}
