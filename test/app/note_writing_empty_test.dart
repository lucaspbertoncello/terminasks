import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/ui/notes/state/note_text_provider.dart';
import 'package:terminasks/ui/notes/text/note_hint.dart';

import '../support/input/click_on.dart';
import '../support/input/press_tab.dart';
import '../support/input/write_in_note.dart';
import '../support/look/shown_lines.dart';
import '../support/notes/notes_list_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_note_text.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_notes_list.dart';
import '../support/pump/pump_open_note.dart';
import '../support/pump/pump_writing.dart';

void main() {
  testWidgets('an empty note of the list opens to be written', (tester) async {
    await pumpNotes(tester);

    await clickOn(tester, listPart('note:packing', 'name'));
    await settleLayer(tester);

    expect(isInField(tester), isTrue);
    expect(find.byType(NoteHint), findsNothing);
  }, variant: onWindows);

  for (final (name, body) in [('spaces', '  '), ('empty lines', '\n \n')]) {
    testWidgets('so does one with only $name', (tester) async {
      await pumpNoteText(tester, body);

      expect(isInField(tester), isTrue);
      expect(noteFieldText(tester).text, body);
    }, variant: onWindows);
  }

  for (final (name, hasLeft) in [
    ('is written then', false),
    ('leaves the focus where the person took it', true),
  ]) {
    testWidgets('one whose text comes late $name', (tester) async {
      final text = Completer<String?>();
      await pumpOpenNote(
        tester,
        overrides: [noteTextProvider.overrideWith((_, _) => text.future)],
      );
      expect(noteField, findsNothing);
      if (hasLeft) {
        await tabTo(tester, titlePlace);
      }

      text.complete('');
      await settleLayer(tester);

      expect(noteField, findsOneWidget);
      expect(isInField(tester), !hasLeft);
      expect(placeInFocus(tester), hasLeft ? titlePlace : null);
    }, variant: onWindows);
  }

  testWidgets('with the panel that opens again it is read, with its hint, and '
      'Enter writes', (tester) async {
    await pumpOpenNote(tester, id: 'packing');
    expect(isInField(tester), isTrue);

    await clickOn(tester, notesButton);
    await settleLayer(tester);
    await clickOn(tester, notesButton);
    await settleLayer(tester);
    expect(
      shownTexts(tester).single.text.toPlainText(),
      'vazia. clique aqui ou aperte enter para escrever.',
    );
    expect(placeInFocus(tester), textPlace);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(isInField(tester), isTrue);
  }, variant: onWindows);

  testWidgets('Esc in it shows the hint of the reading', (tester) async {
    await pumpOpenNote(tester, id: 'packing');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(titleOfNote, findsOneWidget);
    expect(find.byType(NoteHint), findsOneWidget);
    expect(placeInFocus(tester), textPlace);
  }, variant: onWindows);

  testWidgets('a new note has the focus on its title, with the text ready to '
      'be written', (tester) async {
    await pumpNotes(
      tester,
      overrides: [newIdProvider.overrideWithValue(() => 'new')],
    );
    await clickOn(tester, find.byKey(const ValueKey('newNote')));
    await waitForWrite(tester);
    await settleLayer(tester);
    expect(placeInFocus(tester), titlePlace);
    expect(noteField, findsOneWidget);

    await clickInText(tester, const Offset(200, 300));
    expect(isInField(tester), isTrue);
    await typeInNote(tester, 'um');
    await letSave(tester);
    final rows = await savedRows(tester, 'notes');
    expect(rows.singleWhere((row) => row['id'] == 'new')['body'], 'um');
  }, variant: onWindows);

  testWidgets('Tab from the title of a new note reaches its text, and Esc in '
      'the title reads it', (tester) async {
    await pumpNotes(tester);
    await clickOn(tester, find.byKey(const ValueKey('newNote')));
    await waitForWrite(tester);
    await settleLayer(tester);

    for (var tab = 0; tab < 3; tab++) {
      await pressTab(tester);
    }
    expect(isInField(tester), isTrue);

    await tabTo(tester, titlePlace);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(noteTextPlace, findsOneWidget);
    expect(find.byType(NoteHint), findsOneWidget);
    expect(placeInFocus(tester), textPlace);
  }, variant: onWindows);
}
