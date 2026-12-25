import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/motion/change_board.dart';
import '../../../support/motion/day_scene.dart';
import '../../../support/motion/flying_cards.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/motion/trip_scene.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/pump/pump_until_done.dart';

const Duration _whole = Duration(seconds: 1);

void main() {
  testWidgets('a card that flies to another column does not come in with the '
      'day again', (tester) async {
    final container = await pumpTwoDays(tester);
    container.open(friday);
    await tester.pump();
    await tester.pump(dayInDelay);
    await tester.pump(_whole);

    await pumpUntilDone(tester, () => container.toggle('done0'));
    await waitForDatabase(tester);

    expect(flyingCopy('done0'), findsOneWidget);
    expectAtRest(tester, 'done0');
  });

  testWidgets('a card that is deleted and comes back does not come from the '
      'side', (tester) async {
    final container = await pumpTwoDays(tester);
    container.open(friday);
    await tester.pump();
    await tester.pump(dayInDelay);
    await tester.pump(_whole);

    await changeBoard(tester, container, (tasks) => tasks.delete('new1'));
    await tester.pump(_whole);
    await tester.pump(_whole);
    expect(cardPart('new1'), findsNothing);
    await changeBoard(
      tester,
      container,
      (tasks) => tasks.add(tasksOn(friday, TaskStatus.todo, 2, 'new').last),
    );

    expect(
      tester.getRect(cardPart('new1')).center.dx,
      closeTo(slotOf(tester, 'new1').center.dx, 0.01),
    );
    expect(opacityOf(tester, 'new1'), 0);
  });

  testWidgets('the cards that are coming in go on when another one leaves', (
    tester,
  ) async {
    final container = await pumpTwoDays(tester);
    container.open(friday);
    await tester.pump();
    await tester.pump(dayInDelay);
    await tester.pump(const Duration(milliseconds: 34) + dayIn * 0.25);
    final (aside, seen) = (asideOf(tester, 'new0'), opacityOf(tester, 'new0'));
    expect(seen, inExclusiveRange(0, 1));

    await changeBoard(tester, container, (tasks) => tasks.delete('new1'));

    expectSeen(tester, 'new0', aside: aside, opacity: seen);
    await tester.pump(dayIn * 0.75);
    expectAtRest(tester, 'new0');
  });
}
