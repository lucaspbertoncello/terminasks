import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/notes/book/note_folder.dart';

import '../../../support/oracle/oracle_file.dart';
import '../../../support/oracle/oracle_notes.dart';

void main() {
  final entry = oracleEntries(oracleNoteRules('book')).single;

  test('the folders, the loose notes and those of each folder, as today', () {
    final book = oracleNoteBook(entry);
    final tree = oracleEntries(entry['tree']);

    expect(_ids(book.loose), entry['loose']);
    expect(
      [for (final folder in book.folders) folder.id],
      [for (final folder in tree) folder['id']],
    );
    for (final folder in tree) {
      final id = folder['id'] as String;
      expect(_ids(book.notesOf(id)), folder['notes'], reason: id);
    }
  });

  test('a note of a folder that does not exist is loose, and only that', () {
    final book = oracleNoteBook(entry);

    expect(_ids(book.loose), contains('n7'));
    expect(book.notesOf('f9'), isEmpty);
    expect(book.find('n7')?.folderId, 'f9');
  });

  test('equal names go by creation, and then by id', () {
    final book = NoteBook(
      folders: [
        _folder('f3', 'casa'),
        _folder('f2', 'Casa'),
        _folder('f1', 'casa', hour: 2),
      ],
      notes: [
        _note('n3', 'contas'),
        _note('n2', 'Contas'),
        _note('n1', 'contas', hour: 2),
      ],
    );

    expect([for (final folder in book.folders) folder.id], ['f2', 'f3', 'f1']);
    expect(_ids(book.loose), ['n2', 'n3', 'n1']);
  });

  test('finds a note and a folder by id', () {
    final book = oracleNoteBook(entry);

    expect(book.find('n5')?.title, 'contas');
    expect(book.findFolder('f2')?.name, 'Casa');
    expect(book.find('f2'), isNull);
    expect(book.findFolder('n5'), isNull);
  });

  test('a book is empty only with neither notes nor folders', () {
    final folders = NoteBook(folders: [_folder('f1', 'a')], notes: const []);
    final notes = NoteBook(folders: const [], notes: [_note('n1', 'a')]);

    expect(
      [
        for (final book in [NoteBook.empty, folders, notes])
          (book.isEmpty, book.hasNotes),
      ],
      [(true, false), (false, false), (false, true)],
    );
  });

  test('its lists cannot be changed', () {
    final book = oracleNoteBook(entry);

    expect(book.folders.clear, throwsUnsupportedError);
    expect(book.loose.clear, throwsUnsupportedError);
    expect(book.notesOf('f1').clear, throwsUnsupportedError);
    expect(book.notesOf('f9').clear, throwsUnsupportedError);
  });
}

List<String> _ids(List<Note> notes) => [for (final note in notes) note.id];

NoteFolder _folder(String id, String name, {int hour = 1}) {
  return NoteFolder(id: id, name: name, createdAt: _at(hour));
}

Note _note(String id, String title, {int hour = 1}) {
  return Note(
    id: id,
    title: title,
    folderId: null,
    createdAt: _at(hour),
    changedAt: _at(hour),
  );
}

DateTime _at(int hour) => DateTime.utc(2026, 12, 25, hour);
