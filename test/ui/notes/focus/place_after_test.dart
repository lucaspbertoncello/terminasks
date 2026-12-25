import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/focus/place_after.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/state/notes_panel_state.dart';

import '../../../support/look/notes_scene.dart';

const NotesPanelState _closed = NotesPanelState();
const NotesPanelState _list = NotesPanelState(isOpen: true);

NotesPanelState _note(String id) => NotesPanelState(isOpen: true, noteId: id);

NotesPanelState _waiting(NotesPrompt prompt) {
  return NotesPanelState(isOpen: true, prompt: prompt);
}

void main() {
  final book = notesScene().book;
  NotesPlace? after(
    NotesPanelState from,
    NotesPanelState to, {
    NoteBook? within,
  }) => placeAfter(from, to, book: within ?? book);

  const addNote = (spot: NotesSpot.addNote, id: null);
  const back = (spot: NotesSpot.back, id: null);

  test('it opens on + nota, or on the way back of the open note', () {
    expect(after(_closed, _list), addNote);
    expect(after(_closed, _note('gifts')), back);
    // Out of the book, the note gives place to the list.
    expect(after(_closed, _note('gone')), addNote);
  });

  test('a note that opens has the focus on its way back, and the list that '
      'comes back on its first row', () {
    expect(after(_list, _note('gifts')), back);
    expect(after(_note('gifts'), _list), (
      spot: NotesSpot.folder,
      id: 'archive',
    ));
    final loose = NoteBook(folders: const [], notes: book.loose);
    expect(after(_note('gifts'), _list, within: loose), (
      spot: NotesSpot.note,
      id: loose.loose.first.id,
    ));
  });

  test('the first row of a book with nothing in it is + nota', () {
    expect(firstRowOf(NoteBook.empty), addNote);
  });

  for (final (prompt, answer, asker) in const [
    (
      NamingFolder(),
      (spot: NotesSpot.folderName, id: null),
      (spot: NotesSpot.addFolder, id: null),
    ),
    (
      NamingFolder(id: 'house'),
      (spot: NotesSpot.folderName, id: 'house'),
      (spot: NotesSpot.renameFolder, id: 'house'),
    ),
    (
      AskingAboutNote('gifts'),
      (spot: NotesSpot.keep, id: 'gifts'),
      (spot: NotesSpot.deleteNote, id: 'gifts'),
    ),
    (
      AskingAboutFolder('house'),
      (spot: NotesSpot.keep, id: 'house'),
      (spot: NotesSpot.deleteFolder, id: 'house'),
    ),
  ]) {
    test('$answer waits for the answer, and then the focus is back in '
        '$asker', () {
      expect(after(_list, _waiting(prompt)), answer);
      expect(after(_waiting(prompt), _list), asker);
    });
  }

  test(
    'a question that is hidden in a shut folder goes back to the folder',
    () {
      NotesPanelState shut(String id, {NotesPrompt? prompt}) {
        return NotesPanelState(
          isOpen: true,
          foldedFolders: {id},
          prompt: prompt,
        );
      }

      const question = AskingAboutNote('moving');
      expect(after(shut('house', prompt: question), shut('house')), (
        spot: NotesSpot.folder,
        id: 'house',
      ));
      // The folder of another note hides nothing of it.
      expect(after(shut('trip', prompt: question), shut('trip')), (
        spot: NotesSpot.deleteNote,
        id: 'moving',
      ));
    },
  );

  test('a question in place of another one takes the focus', () {
    expect(
      after(
        _waiting(const AskingAboutNote('gifts')),
        _waiting(const AskingAboutFolder('house')),
      ),
      (spot: NotesSpot.keep, id: 'house'),
    );
  });

  test('a note that opens while something waits is where the focus goes', () {
    expect(
      after(_waiting(const AskingAboutNote('gifts')), _note('route')),
      back,
    );
  });

  test('a folder that shuts leaves the focus where it is', () {
    const shut = NotesPanelState(isOpen: true, foldedFolders: {'house'});
    expect(after(_list, shut), isNull);
  });
}
