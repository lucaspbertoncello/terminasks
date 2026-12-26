import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/focus/notes_focus.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';

import '../input/press_tab.dart';

/// `+ nota` of the head of the panel.
const NotesPlace addNotePlace = (spot: NotesSpot.addNote, id: null);

/// `+ pasta` of the head of the panel.
const NotesPlace addFolderPlace = (spot: NotesSpot.addFolder, id: null);

/// `×`.
const NotesPlace closePlace = (spot: NotesSpot.close, id: null);

/// `‹`.
const NotesPlace backPlace = (spot: NotesSpot.back, id: null);

/// The title of the open note.
const NotesPlace titlePlace = (spot: NotesSpot.title, id: null);

/// The text of the open note.
const NotesPlace textPlace = (spot: NotesSpot.text, id: null);

/// The button of the folder of the open note.
const NotesPlace folderOfNotePlace = (spot: NotesSpot.folderOfNote, id: null);

/// `excluir` of the open note.
const NotesPlace deleteOpenPlace = (spot: NotesSpot.deleteOpenNote, id: null);

/// `manter` of the question about the open note.
const NotesPlace keepOpenPlace = (spot: NotesSpot.keep, id: null);

/// Who gives the focus in the panel.
NotesFocusState notesFocusOf(WidgetTester tester) {
  return tester.state<NotesFocusState>(find.byType(NotesFocus));
}

/// What has the focus in the panel, or null when none of its places has.
NotesPlace? placeInFocus(WidgetTester tester) => notesFocusOf(tester).current;

/// Presses Tab until [place] has the focus.
Future<void> tabTo(WidgetTester tester, NotesPlace place) async {
  for (var tab = 0; tab < 100 && placeInFocus(tester) != place; tab++) {
    await pressTab(tester);
  }
  expect(placeInFocus(tester), place);
}
