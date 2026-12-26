import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/card/task_card_view.dart';
import 'package:terminasks/ui/board/motion/card_flight.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../../support/drag/card_in_hand.dart';
import '../../../support/motion/change_board.dart';
import '../../../support/motion/flying_cards.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/motion/trip_scene.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/pump/pump_week.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  testWidgets('one that goes to another day is told in a toast, and flies from '
      'the frame to the tab of the day, already as it is now', (tester) async {
    final container = await pumpTwoTasks(tester, day: saturday);
    final hand = await CardInHand.take(tester, 't1');
    await hand.bringTo(const Offset(1600, 500));
    final frame = slotOf(tester, 't1');
    final tab = tester.getRect(weekPart('day:${today.code}'));

    await hand.drop();
    await tester.pump(wholeFall);

    expect(container.read(toastProvider).map((toast) => toast.text), [
      'concluída: está no feito de hoje',
    ]);
    expect(container.read(cardFlightsProvider).single.kind, FlightKind.toDay);
    expect(copyOf(tester, 't1').topLeft, frame.topLeft);
    expect(isVeiled(tester, cardPart('t1')), isTrue);
    final copy = tester.widget<TaskCardView>(
      find.ancestor(of: flyingCopy('t1'), matching: find.byType(TaskCardView)),
    );
    expect(copy.task.status, TaskStatus.done);

    await tester.pump(dayFlight + const Duration(milliseconds: 1));
    expect(cardPart('t1'), findsNothing);
    await tester.pump(const Duration(milliseconds: 60));
    expect(
      tester.getRect(weekPart('day:${today.code}')).top,
      lessThan(tab.top - 2),
    );
    await settleDrop(tester);
    expectAllLanded(tester, container);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('one that is out of the filter by then goes away, and the status '
      'bar says so', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: [
        sampleTask(),
        sampleTask(id: 't2').copyWith(position: 1),
      ],
      filter: BoardFilter.empty.withText('regar'),
    );
    final hand = await CardInHand.take(tester, 't1');
    await hand.bringTo(tester.getCenter(cardPart('t2')) + const Offset(620, 0));
    expect(cardsIn(tester, TaskStatus.doing), ['t1']);
    await changeBoard(
      tester,
      container,
      (tasks) => tasks.save(sampleTask().copyWith(title: 'Podar')),
    );
    expect(cardsIn(tester, TaskStatus.doing), ['t1']);

    await hand.drop();
    await tester.pump(wholeFall);
    await waitForDatabase(tester);
    expect(
      container.read(statusMessageProvider)?.text,
      'fora do filtro: a tarefa saiu da vista',
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(opacityOf(tester, 't1'), inExclusiveRange(0, 1));
    await settleDrop(tester);

    expect(cardPart('t1'), findsNothing);
    expect(cardPart('t2'), findsOneWidget);
    expectAllLanded(tester, container);
    await tester.pump(const Duration(seconds: 7));
  });
}
