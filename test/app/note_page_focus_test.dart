import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/state/notes_panel_focus_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../support/input/click_on.dart';
import '../support/input/is_with_frame.dart';
import '../support/input/press_tab.dart';
import '../support/input/press_with_shift.dart';
import '../support/look/notes_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_open_note.dart';

const NotesPlace _firstRow = (spot: NotesSpot.folder, id: 'archive');

void main() {
  testWidgets('Tab goes through ‹, ×, the title, the folder, excluir '
      'and the text', (tester) async {
    await pumpOpenNote(tester);
    await tabTo(tester, backPlace);

    final places = [placeInFocus(tester)];
    for (var tab = 0; tab < 5; tab++) {
      await pressTab(tester);
      places.add(placeInFocus(tester));
    }

    expect(places, [
      backPlace,
      closePlace,
      titlePlace,
      folderOfNotePlace,
      deleteOpenPlace,
      textPlace,
    ]);
  }, variant: onWindows);

  testWidgets('Tab and Shift+Tab select the whole title', (tester) async {
    await pumpOpenNote(tester, id: 'moving');
    const whole = TextSelection(baseOffset: 0, extentOffset: 7);

    await tabTo(tester, closePlace);
    await pressTab(tester);
    expect(placeInFocus(tester), titlePlace);
    expect(titleText(tester).selection, whole);

    await pressTab(tester);
    titleText(tester).selection = const TextSelection.collapsed(offset: 2);
    await pressWithShift(tester, LogicalKeyboardKey.tab);
    await tester.pump();
    expect(placeInFocus(tester), titlePlace);
    expect(titleText(tester).selection, whole);
  }, variant: onWindows);

  for (final (name, leave) in [
    ('a click on ‹', (WidgetTester it) => clickOn(it, find.text('‹'))),
    (
      'Enter on ‹',
      (WidgetTester it) async {
        await tabTo(it, backPlace);
        await it.sendKeyEvent(LogicalKeyboardKey.enter);
      },
    ),
    (
      'Esc on the folder',
      (WidgetTester it) async {
        await tabTo(it, folderOfNotePlace);
        await it.sendKeyEvent(LogicalKeyboardKey.escape);
      },
    ),
  ]) {
    testWidgets('$name goes back to the list, with the focus on its first '
        'row, and another Esc closes the panel', (tester) async {
      await pumpOpenNote(tester);

      await leave(tester);
      await tester.pump();
      expect(titleOfList, findsOneWidget);
      expect(placeInFocus(tester), _firstRow);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(notesPanel, findsNothing);
    }, variant: onWindows);
  }

  testWidgets('from a note right to another one the focus goes to the text '
      'of the new one, and Esc on its folder is heard', (tester) async {
    final container = await pumpOpenNote(tester);
    expect(placeInFocus(tester), textPlace);

    container.read(notesPanelProvider.notifier).openNote('recipes');
    await settleLayer(tester);
    expect(titleText(tester).text, notesScene().book.find('recipes')?.title);
    expect(placeInFocus(tester), textPlace);

    await tabTo(tester, folderOfNotePlace);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(titleOfList, findsOneWidget);
  }, variant: onWindows);

  testWidgets('the panel that closes and opens is on the same note, with '
      'nothing said of the saving', (tester) async {
    await pumpOpenNote(tester);
    await tabTo(tester, titlePlace);
    await writeText(tester, 'presentes');

    await clickOn(tester, notesButton);
    await settleLayer(tester);
    await clickOn(tester, notesButton);
    await settleLayer(tester);

    expect(titleText(tester).text, 'presentes');
    expect(placeInFocus(tester), textPlace);
    expect(find.text('salvo'), findsNothing);
    expect(find.text('editando…'), findsNothing);
  }, variant: onWindows);

  testWidgets('a click on the board leaves the note, and the keys are of the '
      'board', (tester) async {
    final container = await pumpOpenNote(tester);

    await tester.tapAt(const Offset(300, 950), kind: PointerDeviceKind.mouse);
    await tester.pump();

    expect(container.read(notesPanelFocusProvider).hasFocus, isFalse);
    expect(isWithFrame(), isTrue);
    expect(titleOfNote, findsOneWidget);
  }, variant: onWindows);
}
