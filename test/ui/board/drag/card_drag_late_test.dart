import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/drag/card_in_hand.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/motion/reduce_motion.dart';
import '../../../support/motion/seen_through_fades.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/sample_task.dart';
import '../../../support/tasks/standing_tasks.dart';

/// To do, with a delay from two days before.
final _delayed = lateTask.copyWith(status: TaskStatus.todo);

double _seen(WidgetTester tester, TaskStatus status) {
  return seenThroughFades(tester, columnOf(status));
}

void main() {
  testWidgets('the column of the late ones dims for a card without a delay, '
      'which does not go in, until it is back', (tester) async {
    await pumpDay(
      tester,
      tasks: [
        sampleTask(id: 'free'),
        lateTask,
      ],
    );
    final hand = await CardInHand.take(tester, 'free');
    expect(_seen(tester, TaskStatus.late), 1);

    await tester.pump(dragRoom * 0.5);
    expect(_seen(tester, TaskStatus.late), inExclusiveRange(0.4, 0.99));
    await tester.pump(dragRoom * 0.5 - const Duration(milliseconds: 10));
    expect(_seen(tester, TaskStatus.late), greaterThan(0.4));
    await tester.pump(const Duration(milliseconds: 10));
    expect(_seen(tester, TaskStatus.late), closeTo(0.4, 1e-6));
    expect(_seen(tester, TaskStatus.todo), 1);

    await hand.bringOver(TaskStatus.doing, 'free');
    expect(cardsIn(tester, TaskStatus.doing), ['free']);
    await hand.bringOver(TaskStatus.late, 't1');
    expect(cardsIn(tester, TaskStatus.late), ['t1']);
    expect(cardsIn(tester, TaskStatus.doing), ['free']);

    await hand.drop();
    await settleDrop(tester);
    expect(_seen(tester, TaskStatus.late), 1);
  });

  testWidgets('with motion reduced it is dimmed at once', (tester) async {
    reduceMotion(tester);
    await pumpDay(
      tester,
      tasks: [
        sampleTask(id: 'free'),
        lateTask,
      ],
    );

    final hand = await CardInHand.take(tester, 'free');
    await tester.pump();

    expect(_seen(tester, TaskStatus.late), closeTo(0.4, 1e-6));
    await hand.drop();
    await settleDrop(tester);
  });

  testWidgets('for a card with a delay it shows also without any, takes it, '
      'and goes away when the card goes elsewhere', (tester) async {
    await pumpDay(
      tester,
      tasks: [
        _delayed,
        sampleTask(id: 't2'),
      ],
    );
    expect(columnOf(TaskStatus.late), findsNothing);
    final hand = await CardInHand.take(tester, 't1');
    expect(columnOf(TaskStatus.late), findsOneWidget);
    await tester.pump(dragRoom);
    expect(_seen(tester, TaskStatus.late), 1);

    await hand.bringTo(tester.getCenter(columnOf(TaskStatus.late)));
    expect(cardsIn(tester, TaskStatus.late), ['t1']);
    await hand.bringTo(tester.getCenter(columnOf(TaskStatus.doing)));
    expect(cardsIn(tester, TaskStatus.late), isEmpty);
    await hand.drop();
    await settleDrop(tester);

    expect(columnOf(TaskStatus.late), findsNothing);
    expect(cardsIn(tester, TaskStatus.doing), ['t1']);
    expect(tester.getRect(cardPart('t1')), slotOf(tester, 't1'));
  });

  testWidgets('dropped there, it is late', (tester) async {
    await pumpDay(tester, tasks: [_delayed]);
    final hand = await CardInHand.take(tester, 't1');
    await hand.bringTo(tester.getCenter(columnOf(TaskStatus.late)));

    await hand.drop();
    await settleDrop(tester);

    expect(cardsIn(tester, TaskStatus.late), ['t1']);
    expect(cardsIn(tester, TaskStatus.todo), isEmpty);
  });

  testWidgets('it does not show when the filter leaves the late ones out', (
    tester,
  ) async {
    await pumpDay(
      tester,
      tasks: [_delayed],
      filter: BoardFilter.empty
          .toggled(FilterFacet.status, 'todo')
          .toggled(FilterFacet.status, 'doing'),
    );

    final hand = await CardInHand.take(tester, 't1');

    expect(columnOf(TaskStatus.late), findsNothing);
    await hand.drop();
    await settleDrop(tester);
  });
}
