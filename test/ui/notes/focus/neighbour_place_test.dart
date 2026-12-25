import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/notes/focus/neighbour_place.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';

import '../../../support/look/notes_scene.dart';

const NotesPlace _addNote = (spot: NotesSpot.addNote, id: null);

NotesPlace _folder(String id) => (spot: NotesSpot.folder, id: id);

NotesPlace _note(String id) => (spot: NotesSpot.note, id: id);

/// The neighbour of [place] in the book of the scene, or in [book].
NotesPlace _neighbourOf(
  NotesPlace place, {
  NoteBook? book,
  Set<String> folded = const {},
}) {
  return neighbourPlace(
    book ?? notesScene().book,
    foldedFolders: folded,
    place: place,
  );
}

void main() {
  for (final (leaving, next, told) in [
    (_note('moving'), _note('paint'), 'the note below'),
    (_note('paint'), _folder('trip'), 'the folder below'),
    (_note('route'), _note('gifts'), 'the loose note after a folder'),
    (_note('gifts'), _note('recipes'), 'the loose note below'),
    (_note('recipes'), _note('gifts'), 'the one above, for the last'),
    (_folder('archive'), _folder('house'), 'the folder below an empty one'),
    (_folder('house'), _folder('trip'), 'the row after the notes of a folder'),
    (_folder('trip'), _note('gifts'), 'the first loose note after a folder'),
  ]) {
    test('${leaving.id} leads to $told', () {
      expect(_neighbourOf(leaving), next);
    });
  }

  test('the notes of a shut folder are not rows', () {
    expect(_neighbourOf(_folder('house'), folded: {'trip'}), _folder('trip'));
    expect(
      _neighbourOf(_note('gifts'), folded: {'house', 'trip'}),
      _note('recipes'),
    );
    expect(
      _neighbourOf(_folder('trip'), folded: {'house', 'trip'}),
      _note('gifts'),
    );
  });

  test('the neighbour of what is below a shut folder is the folder, and not a '
      'note inside it', () {
    final scene = notesScene().book;
    final book = NoteBook(
      folders: [?scene.findFolder('trip')],
      notes: [...scene.notesOf('trip'), scene.loose.first],
    );

    expect(
      _neighbourOf(_note('gifts'), book: book, folded: {'trip'}),
      _folder('trip'),
    );
  });

  test(
    'the last folder leads to the row above it, and not to its own notes',
    () {
      final scene = notesScene().book;
      final folders = NoteBook(
        folders: scene.folders,
        notes: [...scene.notesOf('house'), ...scene.notesOf('trip')],
      );

      expect(_neighbourOf(_folder('trip'), book: folders), _note('paint'));
    },
  );

  test('without any other row it is + nota', () {
    final scene = notesScene().book;
    final onlyNote = NoteBook(folders: const [], notes: [scene.loose.first]);
    final onlyFolder = NoteBook(
      folders: [?scene.findFolder('house')],
      notes: scene.notesOf('house'),
    );

    expect(_neighbourOf(_note('gifts'), book: onlyNote), _addNote);
    expect(_neighbourOf(_folder('house'), book: onlyFolder), _addNote);
  });
}
