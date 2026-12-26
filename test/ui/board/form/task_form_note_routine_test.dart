import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/notes/notes_repository_provider.dart';
import 'package:terminasks/data/routines/part_rows.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../../../support/database/form_scene.dart';
import '../../../support/database/note_form_scene.dart';
import '../../../support/database/routine_form_scene.dart';
import '../../../support/database/sample_rows.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/tasks/sample_task.dart';

/// The form of the one of today of a routine whose part has [note], or of
/// [target].
Future<FormScene> _routine({
  String? note,
  TaskFormTarget target = const TaskTarget(todayRoutineId),
}) {
  return noteFormScene(
    tasks: [sampleTask()],
    target: target,
    parts: [samplePart(noteId: note)],
  );
}

/// The note of each part of the routines, the oldest first.
Future<List<String?>> _notesOfParts(FormScene scene) async {
  final parts = await readParts(scene.board.database);
  parts.sort((one, other) => one.sinceDay.compareTo(other.sinceDay));
  return [for (final part in parts) part.content.noteId];
}

/// The form of [target] over [tasks], told to repeat every day.
Future<FormScene> _turningRoutine({
  List<Task> tasks = const [],
  TaskFormTarget target = const NewTaskTarget(),
}) async {
  final scene = await noteFormScene(tasks: tasks, target: target);
  scene.form.chooseRepetition(RepetitionKind.everyDay);
  return scene;
}

Future<Object?> _noteOfToday(FormScene scene) async {
  return (await scene.board.find(todayRoutineId))?.noteId;
}

void main() {
  test('only this day: the note is of the day, not of the routine', () async {
    final scene = await _routine();
    scene.form.createNote();

    expect(await scene.form.saveOnlyThisDay(), TaskFormOutcome.saved);

    expect(await _noteOfToday(scene), 'new1');
    expect(await _notesOfParts(scene), [null]);
    expect((await notesSaved(scene)).keys, contains('new1'));
  });

  test('in all: the new note goes to the routine, from today on', () async {
    final scene = await _routine();
    scene.form.createNote();

    expect(await scene.form.save(), TaskFormOutcome.saved);

    expect(await _noteOfToday(scene), 'new1');
    expect((await _notesOfParts(scene)).last, 'new1');
    expect((await notesSaved(scene)).keys, contains('new1'));
  });

  test('no longer repeating keeps the new note on the task', () async {
    final scene = await _routine();
    scene.form
      ..chooseRepetition(RepetitionKind.none)
      ..createNote();

    expect(await scene.form.save(), TaskFormOutcome.saved);

    // The note drew the first id, and the ordinary task that stays the next.
    expect((await scene.board.find('new2'))?.noteId, 'new1');
    expect((await notesSaved(scene)).keys, contains('new1'));
  });

  test('a task that becomes a routine gives it the new note', () async {
    final scene = await noteFormScene(
      tasks: [sampleTask()],
      target: const TaskTarget('t1'),
    );
    scene.form
      ..chooseRepetition(RepetitionKind.everyDay)
      ..createNote();

    expect(await scene.form.save(), TaskFormOutcome.saved);

    expect((await scene.board.find('t1'))?.noteId, 'new1');
    expect(await _notesOfParts(scene), ['new1']);
  });

  test('a new routine is born with its new note', () async {
    final scene = await noteFormScene();
    scene.form
      ..setTitle('Podar')
      ..chooseRepetition(RepetitionKind.everyDay)
      ..createNote();

    expect(await scene.form.save(), TaskFormOutcome.saved);

    final note = (await _notesOfParts(scene)).single;
    expect((await notesSaved(scene))[note]?['title'], 'Podar');
  });

  test('the whole routine shows its note and saves the one chosen', () async {
    final scene = await _routine(
      note: 'moving',
      target: const RoutineTarget('r1'),
    );
    expect(scene.state.note, (id: 'moving', isNew: false));
    scene.form.chooseNote('gifts');

    expect(await scene.form.save(), TaskFormOutcome.saved);

    expect((await _notesOfParts(scene)).last, 'gifts');
  });

  test('the whole routine creates its note', () async {
    final scene = await _routine(target: const RoutineTarget('r1'));
    scene.form.createNote();

    expect(await scene.form.save(), TaskFormOutcome.saved);

    expect((await _notesOfParts(scene)).last, 'new1');
    expect((await notesSaved(scene))['new1']?['title'], 'Regar as plantas');
  });

  test('a note deleted with the form of the routine open leaves it saved '
      'without one', () async {
    final scene = await _routine(target: const RoutineTarget('r1'));
    scene.form
      ..setTitle('Podar')
      ..chooseNote('gifts');
    await scene.board.container.read(notesRepositoryProvider).delete('gifts');

    expect(await scene.form.save(), TaskFormOutcome.saved);

    final parts = await readParts(scene.board.database);
    expect(parts.last.content.title, 'Podar');
    expect(parts.last.content.noteId, isNull);
  });

  for (final (way, open, isOnlyThisDay) in [
    ('a new routine', _turningRoutine, false),
    (
      'a task that becomes a routine',
      () => _turningRoutine(
        tasks: [sampleTask()],
        target: const TaskTarget('t1'),
      ),
      false,
    ),
    ('a change in all the days', _routine, false),
    ('a change of only this day', _routine, true),
  ]) {
    test('a note deleted with the form open leaves $way saved without '
        'one', () async {
      final scene = await open();
      scene.form
        ..setTitle('Podar')
        ..chooseNote('gifts');
      await scene.board.container.read(notesRepositoryProvider).delete('gifts');

      final outcome = isOnlyThisDay
          ? await scene.form.saveOnlyThisDay()
          : await scene.form.save();

      expect(outcome, TaskFormOutcome.saved);
      final tasks = await rowsOf(scene.board.database, 'tasks');
      final parts = await readParts(scene.board.database);
      expect([
        for (final row in tasks) row['title'],
        for (final part in parts) part.content.title,
      ], contains('Podar'));
      expect([
        for (final row in tasks) row['note_id'],
        for (final part in parts) part.content.noteId,
      ], everyElement(isNull));
    });
  }
}
