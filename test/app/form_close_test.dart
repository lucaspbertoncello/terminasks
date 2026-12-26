import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/form/task_form_view.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../support/input/click_on.dart';
import '../support/input/show_tooltip.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_task_form.dart';
import '../support/tasks/sample_task.dart';

void main() {
  for (final (name, close) in <(String, Future<void> Function(WidgetTester))>[
    ('the cross', (tester) => clickOn(tester, formPart('close'))),
    ('cancelar', (tester) => clickOn(tester, formPart('cancel'))),
    ('Esc', (tester) => tester.sendKeyEvent(LogicalKeyboardKey.escape)),
    ('a click on the ground', _clickOnGround),
  ]) {
    testWidgets('$name closes the form and saves nothing', (tester) async {
      final container = await pumpDay(tester, tasks: [sampleTask()]);
      await openTask(tester, 't1');
      await writeText(tester, 'Podar a roseira');

      await close(tester);
      await settleLayer(tester);

      expect(formBox, findsNothing);
      expect(backdrop, findsNothing);
      final kept = await tester.runAsync(
        () => container.read(tasksRepositoryProvider).ofDay(Day(2026, 12, 24)),
      );
      expect(kept, [sampleTask()]);
      // What was written is gone with the form.
      await openTask(tester, 't1');
      expect(writtenInForm(tester, 'titleField'), 'Regar as plantas');
    }, variant: onWindows);
  }

  for (final field in ['startField', 'dayField', 'categoryField']) {
    testWidgets('Esc closes only the list of $field, and the next one closes '
        'the form', (tester) async {
      await pumpDay(tester);
      await openNewTask(tester);
      await clickOn(tester, formPart(field));
      await settleLayer(tester);
      final list = formPart(field == 'dayField' ? 'calendar' : 'picker');
      expect(list, findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settleLayer(tester);
      expect(list, findsNothing);
      expect(formBox, findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settleLayer(tester);
      expect(formBox, findsNothing);
    }, variant: onWindows);
  }

  testWidgets('Esc held after it closed a list does not close the form', (
    tester,
  ) async {
    await pumpDay(tester);
    await openNewTask(tester);
    await clickOn(tester, formPart('startField'));
    await settleLayer(tester);
    expect(formPart('picker'), findsOneWidget);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.escape);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
    await settleLayer(tester);

    expect(formPart('picker'), findsNothing);
    expect(formBox, findsOneWidget);
  }, variant: onWindows);

  testWidgets('with the hint of a ready-made hour in sight, the first Esc '
      'closes the form', (tester) async {
    await pumpDay(tester);
    // The mouse of a click would be another one.
    layersOf(tester).open(const TaskFormLayer(NewTaskTarget()));
    await settleLayer(tester);
    final hint = find.textContaining(' às ');
    expect(hint, findsNothing);
    await showTooltip(tester, tester.getCenter(formPart('preset:0')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(hint, findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleLayer(tester);

    expect(formBox, findsNothing);
  }, variant: onWindows);

  testWidgets('an hour that was still being written goes with the form', (
    tester,
  ) async {
    await pumpDay(tester);
    await openNewTask(tester);
    await clickOn(tester, formEditable('startField'));
    await settleLayer(tester);
    await writeText(tester, '7:15');

    await clickOn(tester, formPart('cancel'));
    await settleLayer(tester);

    expect(tester.takeException(), isNull);
    expect(formBox, findsNothing);
    expect(formPart('picker'), findsNothing);
  }, variant: onWindows);

  testWidgets('on its way out, it takes no mouse and no focus', (tester) async {
    await pumpDay(tester);
    await openNewTask(tester);
    final title = formEditable('titleField');

    await clickOn(tester, formPart('cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(formBox, findsOneWidget);
    expect(formBox.hitTestable(), findsNothing);
    await clickOn(tester, title);
    tester.widget<EditableText>(title).focusNode.requestFocus();
    await tester.pump();

    expect(tester.widget<EditableText>(title).focusNode.hasFocus, isFalse);
  }, variant: onWindows);

  testWidgets('one that is leaving, whose save ends late, does not close the '
      'next one', (tester) async {
    final container = await pumpDay(tester, tasks: [sampleTask()]);
    await openTask(tester, 't1');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    layersOf(tester).open(const TaskFormLayer(NewTaskTarget()));
    await tester.pump();
    final views = tester.widgetList<TaskFormView>(find.byType(TaskFormView));
    expect(
      [for (final view in views) view.target],
      const [TaskTarget('t1'), NewTaskTarget()],
    );

    // As when its save ends.
    views.first.onClose();
    await settleLayer(tester);

    expect(container.read(openLayerProvider), isA<TaskFormLayer>());
    expect(formBox, findsOneWidget);
  }, variant: onWindows);

  testWidgets('a form opened as soon as another closes starts empty', (
    tester,
  ) async {
    await pumpDay(tester);
    await openNewTask(tester);
    await writeText(tester, 'Podar a roseira');

    // In the same frame, before what was written is let go.
    layersOf(tester)
      ..close()
      ..open(const TaskFormLayer(NewTaskTarget()));
    await settleLayer(tester);

    expect(formBox, findsOneWidget);
    expect(writtenInForm(tester, 'titleField'), isEmpty);
  }, variant: onWindows);
}

/// Clicks beside the box, where it is dark.
Future<void> _clickOnGround(WidgetTester tester) {
  return tester.tapAt(besideTheBox, kind: PointerDeviceKind.mouse);
}
