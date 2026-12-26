import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../input/add_mouse.dart';
import '../input/person.dart';
import '../input/turn_wheel.dart';
import '../look/notes_scene.dart';
import '../look/today_look.dart';
import '../notes/notes_list_scene.dart';
import '../tasks/tasks_in_a_row.dart';
import 'pump_day.dart';
import 'pump_layers.dart';
import 'pump_note_page.dart';
import 'pump_note_reading.dart';
import 'pump_notes.dart';
import 'pump_notes_list.dart';
import 'pump_writing.dart';

typedef _Way = Future<void> Function(Person person);

/// How to go from the open list of notes to each state of `notes_look.json`.
/// The states of what is under the mouse stop before it is there.
final Map<String, _Way> _ways = {
  for (final state in ['list', 'listEmpty', 'listLoose', 'listScrolled'])
    state: (_) async {},
  'listShut': (it) async {
    await it.click(_nameOf('folder:house'));
    // With the focus in it, a folder shows its buttons and not its count.
    await it.clickAt(blankOfPanel);
  },
  'newFolder': (it) => it.click(find.byKey(const ValueKey('newFolder'))),
  'renameFolder': (it) => _clickOnButton(it, 'folder:house', 'rename'),
  'askNote': (it) => _clickOnButton(it, 'note:paint', 'delete'),
  'askFolder': (it) => _clickOnButton(it, 'folder:house', 'delete'),
  'askFolderEmpty': (it) => _clickOnButton(it, 'folder:archive', 'delete'),
  for (final state in ['note', 'noteSmallest', 'noteHover']) state: _openMoving,
  for (final state in ['noteEditing', 'editingHover'])
    state: (it) async {
      await _openMoving(it);
      await it.press(LogicalKeyboardKey.enter);
    },
  'noteEmpty': (it) => it.click(_nameOf('note:packing')),
  'noteHint': (it) async {
    await it.click(_nameOf('note:packing'));
    await it.press(LogicalKeyboardKey.escape);
  },
  'noteLong': (it) async {
    await it.click(_nameOf('note:paint'));
    final place = it.tester.getCenter(noteTextPlace);
    await turnWheel(it.tester, place, const Offset(0, 300));
  },
  'noteLongEditing': (it) async {
    await it.click(_nameOf('note:paint'));
    // By the keyboard, the text would go to its end.
    final corner = it.tester.getTopLeft(noteTextPlace);
    await it.clickAt(corner + letterPlace(0, 3));
  },
  for (final state in ['noteFolders', 'foldersHover'])
    state: (it) async {
      await _openMoving(it);
      await it.click(noteFolder);
    },
  'noteManyFolders': (it) async {
    await it.click(_nameOf('note:m1'));
    await it.click(noteFolder);
  },
  for (final state in ['noteAsk', 'askHover'])
    state: (it) async {
      await _openMoving(it);
      await it.click(noteDelete);
    },
  'titleFocused': (it) async {
    await _openMoving(it);
    await it.click(noteTitle);
  },
  'stateEditing': (it) async {
    await _openMoving(it);
    await it.click(noteTitle);
    await it.leave();
    await writeText(it.tester, 'mudanças');
  },
  'stateFailed': _failToSave,
  'stateFailedInList': (it) async {
    await _failToSave(it);
    await it.click(find.byKey(const ValueKey('back')));
  },
  for (final state in ['linkMenu', 'linkMenuHover'])
    state: (it) async {
      await _openMoving(it);
      await it.click(linkCalled('elevador'), buttons: kSecondaryButton);
    },
  'hover': (_) async {},
};

/// The states of `notes_look.json` that this app has a way to.
final Set<String> statesOfNotes = _ways.keys.toSet();

/// The name of the note or of the folder [row], and not of the notes in it.
Finder _nameOf(String row) => _inRow(row, 'name');

Finder _inRow(String row, String part) {
  final isFolder = row.startsWith('folder:');
  return find.descendant(
    of: isFolder ? listPart(row, 'row') : listPart(row),
    matching: listPart(part),
  );
}

/// The button [name] of the [row] is only there with the mouse over it.
Future<void> _clickOnButton(Person person, String row, String name) async {
  await person.pointAt(_nameOf(row));
  await person.click(_inRow(row, 'action:$name'));
}

Future<void> _openMoving(Person person) => person.click(_nameOf('note:moving'));

Future<void> _failToSave(Person person) async {
  await _openMoving(person);
  await refuse(person.tester, 'notes');
  await person.click(noteTitle);
  await writeText(person.tester, 'mudanças');
  await letSave(person.tester);
}

/// The notes that today's app had in [state], and their texts.
({NoteBook book, Map<String, String> bodies}) _notesOf(String state) {
  final scene = notesScene();
  return (
    book: switch (state) {
      'listEmpty' => NoteBook.empty,
      'listLoose' => NoteBook(folders: const [], notes: scene.book.loose),
      'listScrolled' || 'noteManyFolders' => scene.many,
      _ => scene.book,
    },
    bodies: {
      ...scene.bodies,
      if (state.startsWith('noteLong')) 'paint': scene.long,
    },
  );
}

/// Shows the whole app on the board, with what today's app had in [state] of
/// `notes_look.json`, and goes to it as a person does, by the mouse and the
/// keyboard. The window is the measured one, or [window], with [pixelRatio]
/// physical pixels in each logical one.
///
/// Gives the mouse, which was left away from everything.
Future<TestGesture> goToNotes(
  WidgetTester tester,
  String state, {
  Tone tone = Tone.dark,
  Size? window,
  double pixelRatio = 1,
}) async {
  final look = TodayLook.read(state, file: 'notes_look.json');
  final (:book, :bodies) = _notesOf(state);
  final now = notesScene().now;
  await pumpDay(
    tester,
    // A card and its column have a title, as an open note has.
    tasks: [
      for (final status in TaskStatus.values)
        ...tasksInARow(status, 1, name: status.code),
    ],
    book: book,
    bodies: bodies,
    readNow: () => now,
    tone: tone,
    physicalSize: (window ?? look.window) * pixelRatio,
    pixelRatio: pixelRatio,
  );
  final mouse = await addMouse(tester);
  final person = Person(tester, mouse);
  await person.click(notesButton);
  await _ways[state]!(person);
  if (state != 'stateEditing') {
    await person.leave();
  }
  return mouse;
}
