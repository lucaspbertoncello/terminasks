import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';

import '../support/input/click_on.dart';
import '../support/input/press_with_shift.dart';
import '../support/look/notes_scene.dart';
import '../support/notes/notes_list_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_notes_list.dart';
import '../support/pump/pump_open_note.dart';

final Finder _confirm = find.byKey(const ValueKey('confirm'));

/// Asks and answers `excluir` with the keyboard, without waiting for the
/// database.
Future<void> _deleteByKeyboard(WidgetTester tester) async {
  await tabTo(tester, deleteOpenPlace);
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await tester.pump();
  expect(placeInFocus(tester), keepOpenPlace);
  // `excluir` comes before `manter`, which has the focus.
  await pressWithShift(tester, LogicalKeyboardKey.tab);
  await tester.pump();
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await tester.pump();
}

/// The same with the mouse.
Future<void> _deleteByMouse(WidgetTester tester) async {
  await clickOn(tester, noteDelete);
  await tester.pump();
  expect(placeInFocus(tester), keepOpenPlace);
  await clickOn(tester, _confirm);
  await tester.pump();
}

Future<List<Object?>> _savedIds(WidgetTester tester) async {
  return [for (final row in await savedRows(tester, 'notes')) row['id']];
}

void main() {
  for (final (name, delete) in [
    ('the keyboard', _deleteByKeyboard),
    ('the mouse', _deleteByMouse),
  ]) {
    testWidgets('deleted with $name, the note gives place to the list, with '
        'the focus on the first row, and one Esc closes the panel', (
      tester,
    ) async {
      await pumpOpenNote(tester);
      final turn = holdWrites(tester);
      await delete(tester);
      expect(titleOfNote, findsOneWidget);

      // Each change of the focus from here on.
      final focus = notesFocusOf(tester);
      final places = <NotesPlace?>[];
      void follow() => places.add(focus.current);
      FocusManager.instance.addListener(follow);
      addTearDown(() => FocusManager.instance.removeListener(follow));
      turn.complete();
      await waitForWrite(tester);

      expect(await _savedIds(tester), isNot(contains('gifts')));
      expect(titleOfList, findsOneWidget);
      expect(listPart('note:gifts'), findsNothing);
      expect(places, [(spot: NotesSpot.folder, id: 'archive')]);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(notesPanel, findsNothing);
    }, variant: onWindows);
  }

  testWidgets('without folders, the first row does not count the note that '
      'leaves', (tester) async {
    final loose = NoteBook(folders: const [], notes: notesScene().book.loose);
    await pumpOpenNote(tester, book: loose);
    final turn = holdWrites(tester);

    await _deleteByMouse(tester);
    expect(notesFocusOf(tester).awaited.value, (
      spot: NotesSpot.note,
      id: 'recipes',
    ));
    turn.complete();
    await waitForWrite(tester);

    expect(placeInFocus(tester), (spot: NotesSpot.note, id: 'recipes'));
  }, variant: onWindows);

  testWidgets('Esc while it is deleted goes back to the list, and does not '
      'give the focus to the row that leaves', (tester) async {
    final loose = NoteBook(folders: const [], notes: notesScene().book.loose);
    await pumpOpenNote(tester, book: loose);
    final turn = holdWrites(tester);
    await _deleteByMouse(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(listPart('note:gifts'), findsOneWidget);
    expect(placeInFocus(tester), (spot: NotesSpot.note, id: 'recipes'));

    turn.complete();
    await waitForWrite(tester);
    expect(listPart('note:gifts'), findsNothing);
    expect(placeInFocus(tester), (spot: NotesSpot.note, id: 'recipes'));
  }, variant: onWindows);

  testWidgets('a note that leaves with the focus on × leaves it there', (
    tester,
  ) async {
    await pumpOpenNote(tester);
    await tabTo(tester, closePlace);

    await onDatabase(
      tester,
      (database) => database.customUpdate(
        "DELETE FROM notes WHERE id = 'gifts'",
        updates: {database.notesTable},
      ),
    );
    await waitForWrite(tester);

    expect(titleOfList, findsOneWidget);
    expect(placeInFocus(tester), closePlace);
  }, variant: onWindows);

  for (final (name, keep) in [
    ('manter', (WidgetTester it) => clickOn(it, find.text('manter'))),
    ('Esc', (WidgetTester it) => it.sendKeyEvent(LogicalKeyboardKey.escape)),
  ]) {
    testWidgets('$name closes the question, and the focus is on excluir', (
      tester,
    ) async {
      await pumpOpenNote(tester);
      await clickOn(tester, noteDelete);
      await tester.pump();

      await keep(tester);
      await waitForWrite(tester);

      expect(_confirm, findsNothing);
      expect(titleOfNote, findsOneWidget);
      expect(placeInFocus(tester), deleteOpenPlace);
      expect(await _savedIds(tester), contains('gifts'));
    }, variant: onWindows);
  }

  testWidgets('a person who goes to the board while it is deleted keeps the '
      'focus there', (tester) async {
    await pumpOpenNote(tester);
    final turn = holdWrites(tester);
    await _deleteByMouse(tester);
    await tester.tapAt(const Offset(300, 950), kind: PointerDeviceKind.mouse);
    await tester.pump();

    turn.complete();
    await waitForWrite(tester);

    expect(titleOfList, findsOneWidget);
    expect(placeInFocus(tester), isNull);
  }, variant: onWindows);

  testWidgets(
    'closed before the note is deleted, the panel opens on the list',
    (tester) async {
      await pumpOpenNote(tester);
      final turn = holdWrites(tester);
      await _deleteByMouse(tester);
      await clickOn(tester, notesButton);
      await tester.pump();
      turn.complete();
      await waitForWrite(tester);

      await clickOn(tester, notesButton);
      await settleLayer(tester);

      expect(titleOfList, findsOneWidget);
      expect(listPart('note:gifts'), findsNothing);
    },
    variant: onWindows,
  );
}
