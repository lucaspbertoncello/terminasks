import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/notes/book/note_folder.dart';

void main() {
  final born = DateTime.utc(2026, 12, 24);
  final changed = DateTime.utc(2026, 12, 25);
  final folder = NoteFolder(id: 'f1', name: 'casa', createdAt: born);

  Note note(String id, String title, {String? folderId}) {
    return Note(
      id: id,
      title: title,
      folderId: folderId,
      createdAt: born,
      changedAt: changed,
    );
  }

  final first = note('n1', 'ata');
  final second = note('n2', 'mala');
  final inside = note('n3', 'contas', folderId: 'f1');
  final book = NoteBook(folders: [folder], notes: [first, second, inside]);

  test('a title being written changes the name and the place of a note', () {
    final typed = book.withTitles({'n1': ' Zebra '});

    expect(typed.loose, [second, note('n1', 'Zebra')]);
    expect(typed.notesOf('f1'), [inside]);
    expect(typed.folders, [folder]);
  });

  test('a title that was erased reads as no title', () {
    final typed = book.withTitles({'n3': '  '});

    expect(typed.find('n3'), note('n3', 'sem título', folderId: 'f1'));
  });

  test('an id that does not exist changes nothing', () {
    expect(book.withTitles({'n9': 'outro'}), book);
  });

  test('two books with the same things in another order are equal', () {
    final other = NoteBook(folders: [folder], notes: [inside, second, first]);

    expect(other, book);
    expect(other.hashCode, book.hashCode);
  });

  test('a note or a folder apart makes another book', () {
    for (final other in [
      NoteBook(folders: [folder], notes: [first, second]),
      NoteBook(folders: const [], notes: [first, second, inside]),
      NoteBook(folders: [folder], notes: [first, second, note('n3', 'x')]),
      NoteBook(
        folders: [NoteFolder(id: 'f1', name: 'viagem', createdAt: born)],
        notes: [first, second, inside],
      ),
    ]) {
      expect(other, isNot(book));
    }
  });
}
