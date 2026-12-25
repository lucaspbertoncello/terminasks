import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/focus/new_task_focus_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';

import '../support/input/click_on.dart';
import '../support/input/has_focus.dart';
import '../support/input/is_with_frame.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_task_form.dart';

void main() {
  testWidgets('a second Enter while the form leaves makes no other task and '
      'opens no other form', (tester) async {
    final container = await pumpDay(tester);
    await openNewTask(tester);
    await writeText(tester, 'Podar a roseira');

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await waitForDatabase(tester);
    expect(container.read(openLayerProvider), isNull);
    expect(formBox, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settleLayer(tester);

    expect(formBox, findsNothing);
    expect(cardTitles(tester), ['Podar a roseira']);
    // Once it left, the button answers Enter as always.
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settleLayer(tester);
    expect(formBox, findsOneWidget);
  }, variant: onWindows);

  testWidgets('two presses of Enter before the write ends make one task', (
    tester,
  ) async {
    await pumpDay(tester);
    await openNewTask(tester);
    await writeText(tester, 'Podar a roseira');

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settleLayer(tester);

    expect(formBox, findsNothing);
    expect(cardTitles(tester), ['Podar a roseira']);
  }, variant: onWindows);

  testWidgets('a held Enter makes one task and opens no other form', (
    tester,
  ) async {
    await pumpDay(tester);
    await openNewTask(tester);
    await writeText(tester, 'Podar a roseira');

    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    for (var repeat = 0; repeat < 30; repeat++) {
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
      await tester.pump(const Duration(milliseconds: 33));
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await settleLayer(tester);

    expect(formBox, findsNothing);
    expect(cardTitles(tester), ['Podar a roseira']);
  }, variant: onWindows);

  testWidgets('a task saved while the one before leaves is another one', (
    tester,
  ) async {
    await pumpDay(tester);
    await openNewTask(tester);
    await writeText(tester, 'Podar a roseira');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await waitForDatabase(tester);

    await clickOn(tester, newTaskButton);
    await tester.pump(const Duration(milliseconds: 20));
    expect(formBox, findsNWidgets(2));
    expect(
      [
        for (final field in tester.widgetList<EditableText>(
          formEditable('titleField'),
        ))
          field.controller.text,
      ],
      ['Podar a roseira', ''],
    );
    await writeText(tester, 'Lavar o carro');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settleLayer(tester);

    expect(formBox, findsNothing);
    expect(
      cardTitles(tester),
      unorderedEquals(['Podar a roseira', 'Lavar o carro']),
    );
  }, variant: onWindows);

  testWidgets('Space held on the button writes nothing in the title', (
    tester,
  ) async {
    final container = await pumpDay(tester);
    container.read(newTaskFocusProvider).requestFocus();
    await tester.pump();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    await settleLayer(tester);
    expect(hasFocus(tester, formPart('titleField')), isTrue);
    // What nobody takes goes on to the field, which writes it.
    expect(await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space), isTrue);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);

    expect(await tester.sendKeyDownEvent(LogicalKeyboardKey.space), isFalse);
    expect(await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space), isFalse);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
  }, variant: onWindows);

  testWidgets('an Enter pressed while the form leaves is still ignored after '
      'it left, until it is released', (tester) async {
    final container = await pumpDay(tester);
    await openNewTask(tester);
    await writeText(tester, 'Podar a roseira');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await waitForDatabase(tester);
    // The button takes repeats by itself. With the focus on the app, nobody
    // does: what takes them is only who ignores this Enter.
    container.read(newTaskFocusProvider).unfocus();
    await tester.pump();
    expect(isWithFrame(), isTrue);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await settleLayer(tester);
    expect(formBox, findsNothing);
    expect(await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter), isTrue);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);

    // The next one is for the board, which opens the selected task.
    await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settleLayer(tester);
    expect(formBox, findsOneWidget);
  }, variant: onWindows);
}
