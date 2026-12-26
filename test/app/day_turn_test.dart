import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/motion/card_flight.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';
import 'package:terminasks/ui/board/motion/day_flight_path.dart';
import 'package:terminasks/ui/board/week/week_places.dart';

import '../support/drag/card_in_hand.dart';
import '../support/motion/day_scene.dart';
import '../support/motion/flying_cards.dart';
import '../support/motion/last_minute.dart';
import '../support/motion/moving_card.dart';
import '../support/motion/seen_through_fades.dart';
import '../support/motion/trip_scene.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_week.dart';

final Finder _newTab = weekPart('day:${friday.code}');

/// Expects the late card of [id] to be as when [part] of its way from the tab
/// of the new day is gone.
void _expectArriving(WidgetTester tester, String id, double part) {
  final slot = slotOf(tester, id);
  final pose = arrivalPose(slot, tester.getRect(_newTab), part);
  expect(
    tester.getCenter(cardPart(id)),
    offsetMoreOrLessEquals(slot.center + pose.by, epsilon: 1),
  );
  expect(opacityOf(tester, id), closeTo(pose.opacity, 0.002));
}

void main() {
  testWidgets('at midnight the open cards fly to the tab of the new day, one '
      '55 ms after the other, and nothing else changes yet', (tester) async {
    final (container, clock) = await pumpLastMinute(tester);
    final places = {
      for (final id in ['old0', 'old1']) id: slotOf(tester, id),
    };

    await strike(tester, clock);

    final flights = container.read(cardFlightsProvider);
    expect(
      [for (final flight in flights) (flight.task.id, flight.delay)],
      [('old0', Duration.zero), ('old1', leaveStep)],
    );
    for (final flight in flights) {
      expect(flight.kind, FlightKind.toDay);
      expect(flight.target, placeOfDay(friday));
      expect(flight.from, places[flight.task.id]);
    }
    await tester.pump(dayFlight + instant);
    expect(flyingCopy('old0'), findsNothing);
    expect(isVeiled(tester, cardPart('old0')), isTrue);
    expect(flyingCopy('old1'), findsOneWidget);
    expect(opacityOf(tester, 'done0'), 1);
    expect(container.isTurning, isTrue);
    expect(container.openCode, today.code);
    await settleTurn(tester);
    await letNoticesLeave(tester);
  });

  testWidgets('then the new day opens as any other, without the late ones, and '
      'its week comes in too', (tester) async {
    final (container, clock) = await pumpLastMinute(tester);
    await strike(tester, clock);
    await letLeave(tester);
    expect(container.openCode, friday.code);
    final tab = tester.getTopLeft(_newTab);
    expect(seenThroughFades(tester, _newTab), 0);
    expect(isVeiled(tester, cardPart('old0')), isTrue);
    await letDayIn(tester);

    expect(cardsIn(tester, TaskStatus.late), hasLength(2));
    expectSeen(tester, 'new0', aside: 22, opacity: 0);
    for (final id in ['old0', 'old1']) {
      expect(isVeiled(tester, cardPart(id)), isTrue);
      expect(tester.getRect(cardPart(id)), slotOf(tester, id));
    }
    await tester.pump(lateDelay - instant);
    expect(isVeiled(tester, cardPart('old0')), isTrue);
    expect(seenThroughFades(tester, _newTab), 1);
    // It came from the right, where the days to come are.
    expect(tab.dx - tester.getTopLeft(_newTab).dx, closeTo(18, 1));
    expect(container.isTurning, isTrue);
    await settleTurn(tester);
    await letNoticesLeave(tester);
  });

  testWidgets('260 ms after the day came the late cards come from its tab to '
      'their places, one 70 ms after the other, and only then it is '
      'told', (tester) async {
    final (container, clock) = await pumpLastMinute(tester);
    await strike(tester, clock);
    await letLeave(tester);
    await letDayIn(tester);

    await tester.pump(lateDelay);
    await tester.pump(Duration.zero);
    final [first, second] = cardsIn(tester, TaskStatus.late);
    _expectArriving(tester, first, 0);
    await tester.pump(arriveStep);
    _expectArriving(tester, first, 70 / 640);
    _expectArriving(tester, second, 0);
    await tester.pump(flyIn - arriveStep);
    _expectArriving(tester, first, 1);
    _expectArriving(tester, second, 570 / 640);
    expect(container.toasts, isEmpty);
    expect(container.isTurning, isTrue);
    await tester.pump(arriveStep);
    await tester.pump(instant);

    _expectArriving(tester, second, 1);
    expect(container.toasts, [turnText]);
    expect(container.isTurning, isFalse);
    await settleTurn(tester);
    expectAllLanded(tester, container);
    expectAllAtRest(tester, ['old0', 'old1', 'new0']);
    expect(tester.hasRunningAnimations, isFalse);
    await letNoticesLeave(tester);
  });

  testWidgets('from a sunday the cards fly to the button of the next '
      'week', (tester) async {
    final sunday = today.addDays(3);
    final (container, clock) = await pumpLastMinute(
      tester,
      start: DateTime(2026, 12, 27, 23, 59),
      tasks: tasksOn(sunday, TaskStatus.todo, 1, 'old'),
    );

    clock.reach(tester, DateTime(2026, 12, 28));
    await tester.pump();
    expect(container.read(cardFlightsProvider).single.target, nextWeekPlace);

    await settleTurn(tester);
    expect(container.openCode, '2026-12-28');
    expect(cardsIn(tester, TaskStatus.late), ['old0']);
    expectAllLanded(tester, container);
    await letNoticesLeave(tester);
  });

  testWidgets('the tab that gets the cards does not jump', (tester) async {
    final (_, clock) = await pumpLastMinute(tester);
    final top = tester.getTopLeft(_newTab).dy;
    await strike(tester, clock);

    for (var step = 0; step < 40; step++) {
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.getTopLeft(_newTab).dy, closeTo(top, 0.01));
    }
    await waitForDatabase(tester);
    await settleTurn(tester);
    await letNoticesLeave(tester);
  });
}
