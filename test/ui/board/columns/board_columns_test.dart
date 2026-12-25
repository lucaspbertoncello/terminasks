import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/input/turn_wheel.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/tasks/sample_task.dart';
import '../../../support/tasks/tasks_in.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

void main() {
  for (final (:width, :isNarrow) in [
    (width: 356, isNarrow: true),
    (width: 357, isNarrow: false),
  ]) {
    testWidgets('a column of $width px ${isNarrow ? 'is' : 'is not'} narrow, '
        'with a scrollbar or without one', (tester) async {
      final told = <String, bool>{};
      await pumpBoardColumns(
        tester,
        testBoard(
          testColumns(
            tasks: [
              ...tasksInARow(TaskStatus.todo, 9),
              sampleTask(id: 'alone').copyWith(status: TaskStatus.doing),
            ],
          ),
          cardBuilder: (task, {required isNarrow}) {
            told[task.id] = isNarrow;
            return SizedBox(key: ValueKey(task.id), height: 100);
          },
        ),
        // Three columns, two gaps and the two sides.
        physicalSize: Size(width * 3 + 2 * 16 + 2 * 16, 600),
      );

      expect(told, hasLength(10));
      expect(told.values, everyElement(isNarrow));
      expect(_barOf('todo', tester).isEmpty, isFalse);
      expect(_barOf('doing', tester).isEmpty, isTrue);
    });
  }

  testWidgets('without a text, an empty column shows only its title and its '
      'count', (tester) async {
    await pumpBoardColumns(
      tester,
      testBoard(testColumns(tasks: const []), emptyText: (_) => null),
    );

    expect(find.byKey(const ValueKey('empty')), findsNothing);
    expect(find.text('0'), findsNWidgets(3));
    final column = (await capturePixels(tester)).column(33);
    // Inside the border, from under the title to the foot.
    expect(column.sublist(40, 799).toSet(), hasLength(1));
  });

  testWidgets('a board without any column is empty', (tester) async {
    await pumpBoardColumns(tester, testBoard(const []));

    expect(tester.takeException(), isNull);
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('one more task may bring the scrollbar, and narrows the cards in '
      'the same frame', (tester) async {
    Future<void> show(int count) => pumpBoardColumns(
      tester,
      testBoard(testColumns(tasks: tasksInARow(TaskStatus.todo, count))),
    );
    // Seven cards of 87 px and what is between them take 677 of the 745.
    await show(7);
    final wide = tester.getSize(cardPart('task0')).width;
    expect(_barOf('todo', tester).isEmpty, isTrue);

    await show(8);

    expect(tester.getSize(cardPart('task0')).width, wide - 11);
    expect(_barOf('todo', tester), const Size(11, 745));
  });

  testWidgets('a card keeps its state when the one above it leaves', (
    tester,
  ) async {
    final tasks = tasksInARow(TaskStatus.todo, 3);
    await pumpBoardColumns(tester, testBoard(testColumns(tasks: tasks)));
    final second = tester.state(find.byKey(const ValueKey('task1')));

    await pumpBoardColumns(
      tester,
      testBoard(testColumns(tasks: tasks.skip(1).toList())),
    );

    expect(tester.state(find.byKey(const ValueKey('task1'))), same(second));
    expect(cardPart('task0'), findsNothing);
  });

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
}

Size _barOf(String code, WidgetTester tester) {
  return tester.getSize(
    find.descendant(
      of: find.byKey(ValueKey('column:$code')),
      matching: find.byKey(const ValueKey('scrollbar')),
    ),
  );
}
