import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/agenda/agenda_provider.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/input/press_tab.dart';
import '../support/input/press_with_shift.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_task_form.dart';
import '../support/tasks/agenda_tasks.dart';

typedef _Press = Future<void> Function(WidgetTester tester);

final Day _tuesday = Day(2026, 12, 22);

_Press _writes(String character) =>
    (tester) => pressCharacter(tester, character);

_Press _presses(LogicalKeyboardKey key) =>
    (tester) => tester.sendKeyEvent(key);

/// Two tasks in the hours of today, one of any time and a done one, a plate, on
/// Tuesday, with the focus on [id], which a key of the cursor or Tab gave.
Future<ProviderContainer> _pumpAt(WidgetTester tester, String id) async {
  final container = await pumpAgendaDay(
    tester,
    tasks: [
      timedTask('a', start: 9, end: 10),
      timedTask('b', start: 11, end: 12),
      anyTimeTask('any'),
      timedTask(
        'past',
        start: 9,
        end: 10,
        day: _tuesday,
      ).copyWith(status: TaskStatus.done),
      anyTimeTask('plate', day: _tuesday).copyWith(status: TaskStatus.done),
    ],
  );
  container.read(cardFocusProvider(id)).requestFocus();
  await tester.pump();
  expect(container.read(selectedTaskProvider), id);
  return container;
}

/// How the task [id] is, as the agenda has it.
TaskStatus? _statusOf(WidgetTester tester, String id) {
  final week = tester.container().read(agendaProvider).value;
  return week?.taskOf(id)?.status;
}

void main() {
  for (final (name, press) in <(String, _Press)>[
    ('x', _writes('x')),
    ('Space', _presses(LogicalKeyboardKey.space)),
  ]) {
    testWidgets('$name completes a block, and then reopens it, with the focus '
        'on it', (tester) async {
      final container = await _pumpAt(tester, 'a');

      for (final status in [TaskStatus.done, TaskStatus.todo]) {
        await press(tester);
        await settleLayer(tester);

        expect(_statusOf(tester, 'a'), status);
        expect(container.read(selectedTaskProvider), 'a');
        expect(hasFocus(tester, agendaBlock('a')), isTrue);
      }
    }, variant: onWindows);

    testWidgets('$name reopens the task of a plate of the hours', (
      tester,
    ) async {
      final container = await _pumpAt(tester, 'past');

      await press(tester);
      await settleLayer(tester);

      expect(_statusOf(tester, 'past'), TaskStatus.late);
      expect(container.read(openLayerProvider), isNull);
    }, variant: onWindows);
  }

  for (final (name, forward, back) in <(String, _Press, _Press)>[
    ('L and H', _writes('L'), _writes('H')),
    (
      'Shift and the arrows',
      (tester) => pressWithShift(tester, LogicalKeyboardKey.arrowRight),
      (tester) => pressWithShift(tester, LogicalKeyboardKey.arrowLeft),
    ),
  ]) {
    testWidgets(
      '$name change the column of the task, which stays where it is',
      (tester) async {
        await _pumpAt(tester, 'a');

        for (final (press, status) in [
          (forward, TaskStatus.doing),
          (forward, TaskStatus.done),
          (back, TaskStatus.doing),
        ]) {
          await press(tester);
          await settleLayer(tester);

          expect(_statusOf(tester, 'a'), status);
          expect(hasFocus(tester, agendaBlock('a')), isTrue);
        }
      },
      variant: onWindows,
    );
  }

  for (final (name, press) in <(String, _Press)>[
    ('e', _writes('e')),
    ('Enter', _presses(LogicalKeyboardKey.enter)),
  ]) {
    testWidgets('$name opens the form of a block, which gives it the focus '
        'back', (tester) async {
      final container = await _pumpAt(tester, 'b');

      await press(tester);
      await settleLayer(tester);
      expect(writtenInForm(tester, 'titleField'), 'Regar as plantas');

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settleLayer(tester);
      expect(formBox, findsNothing);
      expect(container.read(selectedTaskProvider), 'b');
      expect(hasFocus(tester, agendaBlock('b')), isTrue);
    }, variant: onWindows);
  }

  testWidgets('on a button, Space and Enter are of the button', (tester) async {
    final container = await _pumpAt(tester, 'a');
    // The box of the block.
    await pressTab(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settleLayer(tester);
    expect(_statusOf(tester, 'a'), TaskStatus.done);
    expect(container.read(openLayerProvider), isNull);

    for (final id in ['any', 'plate']) {
      container.read(cardFocusProvider(id)).requestFocus();
      await tester.pump();
      final before = _statusOf(tester, id);

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await settleLayer(tester);
      expect(formBox, findsOneWidget, reason: id);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settleLayer(tester);

      expect(_statusOf(tester, id), before);
      expect(hasFocus(tester, agendaChip(id)), isTrue);
    }
  }, variant: onWindows);
}
