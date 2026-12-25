import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/list/notes_list.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../support/input/click_on.dart';
import '../support/input/press_tab.dart';
import '../support/input/press_with_shift.dart';
import '../support/look/notes_scene.dart';
import '../support/notes/notes_list_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_notes_list.dart';

const NotesPlace _house = (spot: NotesSpot.folder, id: 'house');

/// The name of the folder `casa`, which folds it.
final Finder _nameOfHouse = listPart('folder:house', 'name').first;

void main() {
  testWidgets('a click that folds a folder gives it the focus, also from a '
      'note inside it, and saves nothing', (tester) async {
    await pumpNotes(tester);
    final before = await savedRows(tester, 'notes');
    await tabTo(tester, (spot: NotesSpot.note, id: 'moving'));

    await clickOn(tester, _nameOfHouse);
    await waitForWrite(tester);

    expect(listPart('note:moving'), findsNothing);
    expect(placeInFocus(tester), _house);
    expect(await savedRows(tester, 'notes'), before);

    await clickOn(tester, _nameOfHouse);
    await waitForWrite(tester);
    expect(listPart('note:moving'), findsOneWidget);
    expect(placeInFocus(tester), _house);
  }, variant: onWindows);

  testWidgets('folding closes the question about a note of the folder, and '
      'Esc then closes the panel', (tester) async {
    final container = await pumpNotes(tester);
    container
        .read(notesPanelProvider.notifier)
        .ask(const AskingAboutNote('moving'));
    await tester.pump();

    await clickOn(tester, _nameOfHouse);
    await tester.pump();

    expect(container.read(notesPanelProvider).prompt, isNull);
    expect(placeInFocus(tester), _house);
    await pressAndWait(tester, LogicalKeyboardKey.escape);
    expect(notesPanel, findsNothing);
  }, variant: onWindows);

  testWidgets('folding another folder leaves the question open', (
    tester,
  ) async {
    final container = await pumpNotes(tester);
    container
        .read(notesPanelProvider.notifier)
        .ask(const AskingAboutNote('route'));
    await tester.pump();

    await clickOn(tester, _nameOfHouse);
    await tester.pump();

    expect(
      container.read(notesPanelProvider).prompt,
      const AskingAboutNote('route'),
    );
    expect(listPart('question'), findsOneWidget);
  }, variant: onWindows);

  testWidgets('the folded folders are kept when the panel closes and opens', (
    tester,
  ) async {
    await pumpNotes(tester);
    await clickOn(tester, _nameOfHouse);
    await tester.pump();

    await clickOn(tester, notesButton);
    await tester.pump();
    await clickOn(tester, notesButton);
    await settleLayer(tester);

    expect(listPart('folder:house'), findsOneWidget);
    expect(listPart('note:moving'), findsNothing);
  }, variant: onWindows);

  testWidgets('a click on a folder cut by the edge scrolls nothing, and Tab '
      'back to it shows it whole', (tester) async {
    final many = notesScene().many;
    final id = many.folders.first.id;
    final NotesPlace first = (spot: NotesSpot.folder, id: id);
    await pumpNotes(tester, book: many, physicalSize: const Size(980, 640));
    final list = find.byType(NotesList);
    final scroll = tester.widget<NotesList>(list).controller.position;
    final top = tester.getRect(list).top;
    final name = find.text(many.folders.first.name);
    // Half of its row is above the list.
    scroll.jumpTo(tester.getCenter(name).dy - top);
    await tester.pump();
    final cut = scroll.pixels;

    await tester.tapAt(
      Offset(tester.getCenter(name).dx, top + 8),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(placeInFocus(tester), first);
    expect(tester.container().read(notesPanelProvider).foldedFolders, {id});
    expect(scroll.pixels, cut);

    await pressTab(tester);
    scroll.jumpTo(cut);
    await tester.pump();
    await pressWithShift(tester, LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(placeInFocus(tester), first);
    expect(tester.getRect(name).center.dy, greaterThan(top + 16));
    expect(scroll.pixels, lessThan(cut));
  }, variant: onWindows);
}
