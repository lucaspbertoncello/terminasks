import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/input/has_focus.dart';
import '../../../../support/input/press_tab.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';

Future<void> _click(WidgetTester tester, String name) async {
  await tester.tap(formPart(name), kind: PointerDeviceKind.mouse);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('excluir asks before it deletes, with the focus on the answer '
      'that deletes', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());

    await _click(tester, 'delete');

    expect(shown.log, isEmpty);
    expect(formPart('delete'), findsNothing);
    expect(find.text('Excluir de vez?'), findsOneWidget);
    expect(hasFocus(tester, formPart('deleteConfirm')), isTrue);
  }, variant: onWindows);

  testWidgets('confirming asks to delete', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    await _click(tester, 'delete');

    await _click(tester, 'deleteConfirm');

    expect(shown.log, ['delete']);
  }, variant: onWindows);

  testWidgets('manter goes back and gives the focus to excluir again', (
    tester,
  ) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    await _click(tester, 'delete');

    await _click(tester, 'deleteKeep');

    expect(shown.log, isEmpty);
    expect(formPart('deleteQuestion'), findsNothing);
    expect(hasFocus(tester, formPart('delete')), isTrue);
  }, variant: onWindows);

  testWidgets('the whole question can be answered with the keyboard', (
    tester,
  ) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    await _click(tester, 'delete');
    await pressTab(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(hasFocus(tester, formPart('delete')), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    expect(shown.log, ['delete']);
  }, variant: onWindows);

  testWidgets('a new task has no excluir, and the other buttons stay where '
      'they are', (tester) async {
    await pumpTaskForm(tester);

    expect(formPart('delete'), findsNothing);
    expect(tester.getRect(formPart('submit')).right, 1241);
  }, variant: onWindows);
}
