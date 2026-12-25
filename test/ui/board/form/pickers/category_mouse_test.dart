import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/input/add_mouse.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/category_lines.dart';
import '../../../../support/pump/pump_task_form.dart';

void main() {
  testWidgets('a mouse that moves marks the line under it', (tester) async {
    await pumpTaskForm(tester, form: essayForm());
    await openCategories(tester, LogicalKeyboardKey.enter);

    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(formPart('row:3')));
    await tester.pumpAndSettle();
    expect(markedLine(tester), 'row:3');

    // From there, the keyboard goes on.
    await pressInForm(tester, LogicalKeyboardKey.arrowDown);
    expect(markedLine(tester), 'row:4');
  }, variant: onWindows);

  testWidgets('the mouse marks a line that is cut and the list stays, and from '
      'there the arrows bring the next one into view', (tester) async {
    await pumpTaskForm(tester, categories: twelveCategories);
    await openCategories(tester, LogicalKeyboardKey.enter);
    final first = tester.getRect(formPart('row:0'));
    final bottom = tester.getRect(formPart('picker')).bottom - 5;
    final cut = tester.getRect(formPart('row:7'));
    expect(cut.bottom, greaterThan(bottom));

    final mouse = await addMouse(tester);
    await mouse.moveTo(cut.topCenter + const Offset(0, 5));
    await tester.pumpAndSettle();
    expect(markedLine(tester), 'row:7');
    expect(tester.getRect(formPart('row:0')), first);

    await pressInForm(tester, LogicalKeyboardKey.arrowDown);
    expect(markedLine(tester), 'row:8');
    expect(tester.getRect(formPart('row:8')).bottom, bottom);
  }, variant: onWindows);
}
