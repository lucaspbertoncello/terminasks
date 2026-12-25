import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/input/turn_wheel.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/tasks/tasks_in.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

void main() {
  testWidgets('a column stays where it was scrolled when another one comes '
      'before it or leaves', (tester) async {
    final tasks = tasksInARow(TaskStatus.todo, 20);
    await pumpBoardColumns(tester, testBoard(testColumns(tasks: tasks)));
    await turnWheel(
      tester,
      tester.getCenter(cardPart('task2')),
      const Offset(0, 150),
    );
    final top = tester.getTopLeft(cardPart('task2')).dy;

    for (final others in [
      tasksIn([TaskStatus.late]),
      <Task>[],
    ]) {
      await pumpBoardColumns(
        tester,
        testBoard(testColumns(tasks: [...tasks, ...others])),
      );

      expect(tester.getTopLeft(cardPart('task2')).dy, top);
    }
  }, variant: onWindows);

  testWidgets('the last one of 200 tasks is seen whole at the end', (
    tester,
  ) async {
    await pumpBoardColumns(
      tester,
      testBoard(testColumns(tasks: tasksInARow(TaskStatus.todo, 200))),
    );
    final column = tester.getRect(find.byKey(const ValueKey('column:todo')));
    expect(tester.getRect(cardPart('task199')).top, greaterThan(10000));

    await turnWheel(
      tester,
      tester.getCenter(cardPart('task0')),
      const Offset(0, 100000),
    );

    final last = tester.getRect(cardPart('task199'));
    expect(last.height, 87);
    // As far from the border as in a column where all of them fit.
    expect(last.bottom, column.bottom - 13);
  }, variant: onWindows);

  testWidgets('in the smallest window the bar below shows the last '
      'column', (tester) async {
    await pumpBoardColumns(
      tester,
      testBoard(testColumns()),
      physicalSize: const Size(980, 393),
    );
    final done = find.byKey(const ValueKey('column:done'));
    expect(tester.getRect(done).right, 1056);

    await tester.dragFrom(
      const Offset(300, 387),
      const Offset(600, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();

    expect(tester.getRect(done).right, 980 - 16);
  }, variant: onWindows);

  for (final (name, delta, hasShift) in const [
    ('with Shift', Offset(0, 60), true),
    ('that goes sideways', Offset(60, 0), false),
  ]) {
    testWidgets('a wheel $name moves the board, also over the bar of a '
        'column', (tester) async {
      await pumpBoardColumns(
        tester,
        testBoard(
          testColumns(
            tasks: [
              ...tasksInARow(TaskStatus.todo, 9),
              ...tasksIn([TaskStatus.late]),
            ],
          ),
        ),
        physicalSize: const Size(980, 393),
      );
      final column = find.byKey(const ValueKey('column:todo'));
      final left = tester.getTopLeft(column).dx;
      final top = tester.getTopLeft(cardPart('task0')).dy;

      if (hasShift) {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      }
      // The bar is 4 px from the border at the right.
      final Rect(:right, :center) = tester.getRect(column);
      await turnWheel(tester, Offset(right - 10, center.dy), delta);
      if (hasShift) {
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      }

      expect(tester.getTopLeft(column).dx, left - 60);
      expect(tester.getTopLeft(cardPart('task0')).dy, top);
    }, variant: onWindows);
  }
}
