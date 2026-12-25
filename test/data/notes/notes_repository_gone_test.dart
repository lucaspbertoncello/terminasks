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

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    now = savedMoment;
    notes = NotesRepository(database, now: () => now);
    await notes.addFolder(id: 'f1', name: 'casa');
    await notes.add(NewNote(id: 'n1'), folderId: 'f1');
    now = laterMoment;
  });

  Future<List<List<SampleRow>>> everything() async {
    return [
      await rowsOf(database, 'note_folders'),
      await rowsOf(database, 'notes'),
    ];
  }

  test('a note for a folder that is gone is born at the root', () async {
    await notes.add(NewNote(id: 'n2'), folderId: 'gone');

    expect((await rowOf(database, 'notes', 'n2'))['folder_id'], isNull);
  });

  test('a note moved to a folder that is gone goes to the root', () async {
    await notes.move('n1', folderId: 'gone');

    expect((await rowOf(database, 'notes', 'n1'))['folder_id'], isNull);
  });

  for (final (what, change) in <(String, Future<void> Function())>[
    ('a title late for a note', () => notes.write('gone', title: 'sala')),
    ('a text late for a note', () => notes.write('gone', body: 'azul')),
    ('moving a note', () => notes.move('gone', folderId: 'f1')),
    ('deleting a note', () => notes.delete('gone')),
    ('renaming a folder', () => notes.renameFolder('gone', name: 'sala')),
    ('deleting a folder', () => notes.deleteFolder('gone')),
  ]) {
    test('$what that is gone writes nothing', () async {
      final before = await everything();

      await change();

      expect(await everything(), before);
    });
  }
}
