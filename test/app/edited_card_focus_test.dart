import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../support/input/click_on.dart';
import '../support/input/has_focus.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_columns.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_task_form.dart';
import '../support/tasks/sample_task.dart';

/// An empty place of the board, away from its cards.
const Offset _emptyPlace = Offset(1600, 200);

final Task _late = sampleTask().copyWith(status: TaskStatus.late);

Finder _cardIn(TaskStatus status) {
  return find.descendant(of: columnOf(status), matching: cardPart('t1'));
}

/// Saves the task as to be done, with no key and no mouse.
Future<void> _saveAsToDo(WidgetTester tester) async {
  await tester.runAsync(
    () => tester
        .container()
        .read(tasksRepositoryProvider)
        .save(_late.copyWith(status: TaskStatus.todo)),
  );
  await settleLayer(tester);
}

/// Moves the card to the column of what is to do, with no key and no mouse.
Future<void> _moveByItself(WidgetTester tester) async {
  await _saveAsToDo(tester);
  expect(_cardIn(TaskStatus.todo), findsOneWidget);
}

void main() {
  testWidgets('a late task saved to a later hour goes to the other column with '
      'the focus on its card, which does not scroll', (tester) async {
    final container = await pumpDay(tester, tasks: [_late]);
    expect(_cardIn(TaskStatus.late), findsOneWidget);
    await openTask(tester, 't1');
    await clickOn(tester, formEditable('endField'));
    await settleLayer(tester);
    await writeText(tester, '23:00');

    await clickOn(tester, formPart('submit'));
    await settleLayer(tester);

    expect(formBox, findsNothing);
    expect(_cardIn(TaskStatus.todo), findsOneWidget);
    expect(hasFocus(tester, cardPart('t1')), isTrue);
    expect(container.read(cardFocusProvider('t1')).isQuiet, isTrue);
  }, variant: onWindows);

  for (final (name, act) in <(String, Future<void> Function(WidgetTester))>[
    ('a key', (tester) => tester.sendKeyEvent(LogicalKeyboardKey.keyG)),
    ('a click', (tester) => tester.tapAt(_emptyPlace)),
  ]) {
    testWidgets('after $name, a card that moves takes no focus back', (
      tester,
    ) async {
      await pumpDay(tester, tasks: [_late]);
      await openTask(tester, 't1');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settleLayer(tester);
      expect(hasFocus(tester, cardPart('t1')), isTrue);

      await act(tester);
      await _moveByItself(tester);

      expect(hasFocus(tester, cardPart('t1')), isFalse);
    }, variant: onWindows);
  }

  testWidgets('under a form opened after its own, a card stays where it is '
      'until the form closes, and takes no focus from it', (tester) async {
    await pumpDay(tester, tasks: [_late]);
    await openTask(tester, 't1');
    layersOf(tester)
      ..close()
      ..open(const TaskFormLayer(NewTaskTarget()));
    await settleLayer(tester);

    await _saveAsToDo(tester);

    expect(hasFocus(tester, formPart('titleField')), isTrue);
    expect(_cardIn(TaskStatus.late), findsOneWidget);
    expect(_cardIn(TaskStatus.todo), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleLayer(tester);

    expect(_cardIn(TaskStatus.todo), findsOneWidget);
  }, variant: onWindows);
}
