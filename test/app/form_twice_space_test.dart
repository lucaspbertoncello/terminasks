import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';

import '../support/input/has_focus.dart';
import '../support/input/press_tab.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_task_form.dart';
import '../support/tasks/sample_task.dart';

/// Goes with Tab to the button that saves, and presses it with Space.
Future<void> _saveWithSpace(WidgetTester tester) async {
  final submit = formPart('submit');
  for (var tab = 0; tab < 40 && !hasFocus(tester, submit); tab++) {
    await pressTab(tester);
  }
  expect(hasFocus(tester, submit), isTrue);
  await tester.sendKeyEvent(LogicalKeyboardKey.space);
  await waitForDatabase(tester);
  expect(tester.container().read(openLayerProvider), isNull);
  expect(formBox, findsOneWidget);
}

void main() {
  testWidgets('a second Space while the form leaves does not complete the '
      'task that was edited', (tester) async {
    await pumpDay(tester, tasks: [sampleTask()]);
    await openTask(tester, 't1');
    await _saveWithSpace(tester);
    expect(hasFocus(tester, cardPart('t1')), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await settleLayer(tester);

    expect(formBox, findsNothing);
    expect(cardTitles(tester, status: TaskStatus.todo), ['Regar as plantas']);
    // Once it left, the card answers Space as always.
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await settleLayer(tester);
    expect(cardTitles(tester, status: TaskStatus.done), ['Regar as plantas']);
  }, variant: onWindows);

  testWidgets('a second Space while the form leaves makes no other task and '
      'opens no other form', (tester) async {
    await pumpDay(tester);
    await openNewTask(tester);
    await writeText(tester, 'Podar a roseira');
    await _saveWithSpace(tester);
    expect(hasFocus(tester, newTaskButton), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await settleLayer(tester);

    expect(formBox, findsNothing);
    expect(cardTitles(tester), ['Podar a roseira']);
  }, variant: onWindows);
}
