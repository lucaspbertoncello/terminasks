import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/notes/notes_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/notes/new_note.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/notes/state/saved_book_provider.dart';

import '../support/input/click_on.dart';
import '../support/input/press_character.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_notes_list.dart';

final Finder _mark = find.descendant(
  of: notesButton,
  matching: find.byKey(const ValueKey('mark')),
);

void main() {
  testWidgets('b opens the panel, in the mode INSERIR, and closes it from the '
      'board', (tester) async {
    await pumpNotes(tester, isOpen: false);
    expect(find.text('NORMAL'), findsOneWidget);

    expect(await pressCharacter(tester, 'b'), isTrue);
    await settleLayer(tester);
    expect(notesPanel, findsOneWidget);
    expect(find.text('INSERIR'), findsOneWidget);

    await tester.tapAt(blankOfPanel, kind: PointerDeviceKind.mouse);
    await tester.pump();
    expect(await pressCharacter(tester, 'b'), isTrue);
    await tester.pump();
    expect(notesPanel, findsNothing);
    expect(find.text('NORMAL'), findsOneWidget);
  }, variant: onWindows);

  testWidgets('a held b opens it once', (tester) async {
    await pumpNotes(tester, isOpen: false);
    const key = LogicalKeyboardKey.keyB;

    await tester.sendKeyDownEvent(key, character: 'b');
    for (var repeat = 0; repeat < 3; repeat++) {
      await tester.pump(const Duration(milliseconds: 33));
      expect(await tester.sendKeyRepeatEvent(key, character: 'b'), isTrue);
    }
    await tester.sendKeyUpEvent(key);
    await tester.pump();

    expect(notesPanel, findsOneWidget);
  }, variant: onWindows);

  testWidgets('the button of the status bar opens it and closes it, and × '
      'closes it', (tester) async {
    await pumpNotes(tester, isOpen: false);
    expect(tester.getSemantics(notesButton), isSemantics(isToggled: false));

    await clickOn(tester, notesButton);
    await settleLayer(tester);
    expect(notesPanel, findsOneWidget);
    expect(tester.getSemantics(notesButton), isSemantics(isToggled: true));

    await clickOn(tester, notesButton);
    await tester.pump();
    expect(notesPanel, findsNothing);

    await clickOn(tester, notesButton);
    await settleLayer(tester);
    await clickOn(tester, find.byKey(const ValueKey('close')));
    await tester.pump();
    expect(notesPanel, findsNothing);
  }, variant: onWindows);

  testWidgets('the mark of the button comes and goes with the first note', (
    tester,
  ) async {
    final container = await pumpNotes(
      tester,
      book: NoteBook.empty,
      isOpen: false,
    );
    final notes = container.read(notesRepositoryProvider);
    expect(_mark, findsNothing);

    unawaited(notes.add(NewNote(id: 'n1')));
    await waitForDatabase(tester);
    expect(_mark, findsOneWidget);

    unawaited(notes.delete('n1'));
    await waitForDatabase(tester);
    expect(_mark, findsNothing);
  });

  testWidgets('a folder without notes does not bring the mark', (tester) async {
    final container = await pumpNotes(
      tester,
      book: NoteBook.empty,
      isOpen: false,
    );

    unawaited(
      container.read(notesRepositoryProvider).addFolder(id: 'f1', name: 'casa'),
    );
    await waitForDatabase(tester);

    expect(container.read(savedBookProvider).value?.folders, hasLength(1));
    expect(_mark, findsNothing);
  });

  testWidgets('another day and what opens over the board leave it as it was', (
    tester,
  ) async {
    final container = await pumpNotes(tester);
    await clickOn(tester, listPart('folder:house', 'name').first);
    await tester.pump();

    for (final (layer, mode) in const [
      (TaskFormLayer(NewTaskTarget()), 'INSERIR'),
      (HelpLayer(), 'AJUDA'),
      (MonthCalendarLayer(), 'INSERIR'),
    ]) {
      layersOf(tester).open(layer);
      await settleLayer(tester);
      expect(find.text(mode), findsOneWidget, reason: '$layer');
      expect(notesPanel, findsOneWidget, reason: '$layer');

      layersOf(tester).close();
      await settleLayer(tester);
      expect(find.text('INSERIR'), findsOneWidget, reason: '$layer');
    }
    container.read(openDayProvider.notifier).open(Day(2026, 12, 25));
    await settleLayer(tester);

    expect(listPart('note:route'), findsOneWidget);
    expect(listPart('note:moving'), findsNothing);
  }, variant: onWindows);
}
