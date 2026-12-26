import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';

import '../../support/database/routine_form_scene.dart';
import '../../support/drag/card_in_hand.dart';
import '../../support/input/click_on.dart';
import '../../support/motion/day_scene.dart';
import '../../support/motion/flying_cards.dart';
import '../../support/motion/last_minute.dart';
import '../../support/motion/moving_card.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_cards.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_week.dart';
import '../../support/routines/sample_part.dart';
import '../../support/routines/water_category.dart';

const String _fridayId = 'r1@2026-12-25';

void main() {
  testWidgets('when the day turns only the ordinary tasks fly and are counted: '
      'the routine is to be done again, and the one of yesterday stays there, '
      'skipped', (tester) async {
    final (container, clock) = await pumpLastMinute(
      tester,
      parts: [samplePart()],
      categories: [waterCategory],
    );
    expect(cardPart(todayRoutineId), findsOneWidget);

    await strike(tester, clock);
    expect(
      [
        for (final flight in container.read(cardFlightsProvider))
          flight.task.id,
      ],
      ['old0', 'old1'],
    );
    expect(isVeiled(tester, cardPart(todayRoutineId)), isFalse);
    expect(opacityOf(tester, todayRoutineId), 1);
    await settleTurn(tester);

    expect(container.toasts, [turnText]);
    expect(cardsIn(tester, TaskStatus.todo), contains(_fridayId));
    expect(cardsIn(tester, TaskStatus.late), unorderedEquals(['old0', 'old1']));
    await openDayTab(tester, Day(2026, 12, 24));
    expect(
      find.descendant(
        of: cardPart(todayRoutineId),
        matching: find.textContaining('pulada'),
      ),
      findsOneWidget,
    );
    await letNoticesLeave(tester);
  });

  testWidgets('the routine of today that is completed flies to feito, and the '
      'one of tomorrow is still to do', (tester) async {
    final container = await pumpDay(
      tester,
      parts: [samplePart()],
      categories: [waterCategory],
    );

    await clickOn(tester, cardPart(todayRoutineId, 'box'));
    await waitForDatabase(tester);
    expect(flyingCopy(todayRoutineId), findsOneWidget);
    expect(isVeiled(tester, cardPart(todayRoutineId)), isTrue);
    await tester.pump(wholeFlight);

    expect(cardsIn(tester, TaskStatus.done), [todayRoutineId]);
    expectAllLanded(tester, container);
    await openDayTab(tester, friday);
    expect(cardsIn(tester, TaskStatus.todo), [_fridayId]);
    expect(cardsIn(tester, TaskStatus.done), isEmpty);
  }, variant: onWindows);
}
