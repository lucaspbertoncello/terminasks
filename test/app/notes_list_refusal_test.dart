import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/state/notes_panel_focus_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../support/input/click_on.dart';
import '../support/input/press_with_shift.dart';
import '../support/notes/notes_list_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_notes_list.dart';

const String _refusal = 'o banco recusou a gravação; a mudança foi desfeita';

/// What the status bar says.
String? _said(WidgetTester tester) {
  return tester.container().read(statusMessageProvider)?.text;
}

/// The status bar says why, for 7 s.
Future<void> _expectToldForSevenSeconds(WidgetTester tester) async {
  expect(_said(tester), _refusal);
  await tester.pump(const Duration(milliseconds: 6900));
  expect(_said(tester), _refusal);
  await tester.pump(const Duration(milliseconds: 100));
  expect(_said(tester), isNull);
}

/// What is saved of the notes, which a refusal leaves as it was.
Future<Object> _book(WidgetTester tester) async {
  return [
    await savedRows(tester, 'note_folders'),
    await savedRows(tester, 'notes'),
  ];
}

void main() {
  for (final (asker, folded) in const [
    (addNotePlace, <String>{}),
    ((spot: NotesSpot.addNoteIn, id: 'house'), {'house'}),
  ]) {
    testWidgets('a refused ${asker.spot.name} leaves the list, with what was '
        'folded, and the focus', (tester) async {
      final container = await pumpNotes(tester);
      for (final folder in folded) {
        container.read(notesPanelProvider.notifier).toggleFolder(folder);
      }
      await tester.pump();
      await refuse(tester, 'notes');
      final before = await _book(tester);
      await tabTo(tester, asker);

      await pressAndWait(tester, LogicalKeyboardKey.enter);

      expect(await _book(tester), before);
      expect(find.text('─ notas', findRichText: true), findsOneWidget);
      expect(placeInFocus(tester), asker);
      expect(container.read(notesPanelProvider).foldedFolders, folded);
      await _expectToldForSevenSeconds(tester);
    }, variant: onWindows);
  }

  for (final (asker, field) in const [
    (addFolderPlace, (spot: NotesSpot.folderName, id: null)),
    (
      (spot: NotesSpot.renameFolder, id: 'house'),
      (spot: NotesSpot.folderName, id: 'house'),
    ),
  ]) {
    testWidgets('a refused name of ${asker.spot.name} leaves the field open, '
        'with what was written, and Enter tries again', (tester) async {
      await pumpNotes(tester);
      await refuse(tester, 'note_folders');
      final before = await _book(tester);
      await tabTo(tester, asker);
      await pressAndWait(tester, LogicalKeyboardKey.enter);
      await writeText(tester, 'compras');

      await pressAndWait(tester, LogicalKeyboardKey.enter);

      expect(await _book(tester), before);
      expect(panelNameText(tester).text, 'compras');
      expect(placeInFocus(tester), field);
      await _expectToldForSevenSeconds(tester);
      await pressAndWait(tester, LogicalKeyboardKey.enter);
      expect(_said(tester), _refusal);
    }, variant: onWindows);
  }

  for (final (asker, table, row) in const [
    (
      (spot: NotesSpot.deleteNote, id: 'gifts'),
      'notes',
      (spot: NotesSpot.note, id: 'gifts'),
    ),
    (
      (spot: NotesSpot.deleteFolder, id: 'house'),
      'note_folders',
      (spot: NotesSpot.folder, id: 'house'),
    ),
  ]) {
    testWidgets('a refused ${asker.spot.name} keeps the row and gives it the '
        'focus back', (tester) async {
      await pumpNotes(tester);
      await refuse(tester, table);
      final before = await _book(tester);
      await tabTo(tester, asker);
      await pressAndWait(tester, LogicalKeyboardKey.enter);
      await pressWithShift(tester, LogicalKeyboardKey.tab);
      await tester.pump();

      await pressAndWait(tester, LogicalKeyboardKey.enter);

      expect(await _book(tester), before);
      expect(listPart('question'), findsNothing);
      expect(placeInFocus(tester), row);
      await _expectToldForSevenSeconds(tester);
    }, variant: onWindows);
  }

  testWidgets('a refused click on + nota leaves the focus out of the panel', (
    tester,
  ) async {
    final container = await pumpNotes(tester);
    await refuse(tester, 'notes');
    // The panel opens with the focus on + nota; this click lets it go.
    await tester.tapAt(blankOfPanel, kind: PointerDeviceKind.mouse);
    await tester.pump();

    await clickOn(tester, find.text('+ nota'));
    await waitForWrite(tester);

    expect(_said(tester), _refusal);
    expect(container.read(notesPanelFocusProvider).hasFocus, isFalse);
  }, variant: onWindows);

  for (final (asker, table) in const [
    (addNotePlace, 'notes'),
    ((spot: NotesSpot.deleteNote, id: 'gifts'), 'notes'),
  ]) {
    testWidgets('a ${asker.spot.name} refused late leaves the focus where the '
        'person took it', (tester) async {
      await pumpNotes(tester);
      await refuse(tester, table);
      await tabTo(tester, asker);
      final turn = holdWrites(tester);
      await pressAndWait(tester, LogicalKeyboardKey.enter);
      if (asker.spot == NotesSpot.deleteNote) {
        await pressWithShift(tester, LogicalKeyboardKey.tab);
        await tester.pump();
        await pressAndWait(tester, LogicalKeyboardKey.enter);
      }

      await tabTo(tester, closePlace);
      turn.complete();
      await waitForWrite(tester);

      expect(_said(tester), _refusal);
      expect(placeInFocus(tester), closePlace);
    }, variant: onWindows);
  }
}
