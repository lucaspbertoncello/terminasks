import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/notes/list/notes_list.dart';

import '../support/input/click_on.dart';
import '../support/notes/notes_list_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/notes/scene_books.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_open_note.dart';

final Finder _newNote = find.byKey(const ValueKey('newNote'));

/// Creates the note `new` with `+ nota`, whose book is still to come.
Future<StreamController<NoteBook>> _create(WidgetTester tester) async {
  final books = heldBook();
  await pumpNotes(
    tester,
    overrides: [bookFrom(books), newIdProvider.overrideWithValue(() => 'new')],
  );
  await clickOn(tester, _newNote);
  await waitForWrite(tester);
  return books;
}

void main() {
  testWidgets(
    'a new note leaves the list until the book has it, and then opens '
    'with sem título selected',
    (tester) async {
      final books = await _create(tester);
      expect(find.byType(NotesList), findsOneWidget);
      expect(titleOfNote, findsNothing);
      expect(placeInFocus(tester), isNull);

      books.add(sceneWithNew('new'));
      await settleLayer(tester);

      expect(titleOfNote, findsOneWidget);
      expect(placeInFocus(tester), titlePlace);
      expect(titleText(tester).text, 'sem título');
      expect(
        titleText(tester).selection,
        const TextSelection(baseOffset: 0, extentOffset: 10),
      );
    },
    variant: onWindows,
  );

  testWidgets('it does not take the focus from who left for the board', (
    tester,
  ) async {
    final books = await _create(tester);
    await tester.tapAt(const Offset(300, 950), kind: PointerDeviceKind.mouse);
    await tester.pump();

    books.add(sceneWithNew('new'));
    await settleLayer(tester);

    expect(titleOfNote, findsOneWidget);
    expect(placeInFocus(tester), isNull);
  }, variant: onWindows);

  testWidgets('saved with another note already open, it gets the focus and the '
      'selection when the book has it', (tester) async {
    final books = heldBook();
    await pumpNotes(
      tester,
      overrides: [
        bookFrom(books),
        newIdProvider.overrideWithValue(() => 'new'),
      ],
    );
    final turn = holdWrites(tester);
    await clickOn(tester, _newNote);
    await tester.pump();
    await clickOn(tester, find.text('ideias de presente'));
    await settleLayer(tester);
    expect(placeInFocus(tester), titlePlace);

    turn.complete();
    await waitForWrite(tester);
    expect(find.byType(NotesList), findsOneWidget);
    books.add(sceneWithNew('new'));
    await settleLayer(tester);

    expect(placeInFocus(tester), titlePlace);
    expect(
      titleText(tester).selection,
      const TextSelection(baseOffset: 0, extentOffset: 10),
    );
  }, variant: onWindows);

  testWidgets('the next note that opens has nothing selected', (tester) async {
    final books = await _create(tester);
    books.add(sceneWithNew('new'));
    await settleLayer(tester);

    await clickOn(tester, find.text('‹'));
    await settleLayer(tester);
    await clickOn(tester, find.text('ideias de presente'));
    await settleLayer(tester);

    expect(placeInFocus(tester), titlePlace);
    expect(titleText(tester).selection.isCollapsed, isTrue);
  }, variant: onWindows);
}
