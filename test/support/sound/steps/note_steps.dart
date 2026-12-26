import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';

import '../../fakes/fake_clipboard.dart';
import '../../input/click_on.dart';
import '../../input/press_with_control.dart';
import '../../input/write_in_note.dart';
import '../../notes/notes_list_scene.dart';
import '../../notes/notes_places.dart';
import '../../pump/pump_choice_list.dart';
import '../../pump/pump_layers.dart';
import '../../pump/pump_link_menu.dart';
import '../../pump/pump_note_links.dart';
import '../../pump/pump_note_page.dart';
import '../../pump/pump_note_reading.dart';
import '../../pump/pump_notes.dart';
import '../../pump/pump_notes_list.dart';
import '../../pump/pump_writing.dart';
import '../moment_acts.dart';
import '../test_moments.dart';

/// The moments of the group `notes` that are of the panel and of its list, in
/// an order in which each one begins where the one before it ended.
final MomentSteps noteListStepsInARow = {
  'notesOpen': MomentStep(press('b')),
  'folderFold': MomentStep(click(folderName('trip'))),
  'folderNew': MomentStep(
    pressKey(LogicalKeyboardKey.enter),
    before: _nameNewFolder,
  ),
  'folderNewEsc': MomentStep(_giveUpFolder, before: _nameNewFolder),
  'noteDeleteAsk': MomentStep(
    click(listPart('note:paint', 'action:delete')),
    before: _goToDelete,
  ),
  'noteDeleteKeep': MomentStep(click(listPart('note:paint', 'keep'))),
  'noteDeleteYes': MomentStep(
    click(listPart('note:paint', 'confirm')),
    before: inOrder([
      _goToDelete,
      click(listPart('note:paint', 'action:delete')),
    ]),
  ),
  'noteNew': MomentStep(click(panelButton('newNote'))),
  'notesClose': MomentStep(escapeKey, before: click(panelButton('back'))),
  'notesCloseButton': MomentStep(
    click(panelButton('close')),
    before: press('b'),
  ),
};

/// The moments of the group `notes` that are of an open note, in an order in
/// which each one begins where the one before it ended.
final MomentSteps notePageStepsInARow = {
  'noteOfCard': MomentStep(click(noteLinkOf('dinner'))),
  'noteBox': MomentStep(click(boxOfLine(3))),
  'noteLink': MomentStep(click(_link)),
  'noteLinkCopy': MomentStep(
    click(linkMenuItem('copy')),
    before: _openMenu(isHeld: false),
  ),
  'noteLinkCopyRefused': MomentStep(
    click(linkMenuItem('copy')),
    before: _openMenu(isHeld: true),
  ),
  'noteLinkPaste': MomentStep(
    pasteInNote('https://casa.example.com/novo'),
    before: selectInNote('elevador'),
  ),
  'noteBoxKey': MomentStep(
    (tester) => pressWithControl(tester, LogicalKeyboardKey.enter),
    before: caretInNote('avisar'),
  ),
  'noteBack': MomentStep(click(panelButton('back'))),
  'noteOpen': MomentStep(click(listPart('note:gifts'))),
  'noteWrite': const MomentStep(_clickAndType),
  'noteMove': MomentStep(click(choiceAt(2)), before: click(noteFolder)),
};

/// Presses Esc.
final MomentAct escapeKey = pressKey(LogicalKeyboardKey.escape);

/// The button [name] at the head of the panel of the notes.
Finder panelButton(String name) {
  return find.descendant(of: notesPanel, matching: find.byKey(ValueKey(name)));
}

/// The name of the folder [id], which folds it.
Finder folderName(String id) => listPart('folder:$id', 'name').first;

/// Writes in the open note, with [word] selected.
MomentAct selectInNote(String word) {
  return (tester) async {
    if (!isInField(tester)) {
      await clickInText(tester, letterPlace(0, 3));
    }
    final text = noteFieldText(tester);
    final start = text.text.indexOf(word);
    expect(start, isNonNegative);
    text.selection = TextSelection(
      baseOffset: start,
      extentOffset: start + word.length,
    );
    await tester.pump();
  };
}

/// Writes in the open note, with the caret before [word].
MomentAct caretInNote(String word) {
  return (tester) async {
    await selectInNote(word)(tester);
    final text = noteFieldText(tester);
    text.selection = TextSelection.collapsed(offset: text.selection.start);
    await tester.pump();
  };
}

/// Pastes [address] where the note is written.
MomentAct pasteInNote(String address) {
  return (tester) {
    FakeClipboard(tester, address);
    return pressWithControl(tester, LogicalKeyboardKey.keyV);
  };
}

final Finder _link = linkCalled('elevador');

final MomentAct _nameNewFolder = inOrder([
  click(panelButton('newFolder')),
  (tester) => writeText(tester, 'contas'),
]);

/// Leaves the name of the new folder, which has to be there.
Future<void> _giveUpFolder(WidgetTester tester) async {
  expect(panelNameField, findsOneWidget);
  await escapeKey(tester);
  await tester.pump();
  expect(panelNameField, findsNothing);
}

/// What deletes a note is on its row only with the focus or the mouse there.
Future<void> _goToDelete(WidgetTester tester) {
  return tabTo(tester, (spot: NotesSpot.deleteNote, id: 'paint'));
}

/// Opens the menu of the link, with a clipboard that another program holds when
/// [isHeld].
MomentAct _openMenu({required bool isHeld}) {
  return (tester) async {
    FakeClipboard(tester).isHeld = isHeld;
    await clickOn(tester, _link, buttons: kSecondaryButton);
  };
}

/// Clicks on a line of the text, which goes to write it, and types a letter.
Future<void> _clickAndType(WidgetTester tester) async {
  await clickInText(tester, letterPlace(1, 3));
  expect(isInField(tester), isTrue);
  await typeInNote(tester, 'a');
  expect(noteFieldText(tester).text, contains('receitasa'));
}
