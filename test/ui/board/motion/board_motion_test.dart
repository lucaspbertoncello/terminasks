import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/columns/column_heading.dart';

import '../../../support/motion/change_board.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/motion/reduce_motion.dart';
import '../../../support/pump/pump_board.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/sample_task.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

const Duration _instant = Duration(milliseconds: 1);
const Duration _exit = Duration(milliseconds: 200);
const Duration _room = Duration(milliseconds: 320);
const Duration _delay = Duration(milliseconds: 140);
const Duration _entrance = Duration(milliseconds: 440);
const Curve _glide = Cubic(0.16, 1, 0.3, 1);

/// How many cards the heading of the column of [status] counts.
int _countOf(WidgetTester tester, TaskStatus status) {
  final heading = find.descendant(
    of: columnOf(status),
    matching: find.byType(ColumnHeading),
  );
  return tester.widget<ColumnHeading>(heading).count;
}

void main() {
  testWidgets('a deleted card leaves in its place, and only then the others '
      'close its room, as in today\'s app', (tester) async {
    final container = await pumpBoard(tester, 'board');
    expect(topOf(tester, 'budget'), 401);

    await changeBoard(tester, container, (tasks) => tasks.delete('essay'));
    expect(opacityOf(tester, 'essay'), 1);
    await tester.pump(_exit * 0.5);
    expect(opacityOf(tester, 'essay'), inExclusiveRange(0.5, 0.9));
    expect(slotOf(tester, 'essay').top, 264);
    expect(topOf(tester, 'budget'), 401);
    await tester.pump(_exit * 0.5);
    expect(opacityOf(tester, 'essay'), 0);
    expect(topOf(tester, 'budget'), 401);
    expect(_countOf(tester, TaskStatus.todo), 5);

    await tester.pump(_instant);
    expect(cardPart('essay'), findsNothing);
    expect(_countOf(tester, TaskStatus.todo), 4);
    expect(topOf(tester, 'budget'), 401);
    expect(slotOf(tester, 'budget').top, 264);
    await tester.pump(_room * 0.5);
    expect(topOf(tester, 'budget'), closeTo(267.9, 0.5));
    await tester.pump(_room * 0.5);
    expect(topOf(tester, 'budget'), 264);
  });

  testWidgets('for a new card, the others make room at once, and it comes in '
      '140 ms later', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 2),
    );
    final before = topOf(tester, 'task0');

    await changeBoard(
      tester,
      container,
      (tasks) => tasks.add(
        sampleTask(id: 'new').copyWith(status: TaskStatus.doing, position: -1),
      ),
    );
    final after = slotOf(tester, 'task0').top;
    expect(after, greaterThan(before + 50));
    expect(topOf(tester, 'task0'), closeTo(before, 0.001));
    expect(_countOf(tester, TaskStatus.doing), 3);

    await tester.pump(_delay - _instant);
    expect(opacityOf(tester, 'new'), 0);
    expect(slotOf(tester, 'new').top, before);
    expect(
      tester.getCenter(cardPart('new')),
      offsetMoreOrLessEquals(
        slotOf(tester, 'new').center.translate(0, -12),
        epsilon: 0.01,
      ),
    );
    await tester.pump(_room * 0.5 - _delay + _instant);
    expect(
      topOf(tester, 'task0'),
      closeTo(before + (after - before) * _glide.transform(0.5), 0.01),
    );
    expect(opacityOf(tester, 'new'), inExclusiveRange(0.1, 0.9));
    await tester.pump(_room * 0.5);
    expect(topOf(tester, 'task0'), after);
    await tester.pump(_delay + _entrance - _room);
    expect(opacityOf(tester, 'new'), 1);
    expect(tester.getRect(cardPart('new')), slotOf(tester, 'new'));
    await tester.pump(_instant);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('in another order, the cards slide to their places', (
    tester,
  ) async {
    final [first, second] = tasksInARow(TaskStatus.doing, 2);
    final container = await pumpDay(tester, tasks: [first, second]);
    final (above, below) = (topOf(tester, 'task0'), topOf(tester, 'task1'));

    await changeBoard(
      tester,
      container,
      (tasks) => tasks.save(first.copyWith(position: 9)),
    );

    expect(topOf(tester, 'task0'), closeTo(above, 0.001));
    expect(topOf(tester, 'task1'), closeTo(below, 0.001));
    await tester.pump(_room * 0.5);
    final way = (below - above) * _glide.transform(0.5);
    expect(topOf(tester, 'task0'), closeTo(above + way, 0.01));
    expect(topOf(tester, 'task1'), closeTo(below - way, 0.01));
    await tester.pump(_room * 0.5);
    expect(topOf(tester, 'task0'), below);
    expect(topOf(tester, 'task1'), above);
  });

  testWidgets('a card that an edit takes to another column is there at once, '
      'and nothing moves', (tester) async {
    final [first, second] = tasksInARow(TaskStatus.doing, 2);
    final container = await pumpDay(tester, tasks: [first, second]);
    final top = topOf(tester, 'task0');

    await changeBoard(
      tester,
      container,
      (tasks) => tasks.save(first.copyWith(status: TaskStatus.done)),
    );

    expect(tester.getRect(cardPart('task0')), slotOf(tester, 'task0'));
    expect(opacityOf(tester, 'task0'), 1);
    expect(topOf(tester, 'task1'), top);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('with motion reduced, a card comes and goes at once', (
    tester,
  ) async {
    reduceMotion(tester);
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 2),
    );
    final [first, second] = [
      for (final id in ['task0', 'task1']) tester.getRect(cardPart(id)),
    ];

    await changeBoard(tester, container, (tasks) => tasks.delete('task0'));
    expect(cardPart('task0'), findsNothing);
    expect(tester.getRect(cardPart('task1')), first);
    expect(tester.hasRunningAnimations, isFalse);

    await changeBoard(
      tester,
      container,
      (tasks) => tasks.add(
        sampleTask(id: 'new').copyWith(status: TaskStatus.doing, position: -1),
      ),
    );
    expect(tester.getRect(cardPart('new')), first);
    expect(opacityOf(tester, 'new'), 1);
    expect(tester.getRect(cardPart('task1')), second);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
