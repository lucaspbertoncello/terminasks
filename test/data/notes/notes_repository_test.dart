import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/notes/notes_repository.dart';
import 'package:terminasks/domain/notes/new_note.dart';

import '../../support/database/sample_rows.dart';

void main() {
  late AppDatabase database;
  late NotesRepository notes;
  late DateTime now;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    now = savedMoment;
    notes = NotesRepository(database, now: () => now);
  });

  Future<SampleRow> noteSaved(String id) => rowOf(database, 'notes', id);

  /// The folder f1 with the note n1 inside and the note n2 at the root, saved
  /// at [savedMoment]. The clock then moves to [laterMoment].
  Future<void> seed() async {
    await notes.addFolder(id: 'f1', name: 'casa');
    final first = NewNote(id: 'n1', title: 'mudança', body: 'caixas');
    await notes.add(first, folderId: 'f1');
    await notes.add(NewNote(id: 'n2', title: 'tintas', body: 'branca'));
    now = laterMoment;
  }

  test('a new note is saved at the root, born and changed now', () async {
    await notes.add(NewNote(id: 'n1', title: 'mudança', body: 'caixas'));

    expect(await noteSaved('n1'), {
      'id': 'n1',
      'folder_id': null,
      'title': 'mudança',
      'body': 'caixas',
      'created_at': savedAt,
      'updated_at': savedAt,
    });
  });

  test('it knows whether a note is there', () async {
    await seed();

    expect(await notes.exists('n1'), isTrue);
    expect(await notes.exists('n2'), isTrue);
    expect(await notes.exists('gone'), isFalse);
  });

  test('a new note goes into the folder asked for', () async {
    await seed();

    expect((await noteSaved('n1'))['folder_id'], 'f1');
  });

  for (final (what, title, body, changes) in [
    ('the title', 'sala', null, {'title': 'sala'}),
    ('the text', null, 'azul', {'body': 'azul'}),
    ('both', 'sala', 'azul', {'title': 'sala', 'body': 'azul'}),
  ]) {
    test('writing $what of a note moves its date of change', () async {
      await seed();
      final before = await noteSaved('n1');
      final other = await noteSaved('n2');

      await notes.write('n1', title: title, body: body);

      expect(await noteSaved('n1'), {
        ...before,
        ...changes,
        'updated_at': savedLater,
      });
      expect(await noteSaved('n2'), other);
    });
  }

  test('moving a note changes its folder, and not its date', () async {
    await seed();
    await notes.addFolder(id: 'f2', name: 'viagem');
    final before = await noteSaved('n1');
    final other = await noteSaved('n2');

    await notes.move('n1', folderId: 'f2');
    expect(await noteSaved('n1'), {...before, 'folder_id': 'f2'});

    await notes.move('n1', folderId: null);
    expect(await noteSaved('n1'), {...before, 'folder_id': null});
    expect(await noteSaved('n2'), other);
  });

  test('deleting a note takes that one only', () async {
    await seed();

    await notes.delete('n1');

    final rows = await rowsOf(database, 'notes');
    expect(rows.map((row) => row['id']), ['n2']);
  });

  test('the text of a note is read by its id', () async {
    await seed();

    expect(await notes.textOf('n1'), 'caixas');
    expect(await notes.textOf('n2'), 'branca');
    expect(await notes.textOf('gone'), isNull);
  });

  test('a new folder is born and changed now', () async {
    await notes.addFolder(id: 'f1', name: 'casa');

    expect(await rowsOf(database, 'note_folders'), [
      {
        'id': 'f1',
        'name': 'casa',
        'created_at': savedAt,
        'updated_at': savedAt,
      },
    ]);
  });

  test('renaming a folder leaves its notes and the others alone', () async {
    await seed();
    await notes.addFolder(id: 'f2', name: 'viagem');
    final other = await rowOf(database, 'note_folders', 'f2');
    final before = await rowsOf(database, 'notes');

    await notes.renameFolder('f1', name: 'sítio');

    expect(await rowOf(database, 'note_folders', 'f1'), {
      'id': 'f1',
      'name': 'sítio',
      'created_at': savedAt,
      'updated_at': savedLater,
    });
    expect(await rowOf(database, 'note_folders', 'f2'), other);
    expect(await rowsOf(database, 'notes'), before);
  });

  test('deleting a folder takes its notes to the root, as they were', () async {
    await seed();
    await notes.addFolder(id: 'f2', name: 'viagem');
    final inside = await noteSaved('n1');

    await notes.deleteFolder('f1');

    final folders = await rowsOf(database, 'note_folders');
    expect(folders.map((row) => row['id']), ['f2']);
    expect(await noteSaved('n1'), {...inside, 'folder_id': null});
  });
}
