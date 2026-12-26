import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/state/notes_panel_focus_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../support/input/click_on.dart';
import '../support/input/is_with_frame.dart';
import '../support/notes/notes_list_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_notes.dart';

final Finder _titleOfNote = find.text('─ nota', findRichText: true);

// Of the head: a lit folder says the same.
final Finder _newNote = find.byKey(const ValueKey('newNote'));

void main() {
  for (final by in ['a click', 'Enter']) {
    testWidgets('$by on + nota creates a note at the root, opens it and gives '
        'the focus to its title', (tester) async {
      await pumpNotes(
        tester,
        overrides: [newIdProvider.overrideWithValue(() => 'new')],
      );

      if (by == 'Enter') {
        await tabTo(tester, addNotePlace);
        await pressAndWait(tester, LogicalKeyboardKey.enter);
      } else {
        await clickOn(tester, find.text('+ nota'));
        await waitForWrite(tester);
      }

      final saved = await savedRows(tester, 'notes');
      final note = saved.singleWhere((row) => row['id'] == 'new');
      expect(note['folder_id'], isNull);
      expect(note['title'], 'sem título');
      expect(_titleOfNote, findsOneWidget);
      expect(placeInFocus(tester), titlePlace);
    }, variant: onWindows);
  }

  testWidgets('+ nota of a shut folder creates the note in it and opens the '
      'folder', (tester) async {
    final container = await pumpNotes(
      tester,
      overrides: [newIdProvider.overrideWithValue(() => 'new')],
    );
    container.read(notesPanelProvider.notifier).toggleFolder('house');
    await tester.pump();
    await tabTo(tester, (spot: NotesSpot.addNoteIn, id: 'house'));

    await pressAndWait(tester, LogicalKeyboardKey.enter);

    final saved = await savedRows(tester, 'notes');
    final note = saved.singleWhere((row) => row['id'] == 'new');
    expect(note['folder_id'], 'house');
    expect(container.read(notesPanelProvider).foldedFolders, isEmpty);
    expect(_titleOfNote, findsOneWidget);
    expect(placeInFocus(tester), titlePlace);
  }, variant: onWindows);

  testWidgets('two clicks on + nota before the database answers create one '
      'note, which gets the focus on its title', (tester) async {
    await pumpNotes(tester);
    final before = await savedRows(tester, 'notes');
    final turn = holdWrites(tester);

    await clickOn(tester, _newNote);
    await clickOn(tester, _newNote);
    turn.complete();
    await waitForWrite(tester);

    expect(await savedRows(tester, 'notes'), hasLength(before.length + 1));
    expect(_titleOfNote, findsOneWidget);
    expect(placeInFocus(tester), titlePlace);

    // The next one is asked for again.
    await clickOn(tester, find.text('‹'));
    await tester.pump();
    await clickOn(tester, _newNote);
    await waitForWrite(tester);
    expect(await savedRows(tester, 'notes'), hasLength(before.length + 2));
  }, variant: onWindows);

  testWidgets('a note saved after the person went to the board opens and '
      'leaves the focus there', (tester) async {
    final container = await pumpNotes(tester);
    final turn = holdWrites(tester);
    await clickOn(tester, _newNote);
    await tester.pump();

    await tester.tapAt(const Offset(300, 950), kind: PointerDeviceKind.mouse);
    await tester.pump();
    turn.complete();
    await waitForWrite(tester);

    expect(_titleOfNote, findsOneWidget);
    expect(container.read(notesPanelFocusProvider).hasFocus, isFalse);
    expect(isWithFrame(), isTrue);
  }, variant: onWindows);

  testWidgets('a note saved after the panel closed does not open it again', (
    tester,
  ) async {
    await pumpNotes(tester);
    final before = await savedRows(tester, 'notes');
    final turn = holdWrites(tester);
    await clickOn(tester, _newNote);
    await tester.pump();

    await clickOn(tester, notesButton);
    await tester.pump();
    turn.complete();
    await waitForWrite(tester);

    expect(await savedRows(tester, 'notes'), hasLength(before.length + 1));
    expect(notesPanel, findsNothing);
  }, variant: onWindows);
}
