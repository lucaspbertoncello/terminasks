import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/notes/notes_repository.dart';
import 'package:terminasks/domain/notes/book/note.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/notes/book/note_folder.dart';
import 'package:terminasks/domain/notes/new_note.dart';

import '../../support/database/change_in_the_middle.dart';
import '../../support/database/open_in_background.dart';
import '../../support/database/sample_rows.dart';

void main() {
  for (final (place, open) in [
    ('in memory', NativeDatabase.memory),
    ('in the background', executorInBackground),
  ]) {
    test('a change in the middle of a read never gives a mixture, '
        '$place', () async {
      final middle = ChangeInTheMiddle('FROM "note_folders"');
      final database = AppDatabase(open().interceptWith(middle));
      addTearDown(database.close);
      final notes = NotesRepository(database, now: () => savedMoment);
      final after = NoteBook(
        folders: [NoteFolder(id: 'f1', name: 'casa', createdAt: savedMoment)],
        notes: [
          Note(
            id: 'n1',
            title: 'mudança',
            folderId: 'f1',
            createdAt: savedMoment,
            changedAt: savedMoment,
          ),
        ],
      );
      final added = Completer<void>();
      middle.ask = () {
        added.complete(
          database.transaction(() async {
            await notes.addFolder(id: 'f1', name: 'casa');
            final note = NewNote(id: 'n1', title: 'mudança');
            await notes.add(note, folderId: 'f1');
          }),
        );
        // Time for the change to get in, if nothing holds it.
        return pumpEventQueue();
      };

      final seen = <NoteBook>[];
      await for (final book in notes.watchBook()) {
        seen.add(book);
        if (book == after) {
          break;
        }
      }
      await added.future;

      expect(seen, [NoteBook.empty, after]);
    });
  }
}
