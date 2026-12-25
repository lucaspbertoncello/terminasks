import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../support/look/notes_scene.dart';
import '../support/notes/notes_list_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/notes/notes_rename_scene.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_notes_list.dart';

void main() {
  testWidgets('the field opens with the name selected, and Enter saves it and '
      'gives the focus to the folder', (tester) async {
    await pumpNotes(tester);
    await tabTo(tester, renameHouse);
    await pressAndWait(tester, LogicalKeyboardKey.enter);
    expect(
      panelNameText(tester).selection,
      const TextSelection(baseOffset: 0, extentOffset: 4),
    );

    await writeText(tester, ' lar ');
    await pressAndWait(tester, LogicalKeyboardKey.enter);

    expect(await savedNameOfHouse(tester), 'lar');
    expect(panelNameField, findsNothing);
    expect(find.text('lar'), findsOneWidget);
    expect(placeInFocus(tester), houseRow);
  }, variant: onWindows);

  testWidgets('Enter on the name as it was closes the field', (tester) async {
    await pumpNotes(tester);
    await tabTo(tester, renameHouse);
    await pressAndWait(tester, LogicalKeyboardKey.enter);

    await pressAndWait(tester, LogicalKeyboardKey.enter);

    expect(panelNameField, findsNothing);
    expect(placeInFocus(tester), houseRow);
  }, variant: onWindows);

  testWidgets('the folder goes to its new place in the order, seen and with '
      'the focus', (tester) async {
    final container = await pumpNotes(
      tester,
      book: notesScene().many,
      physicalSize: const Size(980, 640),
    );
    container
        .read(notesPanelProvider.notifier)
        .ask(const NamingFolder(id: 'f1'));
    await tester.pump();
    await tester.pump();
    await writeText(tester, 'zeladoria');

    await pressAndWait(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(placeInFocus(tester), (spot: NotesSpot.folder, id: 'f1'));
    final list = tester.getRect(
      find.descendant(of: notesPanel, matching: find.byType(Scrollable)),
    );
    final row = tester.getRect(listPart('folder:f1', 'row'));
    expect(row.top, greaterThanOrEqualTo(list.top));
    expect(row.bottom, lessThanOrEqualTo(list.bottom));
    expect(
      row.top,
      greaterThan(tester.getRect(listPart('folder:f9', 'row')).top),
    );
  }, variant: onWindows);

  for (final name in ['', '   ']) {
    testWidgets('Enter on "$name" closes the field without saving, and the '
        'focus goes back to renomear', (tester) async {
      await pumpNotes(tester);
      await writeNameOfHouse(tester, name);

      await pressAndWait(tester, LogicalKeyboardKey.enter);

      expect(panelNameField, findsNothing);
      expect(await savedNameOfHouse(tester), 'casa');
      expect(placeInFocus(tester), renameHouse);
    }, variant: onWindows);
  }

  testWidgets('a click outside leaves the field open, with what was written', (
    tester,
  ) async {
    await pumpNotes(tester);
    await writeNameOfHouse(tester, 'lar');

    await tester.tapAt(blankOfPanel, kind: PointerDeviceKind.mouse);
    await waitForWrite(tester);

    expect(panelNameText(tester).text, 'lar');
    expect(await savedNameOfHouse(tester), 'casa');
  }, variant: onWindows);
}
