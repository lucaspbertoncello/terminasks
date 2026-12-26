import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/state/last_book_provider.dart';
import 'package:terminasks/ui/notes/state/note_text_provider.dart';
import 'package:terminasks/ui/notes/state/note_writes_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/notes/text/note_reading.dart';
import 'package:terminasks/ui/notes/text/note_reading_line.dart';
import 'package:terminasks/ui/notes/text/note_text_view.dart';

import '../support/input/add_mouse.dart';
import '../support/input/click_on.dart';
import '../support/input/cursor_of_mouse.dart';
import '../support/look/notes_scene.dart';
import '../support/look/shown_lines.dart';
import '../support/motion/watch_builds.dart';
import '../support/notes/notes_list_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/notes/scene_books.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_note_reading.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_open_note.dart';

/// Clicks on the box of the line [line] of the note.
Future<void> _turn(WidgetTester tester, int line) async {
  await tester.tapAt(letterAt(tester, line, 1), kind: PointerDeviceKind.mouse);
  await tester.pump();
}

/// The first three letters of the line [line] of the note.
String _mark(WidgetTester tester, int line) {
  return shownTexts(tester)[line].text.toPlainText().substring(0, 3);
}

final Finder _lastLine = find.byType(NoteReadingLine).last;

String? _waitingText(ProviderContainer container, String id) {
  return container.read(noteWritesProvider.notifier).waiting(id)?.body;
}

void main() {
  final body = notesScene().bodies['moving']!;
  final turned = body.replaceFirst('[ ] avisar', '[x] avisar');

  testWidgets('a box that turns is saved 700 ms later, and nothing else of the '
      'text changes', (tester) async {
    await pumpOpenNote(tester, id: 'moving');

    await _turn(tester, 3);
    expect(_mark(tester, 3), '[x]');
    expect(find.text('editando…'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 700));
    await waitForWrite(tester);

    final rows = await savedRows(tester, 'notes');
    final note = rows.singleWhere((row) => row['id'] == 'moving');
    expect(note['body'], turned);
    expect(note['title'], 'mudança');
  }, variant: onWindows);

  testWidgets('the note that closes and opens has the box turned, also before '
      'the database has it', (tester) async {
    await pumpOpenNote(tester, id: 'moving');
    final turn = holdWrites(tester);
    await _turn(tester, 3);

    for (var time = 0; time < 2; time++) {
      await clickOn(tester, notesButton);
      await settleLayer(tester);
      await clickOn(tester, notesButton);
      await settleLayer(tester);
      expect(_mark(tester, 3), '[x]');
      expect(_mark(tester, 4), '[ ]');

      // Then with the database having it.
      if (!turn.isCompleted) {
        turn.complete();
      }
      await waitForWrite(tester);
    }
  }, variant: onWindows);

  testWidgets('each letter of the title makes nothing of the text again', (
    tester,
  ) async {
    await pumpOpenNote(tester, id: 'moving');
    await tabTo(tester, titlePlace);

    final built = watchBuilds();
    await writeText(tester, 'mudanças');

    expect(built, contains(noteTitle.evaluate().single.widget.runtimeType));
    expect(
      built.intersection({NoteTextView, NoteReading, NoteReadingLine}),
      isEmpty,
    );
    await tester.pump(const Duration(milliseconds: 700));
    await waitForWrite(tester);
  }, variant: onWindows);

  testWidgets('a text that comes after another note opened does not show in '
      'that one', (tester) async {
    final texts = {
      'gifts': Completer<String?>(),
      'recipes': Completer<String?>(),
    };
    final container = await pumpOpenNote(
      tester,
      overrides: [noteTextProvider.overrideWith((_, id) => texts[id]!.future)],
    );
    container.read(notesPanelProvider.notifier).openNote('recipes');
    await settleLayer(tester);

    texts['gifts']!.complete('de um');
    await settleLayer(tester);
    expect(shownTexts(tester), isEmpty);

    texts['recipes']!.complete('de outro');
    await settleLayer(tester);
    expect(shownTexts(tester).single.text.toPlainText(), 'de outro');
  }, variant: onWindows);

  testWidgets('while the text has not come, a click there writes nothing', (
    tester,
  ) async {
    final container = await pumpOpenNote(
      tester,
      overrides: [
        noteTextProvider.overrideWith((_, _) => Completer<String?>().future),
      ],
    );

    await tester.tapAt(
      tester.getTopLeft(noteTextPlace) + const Offset(30, 30),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();

    expect(_waitingText(container, 'gifts'), isNull);
    expect(find.text('editando…'), findsNothing);
  }, variant: onWindows);

  testWidgets('a note that has left the book writes nothing over itself', (
    tester,
  ) async {
    final books = heldBook();
    final container = await pumpOpenNote(
      tester,
      id: 'moving',
      overrides: [bookFrom(books)],
    );
    books.add(sceneWithout('moving'));
    // The book comes, and no frame yet.
    await tester.idle();
    expect(container.read(lastBookProvider)?.find('moving'), isNull);
    expect(find.byType(NoteReading), findsOneWidget);

    await tester.tapAt(letterAt(tester, 3, 1), kind: PointerDeviceKind.mouse);
    await tester.pump();

    expect(_waitingText(container, 'moving'), isNull);
  }, variant: onWindows);

  testWidgets('the void under a short text is of the text too', (tester) async {
    await pumpOpenNote(tester);
    final foot =
        tester.getRect(noteTextPlace).bottomLeft + const Offset(30, -8);
    expect(foot.dy, greaterThan(tester.getRect(_lastLine).bottom + 24));

    final mouse = await addMouse(tester);
    await mouse.moveTo(foot);
    await tester.pump();

    expect(cursorOfMouse(), SystemMouseCursors.text);
  }, variant: onWindows);

  testWidgets('an empty note says that it is', (tester) async {
    await pumpOpenNote(tester, id: 'packing');

    expect(
      shownTexts(tester).single.text.toPlainText(),
      'vazia. clique aqui ou aperte enter para escrever.',
    );
    expect(placeInFocus(tester), textPlace);
  }, variant: onWindows);
}
