import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/tasks/sample_task.dart';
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
}

Size _barOf(String code, WidgetTester tester) {
  return tester.getSize(
    find.descendant(
      of: find.byKey(ValueKey('column:$code')),
      matching: find.byKey(const ValueKey('scrollbar')),
    ),
  );
}
