import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/notes/notes_repository_provider.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/notes/state/note_book_provider.dart';

import '../../../support/database/form_scene.dart';
import '../../../support/database/note_form_scene.dart';
import '../../../support/database/refused_writes.dart';
import '../../../support/database/sample_rows.dart';
import '../../../support/notes/scene_books.dart';
import '../../../support/tasks/sample_task.dart';

/// The row of the task called [title].
Future<SampleRow> _taskCalled(FormScene scene, String title) async {
  final rows = await rowsOf(scene.board.database, 'tasks');
  return rows.singleWhere((row) => row['title'] == title);
}

Future<Object?> _noteOfT1(FormScene scene) async {
  return (await scene.board.find('t1'))?.noteId;
}

Future<FormScene> _editing({Stream<NoteBook>? books}) {
  return noteFormScene(
    tasks: [movingTask],
    target: const TaskTarget('t1'),
    books: books,
  );
}

void main() {
  test('a form opens with the note of its task', () async {
    final scene = await _editing();

    expect(scene.state.note, (id: 'moving', isNew: false));
  });

  test('a note that the book read does not have counts as none', () async {
    final scene = await _editing(books: Stream.value(sceneWithout('moving')));

    expect(scene.state.note, isNull);
  });

  for (final (name, books) in <(String, Stream<NoteBook> Function())>[
    ('not read yet', () => const Stream.empty()),
    ('in error', () => Stream.error(StateError('unread'))),
  ]) {
    test('with the book $name the form keeps the note of the task, and saving '
        'keeps the link', () async {
      final scene = await _editing(books: books());
      expect(scene.state.note, (id: 'moving', isNew: false));
      scene.form.setTitle('Podar');

      expect(await scene.form.save(), TaskFormOutcome.saved);

      expect(await _noteOfT1(scene), 'moving');
      expect((await scene.board.find('t1'))?.title, 'Podar');
    });
  }

  test('createNote draws the id at once, and only once', () async {
    final scene = await noteFormScene();

    scene.form.createNote();
    expect(scene.state.note, (id: 'new1', isNew: true));
    scene.form.createNote();
    expect(scene.state.note, (id: 'new1', isNew: true));
  });

  test('a new task with a new note: the note is born at the root, with the '
      'title of the task, and is in the book', () async {
    final scene = await noteFormScene();
    scene.form
      ..setTitle('Podar')
      ..setDescription('As da varanda.')
      ..createNote();

    expect(await scene.form.save(), TaskFormOutcome.saved);

    expect((await _taskCalled(scene, 'Podar'))['note_id'], 'new1');
    final note = (await notesSaved(scene))['new1'];
    expect(note?['folder_id'], isNull);
    expect(note?['title'], 'Podar');
    expect(note?['body'], '\$ Podar\nAs da varanda.\n');
    await pumpEventQueue();
    final book = scene.board.container.read(noteBookProvider).value;
    expect(book?.find('new1')?.title, 'Podar');
  });

  test('a new task may point at a note that exists', () async {
    final scene = await noteFormScene();
    scene.form
      ..setTitle('Podar')
      ..chooseNote('gifts');

    expect(await scene.form.save(), TaskFormOutcome.saved);

    expect((await _taskCalled(scene, 'Podar'))['note_id'], 'gifts');
  });

  test('after a refusal, trying again uses the same id', () async {
    final scene = await noteFormScene();
    scene.form
      ..setTitle('Podar')
      ..createNote();
    await refuseWrites(scene.board.database, 'tasks');
    expect(await scene.form.save(), TaskFormOutcome.refused);
    expect((await notesSaved(scene)).keys, isNot(contains('new1')));
    await acceptWrites(scene.board.database);

    expect(await scene.form.save(), TaskFormOutcome.saved);

    expect((await _taskCalled(scene, 'Podar'))['note_id'], 'new1');
  });

  for (final (name, chosen) in [('changes', 'gifts'), ('takes away', null)]) {
    test('editing $name the note of the task', () async {
      final scene = await _editing();
      scene.form.chooseNote(chosen);
      expect(scene.state.note?.id, chosen);

      expect(await scene.form.save(), TaskFormOutcome.saved);

      expect(await _noteOfT1(scene), chosen);
      expect((await notesSaved(scene)).keys, contains('moving'));
    });
  }

  test('editing may create the note of the task', () async {
    final scene = await _editing();
    scene.form.createNote();

    expect(await scene.form.save(), TaskFormOutcome.saved);

    expect(await _noteOfT1(scene), 'new1');
    expect((await notesSaved(scene))['new1']?['title'], 'Regar as plantas');
  });

  test('a note deleted with the form of a new task open leaves it saved '
      'without one', () async {
    final scene = await noteFormScene();
    scene.form
      ..setTitle('Podar')
      ..chooseNote('gifts');
    await scene.board.container.read(notesRepositoryProvider).delete('gifts');

    expect(await scene.form.save(), TaskFormOutcome.saved);

    expect((await _taskCalled(scene, 'Podar'))['note_id'], isNull);
  });

  test('a note deleted with the form of its task open leaves it saved without '
      'one', () async {
    final scene = await _editing();
    scene.form.setTitle('Podar');
    await scene.board.container.read(notesRepositoryProvider).delete('moving');

    expect(await scene.form.save(), TaskFormOutcome.saved);

    expect((await scene.board.find('t1'))?.title, 'Podar');
    expect(await _noteOfT1(scene), isNull);
  });

  test('a task without a note stays without one', () async {
    final scene = await noteFormScene(
      tasks: [sampleTask()],
      target: const TaskTarget('t1'),
    );
    expect(scene.state.note, isNull);

    expect(await scene.form.save(), TaskFormOutcome.saved);

    expect(await _noteOfT1(scene), isNull);
  });
}
