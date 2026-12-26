import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/drag/card_in_hand.dart';
import '../../../support/motion/day_scene.dart' show glide;
import '../../../support/motion/moving_card.dart';
import '../../../support/motion/reduce_motion.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/pump/pump_cursor.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

const Duration _nearlyOver = Duration(milliseconds: 10);

/// The count that the column of [status] shows.
String? _countOf(WidgetTester tester, TaskStatus status) {
  final text = find.descendant(
    of: find.descendant(
      of: columnOf(status),
      matching: find.byKey(const ValueKey('count')),
    ),
    matching: find.byType(Text),
  );
  return tester.widget<Text>(text).data;
}

void main() {
  testWidgets('the frame goes to the column under the mouse, at the place that '
      'the middle of the card asks for, and the counts follow', (tester) async {
    await pumpCursor(tester);
    final hand = await CardInHand.take(tester, 'task0');

    await hand.bringOver(TaskStatus.done, 'done0', above: 5);
    expect(cardsIn(tester, TaskStatus.done), ['task0', 'done0']);
    expect(cardsIn(tester, TaskStatus.doing), ['task1', 'task2']);
    expect(_countOf(tester, TaskStatus.done), '2');
    expect(_countOf(tester, TaskStatus.doing), '2');

    await tester.pump(dragRoom);
    expect(tester.getRect(placeholder), slotOf(tester, 'task0'));
    await hand.bringOver(TaskStatus.done, 'done0', above: -5);
    expect(cardsIn(tester, TaskStatus.done), ['done0', 'task0']);

    await hand.bringOver(TaskStatus.doing, 'task2', above: 5);
    expect(cardsIn(tester, TaskStatus.doing), ['task1', 'task0', 'task2']);
    expect(_countOf(tester, TaskStatus.doing), '3');
    expect(_countOf(tester, TaskStatus.done), '1');
    await hand.drop();
    await settleDrop(tester);
  });

  testWidgets('the others make room for it in 240 ms', (tester) async {
    await pumpCursor(tester);
    final tops = [
      for (final id in ['task0', 'task1']) topOf(tester, id),
    ];
    final hand = await CardInHand.take(tester, 'task0');

    await hand.bringOver(TaskStatus.doing, 'task1', above: -5);

    double part() => (tops[1] - topOf(tester, 'task1')) / (tops[1] - tops[0]);
    expect(part(), 0);
    await tester.pump(dragRoom * 0.25);
    expect(part(), closeTo(glide.transform(0.25), 0.01));
    await tester.pump(dragRoom * 0.75 - _nearlyOver);
    expect(part(), inExclusiveRange(0.99, 1));
    await tester.pump(_nearlyOver);
    expect(part(), 1);
    await hand.drop();
    await settleDrop(tester);
  });

  testWidgets('the frame slides from one column to the other in 240 ms, and '
      'turns back from where it is seen', (tester) async {
    await pumpCursor(tester);
    final hand = await CardInHand.take(tester, 'task0');
    Offset frame() => tester.getTopLeft(placeholder);
    void expectOnTheWay(Offset from, double part) {
      final to = slotOf(tester, 'task0').topLeft;
      final at = Offset.lerp(from, to, glide.transform(part))!;
      expect(frame(), offsetMoreOrLessEquals(at, epsilon: 0.05));
    }

    final start = frame();
    await hand.bringOver(TaskStatus.done, 'done0', above: 5);
    expect(slotOf(tester, 'task0').left - start.dx, greaterThan(400));
    expectOnTheWay(start, 0);
    await tester.pump(dragRoom * 0.25);
    expectOnTheWay(start, 0.25);

    final seen = frame();
    await hand.bringOver(TaskStatus.doing, 'task1', above: -5);
    expectOnTheWay(seen, 0);
    await tester.pump(dragRoom * 0.5);
    expectOnTheWay(seen, 0.5);
    await tester.pump(dragRoom * 0.5 - _nearlyOver);
    expect(frame(), isNot(slotOf(tester, 'task0').topLeft));
    await tester.pump(_nearlyOver);
    expect(frame(), slotOf(tester, 'task0').topLeft);
    await hand.drop();
    await settleDrop(tester);
  });

  testWidgets('with motion reduced they are in their places at once', (
    tester,
  ) async {
    reduceMotion(tester);
    await pumpCursor(tester);
    final top = topOf(tester, 'task0');
    final hand = await CardInHand.take(tester, 'task0');

    await hand.bringOver(TaskStatus.doing, 'task1', above: -5);

    expect(topOf(tester, 'task1'), top);
    await hand.bringOver(TaskStatus.done, 'done0', above: 5);
    expect(tester.getRect(placeholder), slotOf(tester, 'task0'));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    await hand.drop();
    await settleDrop(tester);
  });

  testWidgets('80 px or more from every column, the frame stays where it '
      'is', (tester) async {
    await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 2),
      filter: BoardFilter.empty
          .toggled(FilterFacet.status, 'doing')
          .toggled(FilterFacet.status, 'done'),
    );
    final last = tester.getRect(columnOf(TaskStatus.done));
    final hand = await CardInHand.take(tester, 'task0');
    await hand.bringTo(last.center);
    expect(cardsIn(tester, TaskStatus.done), ['task0']);
    await hand.bringOver(TaskStatus.doing, 'task1', above: -5);
    final before = cardsIn(tester, TaskStatus.doing);
    expect(before, ['task1', 'task0']);

    // The middle of the card is not the mouse, which is on its title.
    await hand.bringMouseTo(Offset(last.right + 80, last.center.dy));
    expect(cardsIn(tester, TaskStatus.doing), before);
    await hand.bringMouseTo(Offset(last.right + 79, last.center.dy));
    expect(cardsIn(tester, TaskStatus.done), ['task0']);
    await hand.drop();
    await settleDrop(tester);
  });

  testWidgets('the cards of a drag that is over are not built with a frame', (
    tester,
  ) async {
    final ProviderContainer container = await pumpCursor(tester);
    final hand = await CardInHand.take(tester, 'task0');
    await hand.bringOver(TaskStatus.done, 'done0', above: 5);

    await hand.drop();
    await settleDrop(tester);

    expect(placeholder, findsNothing);
    expect(draggedCopy, findsNothing);
    expect(isDragging(container), isFalse);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
