import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/card/task_card_view.dart';

import '../../../support/motion/flying_cards.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/motion/reduce_motion.dart';
import '../../../support/motion/trip_scene.dart';
import '../../../support/motion/watch_builds.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/pump/pump_until_done.dart';

void main() {
  testWidgets('the card takes neither the mouse nor the cursor meanwhile', (
    tester,
  ) async {
    final container = await pumpTwoTasks(tester, day: saturday);
    final place = tester.getCenter(cardPart('t1'));
    await depart(tester, container);
    await tester.pump(dayFlight * 0.5);

    await tester.tapAt(place);
    await tester.pump();

    expect(container.selected, isNull);
  });

  testWidgets('another day opened meanwhile ends the flight, and the task is '
      'not seen where it was', (tester) async {
    final container = await pumpTwoTasks(tester, day: saturday);
    await depart(tester, container);
    await tester.pump(dayFlight * 0.5);

    container.open(saturday.addDays(1));
    await tester.pump();
    expect(flyingCopy('t1'), findsNothing);
    expect(cardPart('t1'), findsNothing);
    expect(cardPart('t2'), findsOneWidget);
    await tester.pump(wholeFlight);
    container.open(saturday);
    await tester.pump();
    await tester.pump(wholeFlight);

    expect(cardPart('t1'), findsNothing);
    expect(tester.getRect(cardPart('t2')), slotOf(tester, 't2'));
    expectAllLanded(tester, container);
  });

  testWidgets('a task that comes back in the air is whole in its place, and '
      'its copy goes away', (tester) async {
    final container = await pumpTwoTasks(tester, day: saturday);
    await depart(tester, container);
    await tester.pump(dayFlight * 0.5);

    await pumpUntilDone(tester, () => container.toggle('t1'));
    await waitForDatabase(tester);
    await tester.pump();

    expect(flyingCopy('t1'), findsNothing);
    await tester.pump(wholeFlight);
    expect(tester.getRect(cardPart('t1')), slotOf(tester, 't1'));
    expectAllLanded(tester, container);
  });

  testWidgets('no card is built again on the way', (tester) async {
    final container = await pumpTwoTasks(tester, day: saturday);
    await depart(tester, container);
    await tester.pump();
    final built = watchBuilds();

    await tester.pump(dayFlight * 0.5);
    await tester.pump(dayFlight * 0.4);

    expect(built, isNot(contains(TaskCardView)));
  });

  testWidgets('with motion reduced the card is gone in one frame', (
    tester,
  ) async {
    reduceMotion(tester);
    final container = await pumpTwoTasks(tester, day: saturday);
    final first = slotOf(tester, 't1');

    await depart(tester, container);

    expect(cardPart('t1'), findsNothing);
    expect(tester.getRect(cardPart('t2')), first);
    expect(tester.hasRunningAnimations, isFalse);
    expectAllLanded(tester, container);
  });
}
