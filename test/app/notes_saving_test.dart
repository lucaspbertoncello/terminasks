import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/panel/note_save_status.dart';
import 'package:terminasks/ui/notes/state/note_writes_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../support/input/click_on.dart';
import '../support/look/notes_scene.dart';
import '../support/notes/notes_list_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_notes_list.dart';
import '../support/pump/pump_writing.dart';

final Finder _state = find.byKey(const ValueKey('state'));

/// Only loose notes, by name: `gifts`, `recipes` and `wine`.
NoteBook _threeLoose() {
  final loose = notesScene().book.loose;
  final date = loose.first.createdAt;
  return NoteBook(
    folders: const [],
    notes: [
      ...loose,
      Note(
        id: 'wine',
        title: 'vinhos',
        folderId: null,
        createdAt: date,
        changedAt: date,
      ),
    ],
  );
}

/// Shows [_threeLoose] with a title of `recipes` that the database refuses, and
/// that takes it before `gifts`.
Future<ProviderContainer> _pumpRenamed(WidgetTester tester) async {
  final container = await pumpNotes(tester, book: _threeLoose());
  await onDatabase(
    tester,
    (database) => database.customStatement(
      "CREATE TRIGGER refusal BEFORE UPDATE ON notes WHEN OLD.id = 'recipes' "
      "BEGIN SELECT RAISE(ABORT, 'refused'); END",
    ),
  );
  container
      .read(noteWritesProvider.notifier)
      .change('recipes', title: 'azeite');
  await tester.pump(const Duration(milliseconds: 700));
  await waitForWrite(tester);
  expect(container.read(noteWritesProvider).status, NoteSaveStatus.failed);
  return container;
}

void main() {
  testWidgets('the head of the note says how the saving goes, and so does the '
      'one of the list', (tester) async {
    final container = await pumpNotes(tester);
    container.read(notesPanelProvider.notifier).openNote('gifts');
    await tester.pump();
    expect(
      find.descendant(of: _state, matching: find.byType(Text)),
      findsNothing,
    );

    container.read(noteWritesProvider.notifier).change('gifts', body: 'um');
    await tester.pump();
    expect(find.text('editando…'), findsOneWidget);

    container.read(notesPanelProvider.notifier).back();
    await waitForWrite(tester);
    expect(find.text('─ notas', findRichText: true), findsOneWidget);
    expect(find.text('salvo'), findsOneWidget);
  }, variant: onWindows);

  testWidgets('the panel that opens again says nothing, but for a refused '
      'text', (tester) async {
    final container = await pumpNotes(tester);
    final writes = container.read(noteWritesProvider.notifier);
    writes.change('gifts', body: 'um');
    await clickOn(tester, notesButton);
    await waitForWrite(tester);
    await clickOn(tester, notesButton);
    await settleLayer(tester);
    expect(find.text('salvo'), findsNothing);

    await refuse(tester, 'notes');
    writes.change('gifts', body: 'um e dois');
    await clickOn(tester, notesButton);
    await waitForWrite(tester);
    await clickOn(tester, notesButton);
    await settleLayer(tester);
    expect(find.text(NoteSaveStatus.failed.text), findsOneWidget);
  }, variant: onWindows);

  testWidgets('a letter of the title leaves the focus where it is', (
    tester,
  ) async {
    final container = await pumpNotes(tester);
    container.read(notesPanelProvider.notifier).openNote('gifts');
    await tester.pump();
    await tabTo(tester, closePlace);

    container.read(noteWritesProvider.notifier).change('gifts', title: 'v');
    await tester.pump();
    await tester.pump();
    expect(find.text('editando…'), findsOneWidget);
    expect(placeInFocus(tester), closePlace);

    await tester.pump(const Duration(milliseconds: 700));
    await waitForWrite(tester);
    expect(find.text('salvo'), findsOneWidget);
    expect(placeInFocus(tester), closePlace);
  }, variant: onWindows);

  testWidgets('back in the list, a title still to be saved is there, in its '
      'place, and the focus is on the first row', (tester) async {
    final container = await pumpNotes(tester, book: _threeLoose());
    container.read(notesPanelProvider.notifier).openNote('gifts');
    await tester.pump();
    final turn = holdWrites(tester);
    container.read(noteWritesProvider.notifier).change('gifts', title: 'z');
    await tester.pump();
    await tabTo(tester, folderOfNotePlace);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.pump();

    double topOf(String id) => tester.getTopLeft(listPart('note:$id')).dy;
    expect(
      find.descendant(of: listPart('note:gifts'), matching: find.text('z')),
      findsOneWidget,
    );
    expect(topOf('gifts'), greaterThan(topOf('wine')));
    expect(placeInFocus(tester), (spot: NotesSpot.note, id: 'recipes'));

    turn.complete();
    await waitForWrite(tester);
    expect(topOf('gifts'), greaterThan(topOf('wine')));
  }, variant: onWindows);

  testWidgets('when the open note goes, the focus is on the first row as the '
      'list shows it', (tester) async {
    final container = await _pumpRenamed(tester);
    container.read(notesPanelProvider.notifier).openNote('wine');
    await waitForWrite(tester);
    expect(isInField(tester), isTrue);

    await onDatabase(
      tester,
      (database) => database.customUpdate(
        "DELETE FROM notes WHERE id = 'wine'",
        updates: {database.notesTable},
      ),
    );
    await waitForWrite(tester);

    expect(listPart('note:wine'), findsNothing);
    expect(placeInFocus(tester), (spot: NotesSpot.note, id: 'recipes'));
  }, variant: onWindows);

  testWidgets('a deleted note leaves the focus on its neighbour as the list '
      'shows it', (tester) async {
    final container = await _pumpRenamed(tester);
    container
        .read(notesPanelProvider.notifier)
        .ask(const AskingAboutNote('wine'));
    await tester.pump();

    await clickOn(tester, listPart('note:wine', 'confirm'));
    await waitForWrite(tester);

    expect(listPart('note:wine'), findsNothing);
    expect(placeInFocus(tester), (spot: NotesSpot.note, id: 'gifts'));
  }, variant: onWindows);
}
