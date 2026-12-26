import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../support/input/has_focus.dart';
import '../support/input/is_with_frame.dart';
import '../support/input/press_character.dart';
import '../support/input/press_with_shift.dart';
import '../support/look/shown_lines.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_columns.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_note_reading.dart';
import '../support/pump/pump_notes.dart';
import '../support/tasks/tasks_in_a_row.dart';

/// Shows the note `moving` with `task0` selected on the board.
Future<ProviderContainer> _pumpOverBoard(WidgetTester tester) async {
  final container = await pumpNotes(
    tester,
    tasks: tasksInARow(TaskStatus.todo, 1),
  );
  container.read(selectedTaskProvider.notifier).select('task0');
  container.read(notesPanelProvider.notifier).openNote('moving');
  await settleLayer(tester);
  return container;
}

String _markOf(WidgetTester tester, int line) {
  return shownTexts(tester)[line].text.toPlainText().substring(0, 3);
}

void main() {
  testWidgets('a click on a box takes the focus from the title: Space turns it '
      'again, and x does nothing on the board', (tester) async {
    await _pumpOverBoard(tester);
    await tabTo(tester, titlePlace);

    await tester.tapAt(letterAt(tester, 3, 6), kind: PointerDeviceKind.mouse);
    await tester.pump();
    expect(_markOf(tester, 3), '[x]');
    expect(hasFocus(tester, boxOfLine(3)), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(_markOf(tester, 3), '[ ]');
    expect(hasFocus(tester, boxOfLine(3)), isTrue);

    await pressCharacter(tester, 'x');
    await waitForDatabase(tester);
    expect(
      find.descendant(
        of: columnOf(TaskStatus.todo),
        matching: cardPart('task0'),
      ),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 700));
    await waitForDatabase(tester);
  }, variant: onWindows);

  testWidgets('Enter turns the box with the focus too', (tester) async {
    await _pumpOverBoard(tester);
    await tester.tapAt(letterAt(tester, 5, 1), kind: PointerDeviceKind.mouse);
    await tester.pump();
    expect(_markOf(tester, 5), '[ ]');

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(_markOf(tester, 5), '[x]');
    await tester.pump(const Duration(milliseconds: 700));
    await waitForDatabase(tester);
  }, variant: onWindows);

  testWidgets('a click on the board takes the focus from a box', (
    tester,
  ) async {
    await _pumpOverBoard(tester);
    await tester.tapAt(letterAt(tester, 3, 6), kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(milliseconds: 700));
    await waitForDatabase(tester);

    await tester.tapAt(const Offset(300, 950), kind: PointerDeviceKind.mouse);
    await tester.pump();

    expect(isWithFrame(), isTrue);
  }, variant: onWindows);

  testWidgets('on the text, Enter, i and e are used, and turn nothing', (
    tester,
  ) async {
    await _pumpOverBoard(tester);
    expect(placeInFocus(tester), textPlace);
    final before = [
      for (final text in shownTexts(tester)) text.text.toPlainText(),
    ];

    expect(await tester.sendKeyEvent(LogicalKeyboardKey.enter), isTrue);
    expect(await pressCharacter(tester, 'i'), isTrue);
    expect(await pressCharacter(tester, 'e'), isTrue);
    await tester.pump();

    expect([
      for (final text in shownTexts(tester)) text.text.toPlainText(),
    ], before);
    expect(placeInFocus(tester), textPlace);
  }, variant: onWindows);

  testWidgets('Esc on a link and on the text goes back to the list', (
    tester,
  ) async {
    await _pumpOverBoard(tester);
    await tester.tapAt(letterAt(tester, 4, 21), kind: PointerDeviceKind.mouse);
    await tester.pump();
    expect(hasFocus(tester, linkCalled('elevador')), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(noteTextPlace, findsNothing);
    expect(placeInFocus(tester)?.id, 'archive');
  }, variant: onWindows);

  testWidgets('Tab goes from the text through its links and boxes, as they are '
      'written, and Shift+Tab comes back', (tester) async {
    await _pumpOverBoard(tester);
    final places = <Finder>[
      boxOfLine(3),
      boxOfLine(4),
      linkCalled('elevador'),
      boxOfLine(5),
      linkCalled('transportadora'),
      linkCalled('a planta'),
      linkCalled('frete.example.com'),
    ];

    for (final place in places) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(hasFocus(tester, place), isTrue, reason: '$place');
    }
    for (final place in places.reversed.skip(1)) {
      await pressWithShift(tester, LogicalKeyboardKey.tab);
      await tester.pump();
      expect(hasFocus(tester, place), isTrue, reason: '$place');
    }
    await pressWithShift(tester, LogicalKeyboardKey.tab);
    await tester.pump();
    expect(placeInFocus(tester), textPlace);
  }, variant: onWindows);
}
