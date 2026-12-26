import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/filters/search_focus_provider.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_columns.dart';
import '../support/pump/pump_command_line.dart';
import '../support/pump/pump_cursor.dart';
import '../support/pump/pump_filter_bar.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_task_form.dart';

/// Holds the key of [character] down for a while, and then releases it. Returns
/// whether the app took every repeat: a field writes the ones it does not.
Future<bool> _hold(WidgetTester tester, String character) async {
  final key = keyOf(character);
  await tester.sendKeyDownEvent(key, character: character);
  await settleLayer(tester);
  final taken = <bool>[];
  for (var repeat = 0; repeat < 3; repeat++) {
    taken.add(await tester.sendKeyRepeatEvent(key, character: character));
    await settleLayer(tester);
  }
  await tester.sendKeyUpEvent(key);
  return taken.every((wasTaken) => wasTaken);
}

void main() {
  testWidgets('a held n opens one form and writes nothing in it, and the next '
      'n is a letter', (tester) async {
    await pumpCursor(tester);

    expect(await _hold(tester, 'n'), isTrue);

    expect(formBox, findsOneWidget);
    expect(hasFocus(tester, formPart('titleField')), isTrue);
    expect(await _hold(tester, 'n'), isFalse);
  }, variant: onWindows);

  testWidgets('a held / writes nothing in the search, and the next / is a '
      'letter', (tester) async {
    final container = await pumpCursor(tester);

    expect(await _hold(tester, '/'), isTrue);

    expect(container.read(searchFocusProvider).hasPrimaryFocus, isTrue);
    expect(await _hold(tester, '/'), isFalse);
  }, variant: onWindows);

  testWidgets('a held : writes nothing in the command line, and the next : is '
      'a letter', (tester) async {
    await pumpCursor(tester);

    expect(await _hold(tester, ':'), isTrue);

    expect(hasFocus(tester, commandLine), isTrue);
    expect(commandText(tester).text, isEmpty);
    expect(await _hold(tester, ':'), isFalse);
  }, variant: onWindows);

  testWidgets('a held f leaves the list open', (tester) async {
    await pumpCursor(tester);

    expect(await _hold(tester, 'f'), isTrue);

    expect(hasFocus(tester, filterOption(0)), isTrue);
  }, variant: onWindows);

  testWidgets('a held ? leaves the help open', (tester) async {
    await pumpCursor(tester);

    expect(await _hold(tester, '?'), isTrue);

    expect(helpBox, findsOneWidget);
  }, variant: onWindows);

  testWidgets('a held Tab cancels the question, and the focus stays', (
    tester,
  ) async {
    const tab = LogicalKeyboardKey.tab;
    final container = await pumpCursor(tester, selected: 'task0');
    await pressCharacter(tester, 'j');
    await pressCharacter(tester, 'd');
    await tester.pump();

    await tester.sendKeyDownEvent(tab);
    await tester.pump();
    final wasTaken = await tester.sendKeyRepeatEvent(tab);
    await tester.pump();
    await tester.sendKeyUpEvent(tab);

    expect(find.text('cancelado'), findsOneWidget);
    expect(wasTaken, isTrue);
    // The card itself, and not the box inside of it.
    expect(container.read(cardFocusProvider('task1')).hasPrimaryFocus, isTrue);
  }, variant: onWindows);

  testWidgets('a held x completes the task once', (tester) async {
    await pumpCursor(tester, selected: 'task1');

    expect(await _hold(tester, 'x'), isTrue);

    final done = columnOf(TaskStatus.done);
    expect(
      find.descendant(of: done, matching: cardPart('task1')),
      findsOneWidget,
    );
  }, variant: onWindows);

  testWidgets('a held arrow walks on, and does so also after Shift is let go', (
    tester,
  ) async {
    final container = await pumpCursor(tester, selected: 'task0');
    const right = LogicalKeyboardKey.arrowRight;

    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
    expect(container.read(selectedTaskProvider), 'task2');

    // The press moved the task, and its repeats do not walk.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyDownEvent(right);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await settleLayer(tester);
    await pressCharacter(tester, 'h');
    final before = container.read(selectedTaskProvider);
    expect(await tester.sendKeyRepeatEvent(right), isTrue);
    await tester.sendKeyUpEvent(right);
    expect(container.read(selectedTaskProvider), before);
  }, variant: onWindows);

  testWidgets('a repeat whose press was not for the board does nothing', (
    tester,
  ) async {
    final container = await pumpCursor(tester, selected: 'task0');
    final search = container.read(searchFocusProvider)..requestFocus();
    await tester.pump();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyJ, character: 'j');
    search.unfocus();
    await tester.pump();
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyJ, character: 'j');
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyJ);

    expect(container.read(selectedTaskProvider), 'task0');
  }, variant: onWindows);

  testWidgets('a held arrow stops when the focus goes to a field, and writes '
      'nothing there', (tester) async {
    final container = await pumpCursor(tester, selected: 'task0');

    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyJ, character: 'j');
    container.read(searchFocusProvider).requestFocus();
    await tester.pump();
    final wasTaken = await tester.sendKeyRepeatEvent(
      LogicalKeyboardKey.keyJ,
      character: 'j',
    );
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyJ);

    expect(wasTaken, isTrue);
    expect(container.read(selectedTaskProvider), 'task1');
    expect(find.byType(EditableText), findsOneWidget);
  }, variant: onWindows);
}
