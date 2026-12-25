import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/focus/date_focus_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/input/press_character.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_cursor.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_filter_bar.dart';
import '../support/pump/pump_layers.dart';
import '../support/tasks/sample_task.dart';

/// Presses the key that writes [character], and waits for all it does.
Future<void> _press(WidgetTester tester, String character) async {
  await pressCharacter(tester, character);
  await settleLayer(tester);
}

Future<void> _pressKey(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await settleLayer(tester);
}

/// Goes to the date of the board and opens the calendar of the month.
Future<void> _openCalendar(WidgetTester tester) async {
  tester.container().read(dateFocusProvider).requestFocus();
  await tester.pump();
  await _pressKey(tester, LogicalKeyboardKey.enter);
}

/// Whether something is open over the board.
bool _isAnyOpen(WidgetTester tester) {
  return tester.container().read(openLayerProvider) != null ||
      filterList.evaluate().isNotEmpty;
}

/// Expects `Esc` and `j` to select the first card: the board has the keys.
Future<void> _expectBoardAnswers(WidgetTester tester) async {
  await _pressKey(tester, LogicalKeyboardKey.escape);
  final container = tester.container();
  expect(container.read(selectedTaskProvider), isNull);
  await _press(tester, 'j');
  expect(container.read(selectedTaskProvider), isNotNull);
}

void main() {
  testWidgets('a task lives its whole life with no mouse', (tester) async {
    await pumpDay(tester);

    await _press(tester, 'n');
    await writeText(tester, 'Podar a roseira');
    await _pressKey(tester, LogicalKeyboardKey.enter);
    expect(cardTitles(tester, status: TaskStatus.todo), ['Podar a roseira']);

    await _press(tester, 'j');
    for (final (character, status) in [
      ('L', TaskStatus.doing),
      ('L', TaskStatus.done),
      ('x', TaskStatus.todo),
    ]) {
      await _press(tester, character);
      expect(cardTitles(tester, status: status), ['Podar a roseira']);
    }

    await _press(tester, 'e');
    await writeText(tester, 'Lavar o carro');
    await _pressKey(tester, LogicalKeyboardKey.enter);
    expect(cardTitles(tester), ['Lavar o carro']);

    await _press(tester, 'd');
    await _press(tester, 's');
    expect(cardTitles(tester), isEmpty);
    expect(tester.container().read(openLayerProvider), isNull);
  }, variant: onWindows);

  testWidgets('the board answers after the day changes and comes back', (
    tester,
  ) async {
    final container = await pumpDay(tester, tasks: [sampleTask()]);
    await _press(tester, 'j');

    await _press(tester, ']');
    expect(container.read(openDayProvider), Day(2026, 12, 25));
    expect(cardTitles(tester), isEmpty);
    await _press(tester, 't');

    expect(cardPart('t1'), findsOneWidget);
    await _expectBoardAnswers(tester);
  }, variant: onWindows);

  testWidgets('the board answers after a filter is chosen and taken away', (
    tester,
  ) async {
    await pumpDay(tester, tasks: [sampleTask()]);

    await _press(tester, 'f');
    await _pressKey(tester, LogicalKeyboardKey.arrowDown);
    await _pressKey(tester, LogicalKeyboardKey.enter);
    expect(find.byKey(const ValueKey('filterCount')), findsOneWidget);
    await _press(tester, 'F');

    expect(filterList, findsNothing);
    expect(cardPart('t1'), findsOneWidget);
    await _expectBoardAnswers(tester);
  }, variant: onWindows);

  testWidgets('the board answers after a search that Enter ends', (
    tester,
  ) async {
    final container = await pumpDay(
      tester,
      tasks: [
        sampleTask(),
        sampleTask(id: 't2').copyWith(title: 'Podar a roseira'),
      ],
    );

    await _press(tester, '/');
    await writeText(tester, 'podar');
    // The system tells a field of one line about Enter in this way.
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settleLayer(tester);

    expect(cardTitles(tester), ['Podar a roseira']);
    expect(container.read(selectedTaskProvider), 't2');
    await _expectBoardAnswers(tester);
  }, variant: onWindows);

  for (final (name, open) in <(String, Future<void> Function(WidgetTester))>[
    ('the form of a new task', (tester) => _press(tester, 'n')),
    ('the form of a task', (tester) => _press(tester, 'e')),
    ('the help', (tester) => _press(tester, '?')),
    ('the calendar', _openCalendar),
    ('the question', (tester) => _press(tester, 'd')),
    ('the list of a filter', (tester) => _press(tester, 'f')),
  ]) {
    testWidgets('the board answers after Esc closes $name', (tester) async {
      await pumpCursor(tester, selected: 'task1');
      await open(tester);
      expect(_isAnyOpen(tester), isTrue);

      await _pressKey(tester, LogicalKeyboardKey.escape);

      expect(_isAnyOpen(tester), isFalse);
      await _expectBoardAnswers(tester);
    }, variant: onWindows);
  }
}
