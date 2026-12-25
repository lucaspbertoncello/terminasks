import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/motion/card_flight.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';
import 'package:terminasks/ui/board/motion/flight_path.dart';

import '../../../support/motion/flying_cards.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/motion/trip_scene.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/pump/pump_until_done.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

Future<void> _toggle(WidgetTester tester, ProviderContainer container) async {
  await pumpUntilDone(tester, () => container.toggle('task0'));
  await waitForDatabase(tester);
}

/// How long the copy of the task [id], where it is now, takes to get to the
/// place of its card.
Duration _timeOf(WidgetTester tester, String id) {
  final way = copyOf(tester, id).topLeft - slotOf(tester, id).topLeft;
  return flightDuration(way.distance);
}

void main() {
  testWidgets(
    'a copy that turns back in the air is as large as it was seen, and '
    'lands with the size of its place',
    (tester) async {
      final container = await pumpDay(
        tester,
        tasks: tasksInARow(TaskStatus.todo, 2),
      );
      await _toggle(tester, container);
      await tester.pump(_timeOf(tester, 'task0') * 0.5);
      final seen = tester.getRect(flyingCopy('task0'));
      expect(seen.width, greaterThan(slotOf(tester, 'task0').width + 8));

      await _toggle(tester, container);

      expect(
        tester.getRect(flyingCopy('task0')),
        rectMoreOrLessEquals(seen, epsilon: 1),
      );
      await tester.pump(
        _timeOf(tester, 'task0') - const Duration(milliseconds: 10),
      );
      expect(
        tester.getRect(flyingCopy('task0')),
        rectMoreOrLessEquals(slotOf(tester, 'task0'), epsilon: 1),
      );
    },
  );

  testWidgets('a copy that is sent to another day in the air leaves as large '
      'as it was seen', (tester) async {
    final container = await pumpTwoTasks(tester, day: saturday);
    await pumpUntilDone(
      tester,
      () => container.read(taskActionsProvider).move('t1', TaskStatus.doing),
    );
    await waitForDatabase(tester);
    await tester.pump(_timeOf(tester, 't1') * 0.5);
    final seen = tester.getRect(flyingCopy('t1'));
    expect(seen.width, greaterThan(slotOf(tester, 't1').width + 4));

    await depart(tester, container);

    final flight = container.read(cardFlightsProvider).single;
    expect(flight.kind, FlightKind.toDay);
    expect(
      tester.getRect(flyingCopy('t1')),
      rectMoreOrLessEquals(seen, epsilon: 1),
    );
  });
}
