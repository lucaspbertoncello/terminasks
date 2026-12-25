import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../support/notes/notes_list_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/notes/notes_rename_scene.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_notes.dart';

void main() {
  testWidgets('the field stays until the book brings the new name', (
    tester,
  ) async {
    final books = heldBook();
    await pumpNotes(tester, overrides: [bookFrom(books)]);
    await writeNameOfHouse(tester, 'lar');

    await pressAndWait(tester, LogicalKeyboardKey.enter);
    expect(await savedNameOfHouse(tester), 'lar');
    expect(panelNameText(tester).text, 'lar');
    expect(placeInFocus(tester), fieldOfHouse);

    books.add(sceneWithFolder('house', 'lar'));
    await waitForWrite(tester);

    expect(panelNameField, findsNothing);
    expect(placeInFocus(tester), houseRow);
  }, variant: onWindows);

  testWidgets('a name saved after another field opened does not close it', (
    tester,
  ) async {
    final books = heldBook();
    final container = await pumpNotes(tester, overrides: [bookFrom(books)]);
    await writeNameOfHouse(tester, 'lar');
    await pressAndWait(tester, LogicalKeyboardKey.enter);

    container
        .read(notesPanelProvider.notifier)
        .ask(const NamingFolder(id: 'trip'));
    await tester.pump();
    books.add(sceneWithFolder('house', 'lar'));
    await waitForWrite(tester);

    expect(await savedNameOfHouse(tester), 'lar');
    expect(panelNameText(tester).text, 'viagem de julho');
    expect(placeInFocus(tester), (spot: NotesSpot.folderName, id: 'trip'));
  }, variant: onWindows);

  testWidgets('the folder that the book brings late does not take the focus '
      'from where the person went', (tester) async {
    const NotesPlace paint = (spot: NotesSpot.note, id: 'paint');
    final books = heldBook();
    await pumpNotes(tester, overrides: [bookFrom(books)]);
    await writeNameOfHouse(tester, 'lar');
    await pressAndWait(tester, LogicalKeyboardKey.enter);

    await tabTo(tester, paint);
    books.add(sceneWithFolder('house', 'lar'));
    await waitForWrite(tester);

    expect(panelNameField, findsNothing);
    expect(placeInFocus(tester), paint);
  }, variant: onWindows);

  testWidgets('a name written after Esc and another field opened does not '
      'close that field', (tester) async {
    final container = await pumpNotes(tester);
    await writeNameOfHouse(tester, 'lar');
    final turn = holdWrites(tester);
    await pressAndWait(tester, LogicalKeyboardKey.enter);

    await pressAndWait(tester, LogicalKeyboardKey.escape);
    container
        .read(notesPanelProvider.notifier)
        .ask(const NamingFolder(id: 'trip'));
    await tester.pump();
    turn.complete();
    await waitForWrite(tester);

    expect(await savedNameOfHouse(tester), 'lar');
    expect(panelNameText(tester).text, 'viagem de julho');
    expect(placeInFocus(tester), (spot: NotesSpot.folderName, id: 'trip'));
  }, variant: onWindows);
}
