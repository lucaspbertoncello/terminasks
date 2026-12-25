import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/cursor/framed_card.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/input/press_tab.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_cursor.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/tasks/tasks_in_a_row.dart';

const Duration _slide = Duration(milliseconds: 200);

const Curve _follow = Cubic(0.2, 0.8, 0.2, 1);

String? _selected(WidgetTester tester) {
  return tester.container().read(selectedTaskProvider);
}

void main() {
  testWidgets('the first key selects the first card of the first column that '
      'has any, and gives it the focus', (tester) async {
    final container = await pumpCursor(tester);

    expect(await pressCharacter(tester, 'j'), isTrue);
    await tester.pump();

    expect(_selected(tester), 'task0');
    expect(hasFocus(tester, cardPart('task0')), isTrue);
    expect(container.read(cardFocusProvider('task0')).isQuiet, isTrue);
    expect(await isFramed(tester, 'task0'), isTrue);
  }, variant: onWindows);

  for (final (name, press, from, to)
      in <(String, Future<void> Function(WidgetTester), String, String)>[
        ('j', (tester) => pressCharacter(tester, 'j'), 'task1', 'task2'),
        ('k', (tester) => pressCharacter(tester, 'k'), 'task1', 'task0'),
        ('l', (tester) => pressCharacter(tester, 'l'), 'task1', 'done0'),
        ('h', (tester) => pressCharacter(tester, 'h'), 'done0', 'task0'),
        ('g', (tester) => pressCharacter(tester, 'g'), 'task2', 'task0'),
        ('G', (tester) => pressCharacter(tester, 'G'), 'task0', 'task2'),
        for (final (key, from, to) in [
          (LogicalKeyboardKey.arrowDown, 'task1', 'task2'),
          (LogicalKeyboardKey.arrowUp, 'task1', 'task0'),
          (LogicalKeyboardKey.arrowRight, 'task1', 'done0'),
          (LogicalKeyboardKey.arrowLeft, 'done0', 'task0'),
        ])
          (key.keyLabel, (tester) => tester.sendKeyEvent(key), from, to),
      ]) {
    testWidgets('$name takes the cursor from $from to $to', (tester) async {
      await pumpCursor(tester, selected: from);

      await press(tester);
      await tester.pump();

      expect(_selected(tester), to);
      expect(hasFocus(tester, cardPart(to)), isTrue);
    }, variant: onWindows);
  }

  testWidgets('with no cursor, G goes to the last card to do', (tester) async {
    await pumpDay(
      tester,
      tasks: [
        ...tasksInARow(TaskStatus.late, 2, name: 'late'),
        ...tasksInARow(TaskStatus.todo, 3),
      ],
    );

    await pressCharacter(tester, 'G');

    expect(_selected(tester), 'task2');
  }, variant: onWindows);

  testWidgets('at the end of the column j stays', (tester) async {
    await pumpCursor(tester, selected: 'task2');

    expect(await pressCharacter(tester, 'j'), isTrue);

    expect(_selected(tester), 'task2');
  }, variant: onWindows);

  testWidgets('the column goes to the card in 200 ms', (tester) async {
    await pumpDay(tester, tasks: tasksInARow(TaskStatus.todo, 30));
    final column = Scrollable.of(tester.element(cardPart('task29'))).position;

    await pressCharacter(tester, 'G');
    await tester.pump();
    expect(column.pixels, 0);
    await tester.pump(_slide * 0.5);
    final halfway = column.pixels;
    await tester.pump(const Duration(milliseconds: 90));
    expect(column.pixels, lessThan(column.maxScrollExtent));
    await tester.pump(const Duration(milliseconds: 10));

    expect(column.pixels, greaterThan(0));
    expect(halfway, closeTo(column.pixels * _follow.transform(0.5), 0.01));
    expect(await isFramed(tester, 'task29'), isTrue);
  }, variant: onWindows);

  for (final (key, card, away) in [
    ('g', 'task0', 300.0),
    ('G', 'task29', 0.0),
  ]) {
    testWidgets('$key shows $card again after the mouse took the column away '
        'from it', (tester) async {
      await pumpDay(tester, tasks: tasksInARow(TaskStatus.todo, 30));
      await pressCharacter(tester, key);
      await tester.pump();
      await tester.pump(_slide);
      final column = Scrollable.of(tester.element(cardPart(card))).position;
      final shown = column.pixels;
      column.jumpTo(away);
      await tester.pump();

      await pressCharacter(tester, key);
      await tester.pump();
      await tester.pump(_slide);

      expect((column.pixels - shown).abs(), lessThan(5));
      expect(await isFramed(tester, card), isTrue);
    }, variant: onWindows);
  }

  testWidgets('from a button of a card, j goes to the card below', (
    tester,
  ) async {
    await pumpCursor(tester, selected: 'task0');
    tester.container().read(cardFocusProvider('task0')).requestFocus();
    await tester.pump();
    await pressTab(tester);
    expect(hasFocus(tester, cardPart('task0', 'box')), isTrue);

    await pressCharacter(tester, 'j');
    await tester.pump();

    expect(hasFocus(tester, cardPart('task1')), isTrue);
  }, variant: onWindows);

  testWidgets('Esc lets the cursor and the focus of the card go, and j starts '
      'again', (tester) async {
    await pumpCursor(tester);
    await pressCharacter(tester, 'G');
    await pressCharacter(tester, 'j');
    await pressCharacter(tester, 'j');
    await tester.pump();
    expect(hasFocus(tester, cardPart('task1')), isTrue);

    expect(await tester.sendKeyEvent(LogicalKeyboardKey.escape), isTrue);
    await tester.pump();

    expect(_selected(tester), isNull);
    expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
    await pressCharacter(tester, 'j');
    expect(_selected(tester), 'task0');
  }, variant: onWindows);

  testWidgets('Esc lets also the focus of a button of the card go', (
    tester,
  ) async {
    await pumpCursor(tester);
    await pressCharacter(tester, 'j');
    await tester.pump();
    await pressTab(tester);
    expect(hasFocus(tester, cardPart('task0', 'box')), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await settleLayer(tester);

    expect(cardTitles(tester, status: TaskStatus.doing), hasLength(3));
  }, variant: onWindows);

  testWidgets('Esc leaves the focus of a button of the bars where it is', (
    tester,
  ) async {
    await pumpCursor(tester, selected: 'task0');
    await pressTab(tester);
    final focused = FocusManager.instance.primaryFocus;
    expect(focused, isNot(isA<FocusScopeNode>()));

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(_selected(tester), isNull);
    expect(FocusManager.instance.primaryFocus, focused);
  }, variant: onWindows);
}
