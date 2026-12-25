import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/notes/book/note_folder.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/board_screen.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/list/notes_list.dart';
import 'package:terminasks/ui/notes/panel/notes_panel.dart';
import 'package:terminasks/ui/shell/status_bar_view.dart';
import 'package:terminasks/ui/window/title_bar.dart';

import '../support/input/press_tab.dart';
import '../support/look/notes_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_notes.dart';
import '../support/tasks/tasks_in_a_row.dart';

final DateTime _aDay = DateTime(2026, 12, 15, 9);

Note _note(String id, {String? folderId}) => Note(
  id: id,
  title: id,
  folderId: folderId,
  createdAt: _aDay,
  changedAt: _aDay,
);

final NoteBook _book = NoteBook(
  folders: [
    for (final id in ['a', 'b']) NoteFolder(id: id, name: id, createdAt: _aDay),
  ],
  notes: [
    _note('in a', folderId: 'a'),
    _note('loose'),
  ],
);

const List<NotesSpot> _ofFolder = [
  NotesSpot.folder,
  NotesSpot.addNoteIn,
  NotesSpot.renameFolder,
  NotesSpot.deleteFolder,
];

const List<NotesSpot> _ofNote = [NotesSpot.note, NotesSpot.deleteNote];

const Map<String, Type> _parts = {
  'top': TitleBar,
  'board': BoardScreen,
  'status': StatusBarView,
  'notes': NotesPanel,
};

/// The part of the window that has the focus.
String _partInFocus(WidgetTester tester) {
  final focused = find.byElementPredicate(
    (element) => element == FocusManager.instance.primaryFocus?.context,
  );
  return _parts.entries
      .singleWhere(
        (part) => find
            .ancestor(of: focused, matching: find.byType(part.value))
            .evaluate()
            .isNotEmpty,
      )
      .key;
}

void main() {
  testWidgets('Tab goes through the bar at the top, the board, the status bar '
      'and the panel, and then back to the top', (tester) async {
    await pumpNotes(
      tester,
      book: _book,
      tasks: tasksInARow(TaskStatus.done, 1),
    );
    // Without the focus anywhere, it starts from the first.
    await tester.tapAt(blankOfPanel);
    await tester.pump();

    final parts = <String>[];
    for (var tab = 0; tab < 100 && parts.length < 5; tab++) {
      await pressTab(tester);
      final part = _partInFocus(tester);
      if (parts.lastOrNull != part) {
        parts.add(part);
      }
    }

    expect(parts, ['top', 'board', 'status', 'notes', 'top']);
  }, variant: onWindows);

  testWidgets('in the panel it goes through the head, each folder with its '
      'notes, and the loose notes', (tester) async {
    await pumpNotes(tester, book: _book);
    expect(placeInFocus(tester), addNotePlace);

    final places = <NotesPlace?>[];
    for (var tab = 0; tab < 14; tab++) {
      await pressTab(tester);
      places.add(placeInFocus(tester));
    }

    expect(places, [
      addFolderPlace,
      closePlace,
      for (final spot in _ofFolder) (spot: spot, id: 'a'),
      for (final spot in _ofNote) (spot: spot, id: 'in a'),
      for (final spot in _ofFolder) (spot: spot, id: 'b'),
      for (final spot in _ofNote) (spot: spot, id: 'loose'),
    ]);
    await pressTab(tester);
    expect(_partInFocus(tester), 'top');
  }, variant: onWindows);

  testWidgets('the first row comes after the head also when the list is '
      'scrolled past it', (tester) async {
    final many = notesScene().many;
    await pumpNotes(tester, book: many, physicalSize: const Size(980, 640));
    await tabTo(tester, closePlace);
    tester.widget<NotesList>(find.byType(NotesList)).controller.jumpTo(200);
    await tester.pump();

    await pressTab(tester);

    expect(placeInFocus(tester), (
      spot: NotesSpot.folder,
      id: many.folders.first.id,
    ));
  }, variant: onWindows);
}
