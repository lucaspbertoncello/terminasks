import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/form/task_form_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/input/press_with_shift.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_columns.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_task_form.dart';
import '../support/tasks/sample_task.dart';

typedef _Press = Future<void> Function(WidgetTester tester);

/// Whether the card of the task `t1` is in the column of [status].
bool _isIn(TaskStatus status) {
  return find
      .descendant(of: columnOf(status), matching: cardPart('t1'))
      .evaluate()
      .isNotEmpty;
}

/// Shows the task `t1` in the column of [status], with the cursor on it.
Future<void> _pumpSelected(WidgetTester tester, TaskStatus status) async {
  final container = await pumpDay(
    tester,
    tasks: [sampleTask().copyWith(status: status)],
  );
  container.read(selectedTaskProvider.notifier).select('t1');
  await tester.pump();
}

void main() {
  for (final (name, press) in <(String, _Press)>[
    ('x', (tester) => pressCharacter(tester, 'x')),
    ('Space', (tester) => tester.sendKeyEvent(LogicalKeyboardKey.space)),
  ]) {
    testWidgets('$name completes the task, and then reopens it', (
      tester,
    ) async {
      await _pumpSelected(tester, TaskStatus.todo);

      await press(tester);
      await settleLayer(tester);
      expect(_isIn(TaskStatus.done), isTrue);

      await press(tester);
      await settleLayer(tester);
      expect(_isIn(TaskStatus.todo), isTrue);
    }, variant: onWindows);
  }

  for (final (name, forward, back) in <(String, _Press, _Press)>[
    (
      'L and H',
      (tester) => pressCharacter(tester, 'L'),
      (tester) => pressCharacter(tester, 'H'),
    ),
    (
      'Shift and the arrows',
      (tester) => pressWithShift(tester, LogicalKeyboardKey.arrowRight),
      (tester) => pressWithShift(tester, LogicalKeyboardKey.arrowLeft),
    ),
  ]) {
    testWidgets('$name take the task one column on and back, and stop at the '
        'ends', (tester) async {
      await _pumpSelected(tester, TaskStatus.todo);

      for (final (press, status) in [
        (back, TaskStatus.todo),
        (forward, TaskStatus.doing),
        (forward, TaskStatus.done),
        (forward, TaskStatus.done),
        (back, TaskStatus.doing),
        (back, TaskStatus.todo),
      ]) {
        await press(tester);
        await settleLayer(tester);
        expect(_isIn(status), isTrue, reason: status.label);
      }
    }, variant: onWindows);
  }

  for (final (name, press) in <(String, _Press)>[
    ('e', (tester) => pressCharacter(tester, 'e')),
    ('Enter', (tester) => tester.sendKeyEvent(LogicalKeyboardKey.enter)),
  ]) {
    testWidgets('$name opens the form of the task', (tester) async {
      await _pumpSelected(tester, TaskStatus.todo);

      await press(tester);
      await settleLayer(tester);

      expect(writtenInForm(tester, 'titleField'), 'Regar as plantas');
      expect(hasFocus(tester, formPart('titleField')), isTrue);
    }, variant: onWindows);
  }

  for (final letter in ['n', 'a']) {
    testWidgets('$letter opens the form of a new task, on the open day', (
      tester,
    ) async {
      final container = await pumpDay(tester);
      final day = Day(2026, 12, 28);
      container.read(openDayProvider.notifier).open(day);
      await settleLayer(tester);

      expect(await pressCharacter(tester, letter), isTrue);
      await settleLayer(tester);

      expect(writtenInForm(tester, 'titleField'), isEmpty);
      expect(hasFocus(tester, formPart('titleField')), isTrue);
      expect(container.read(taskFormProvider(const NewTaskTarget())).day, day);
    }, variant: onWindows);
  }

  testWidgets('with no card selected, the keys of a task do nothing', (
    tester,
  ) async {
    final container = await pumpDay(
      tester,
      tasks: [sampleTask().copyWith(status: TaskStatus.doing)],
    );

    for (final character in ['x', 'H', 'L', 'd', 'e']) {
      expect(await pressCharacter(tester, character), isTrue);
      await settleLayer(tester);

      expect(_isIn(TaskStatus.doing), isTrue, reason: character);
      expect(container.read(openLayerProvider), isNull, reason: character);
    }
  }, variant: onWindows);

  testWidgets('a card selected on another day is not touched', (tester) async {
    await _pumpSelected(tester, TaskStatus.doing);
    final days = tester.container().read(openDayProvider.notifier);
    days.open(Day(2026, 12, 25));
    await settleLayer(tester);

    await pressCharacter(tester, 'x');
    await pressCharacter(tester, 'd');
    await settleLayer(tester);
    expect(tester.container().read(openLayerProvider), isNull);
    days.open(Day(2026, 12, 24));
    await settleLayer(tester);

    expect(_isIn(TaskStatus.doing), isTrue);
  }, variant: onWindows);
}
