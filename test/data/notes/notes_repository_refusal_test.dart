import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/notes/notes_repository.dart';
import 'package:terminasks/domain/notes/new_note.dart';

import '../../support/database/open_in_background.dart';
import '../../support/database/refused_writes.dart';
import '../../support/database/sample_rows.dart';

/// Every write of a note, over the note n1 and the folder f1.
final Map<String, Future<void> Function(NotesRepository notes)> _noteWrites = {
  'a new note': (notes) => notes.add(NewNote(id: 'n2')),
  'writing a note': (notes) => notes.write('n1', title: 'sala'),
  'moving a note': (notes) => notes.move('n1', folderId: null),
  'deleting a note': (notes) => notes.delete('n1'),
};

/// Every write of a folder, over the folder f1.
final Map<String, Future<void> Function(NotesRepository notes)> _folderWrites =
    {
      'a new folder': (notes) => notes.addFolder(id: 'f2', name: 'viagem'),
      'renaming a folder': (notes) => notes.renameFolder('f1', name: 'sítio'),
      'deleting a folder': (notes) => notes.deleteFolder('f1'),
    };

void main() {
  for (final (place, open) in [
    ('in memory', () => AppDatabase(NativeDatabase.memory())),
    ('in the background', openInBackground),
  ]) {
    group(place, () {
      late AppDatabase database;
      late NotesRepository notes;
      late DateTime now;

      setUp(() async {
        database = open();
        addTearDown(database.close);
        now = savedMoment;
        notes = NotesRepository(database, now: () => now);
        await notes.addFolder(id: 'f1', name: 'casa');
        final note = NewNote(id: 'n1', title: 'mudança', body: 'caixas');
        await notes.add(note, folderId: 'f1');
        now = laterMoment;
      });

      Future<List<List<SampleRow>>> everything() async {
        return [
          await rowsOf(database, 'note_folders'),
          await rowsOf(database, 'notes'),
        ];
      }

      Future<void> expectRefused(Future<void> Function() write) async {
        final before = await everything();

        await expectLater(write(), throwsA(isWriteFailure(isDiskFull: false)));

        expect(await everything(), before);
      }

      for (final (table, writes) in [
        ('notes', _noteWrites),
        ('note_folders', _folderWrites),
      ]) {
        for (final MapEntry(key: what, value: write) in writes.entries) {
          test('$what that the database refuses says so', () async {
            await refuseWrites(database, table);

            await expectRefused(() => write(notes));
          });
        }
      }

      for (final (what, title, body) in [
        ('a text of 20001 letters', 'sala', 'a' * 20001),
        ('an empty title', '', 'azul'),
        ('a title of 61 letters', 'a' * 61, 'azul'),
      ]) {
        test('refuses $what, and the note stays as it was', () async {
          await expectRefused(
            () => notes.write('n1', title: title, body: body),
          );
        });
      }

      for (final (what, letter) in [('letters', 'a'), ('emojis', '🌱')]) {
        test('takes a text of 20000 $what', () async {
          await notes.write('n1', body: letter * 20000);

          expect(await notes.textOf('n1'), letter * 20000);
        });
      }

      test('a full disk is said to be one', () async {
        await fillDisk(database);

        await expectLater(
          notes.write('n1', body: 'a' * 20000),
          throwsA(isWriteFailure(isDiskFull: true)),
        );
        expect(await notes.textOf('n1'), 'caixas');
      });
    });
  }
}
