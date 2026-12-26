import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../../support/database/refused_writes.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/motion/flying_cards.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/pump/pump_until_done.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

const Duration _part = Duration(milliseconds: 200);

Future<void> _toggle(
  WidgetTester tester,
  ProviderContainer container,
  String id,
) async {
  await pumpUntilDone(
    tester,
    () => container.read(taskActionsProvider).toggle(id),
  );
  await waitForDatabase(tester);
}

/// The box that the card of the task [id] shows, in the column of [status].
Finder _boxIn(TaskStatus status, String id, String box) {
  return find.descendant(
    of: find.descendant(of: columnOf(status), matching: cardPart(id)),
    matching: find.text(box),
  );
}

void main() {
  testWidgets('a task toggled again in the air flies back from where its copy '
      'is seen', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 2),
    );
    await _toggle(tester, container, 'task0');
    await tester.pump(_part);
    final seen = copyOf(tester, 'task0');
    final first = container.read(taskTripsProvider)['task0'];

    await _toggle(tester, container, 'task0');

    expect(container.read(taskTripsProvider)['task0'], isNot(first));
    expect(copyOf(tester, 'task0'), rectMoreOrLessEquals(seen, epsilon: 0.01));
    await tester.pump(_part);
    expect(copyOf(tester, 'task0').left, lessThan(seen.left - 20));
    await tester.pump(wholeFlight);
    expect(_boxIn(TaskStatus.todo, 'task0', '[!]'), findsOneWidget);
    expectAllLanded(tester, container);
  });

  testWidgets('the landing of the first flight does not end the trip of an '
      'action that is still to be saved', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 2),
    );
    await _toggle(tester, container, 'task0');
    final flight = container.read(cardFlightsProvider).single;
    final trips = container.read(taskTripsProvider.notifier);
    final back = tasksInARow(TaskStatus.todo, 2).first;
    final number = trips.start(before: flight.task, after: back);

    container.read(cardFlightsProvider.notifier).land(flight.id);
    await tester.pump();
    await tester.pump();

    expect(container.read(taskTripsProvider)['task0']?.number, number);
    trips.end('task0', number);
    await tester.pump(wholeFlight);
    expectAllLanded(tester, container);
  });

  testWidgets('two cards in the air land each one in its place', (
    tester,
  ) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 3),
    );
    await _toggle(tester, container, 'task0');
    await tester.pump(_part);
    final first = copyOf(tester, 'task0');

    await _toggle(tester, container, 'task1');

    expect(copyOf(tester, 'task0'), rectMoreOrLessEquals(first));
    expect(flyingCopy('task1'), findsOneWidget);
    expect(slotOf(tester, 'task0').top, greaterThan(first.top));
    await tester.pump(wholeFlight);
    await tester.pump();
    for (final id in ['task0', 'task1']) {
      expect(tester.getRect(cardPart(id)), slotOf(tester, id));
      expect(_boxIn(TaskStatus.done, id, '[x]'), findsOneWidget);
    }
    expect(topOf(tester, 'task1'), lessThan(topOf(tester, 'task0')));
    expectAllLanded(tester, container);
  });

  testWidgets('a write that the database refuses moves nothing, and the status '
      'bar says why', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 2),
    );
    await tester.runAsync(
      () => refuseChanges(container.read(appDatabaseProvider), 'task0'),
    );
    final place = tester.getRect(cardPart('task0'));

    await _toggle(tester, container, 'task0');

    expect(tester.getRect(cardPart('task0')), place);
    expect(tester.hasRunningAnimations, isFalse);
    expect(container.read(statusMessageProvider), isNotNull);
    expectAllLanded(tester, container);
  });

  for (final (id, where) in [
    ('task0', 'the place it had'),
    ('task1', 'the top of its column'),
  ]) {
    testWidgets('a task toggled twice before the screen is drawn again is at '
        'once in $where, and nothing flies', (tester) async {
      final container = await pumpDay(
        tester,
        tasks: tasksInARow(TaskStatus.todo, 2),
      );
      final top = tester.getRect(cardPart('task0'));
      final flights = <Object>[];
      container.listen(cardFlightsProvider, (_, now) => flights.addAll(now));
      final actions = container.read(taskActionsProvider);

      // No frame is drawn until both are saved.
      final changes = await Future.wait([
        actions.toggle(id),
        actions.toggle(id),
      ]);
      expect(changes, everyElement(isNotNull));
      await waitForDatabase(tester);

      expect(flights, isEmpty);
      expect(slotOf(tester, id), top);
      expect(_boxIn(TaskStatus.todo, id, '[!]'), findsOneWidget);
      expect(container.read(selectedTaskProvider), id);
      expect(hasFocus(tester, cardPart(id)), isTrue);
      expectAllLanded(tester, container);
    });
  }

  testWidgets('a task toggled twice, with the screen drawn in between, ends as '
      'the last one left it', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 2),
    );
    final actions = container.read(taskActionsProvider);

    await pumpUntilDone(
      tester,
      () => Future.wait([actions.toggle('task0'), actions.toggle('task0')]),
    );
    await waitForDatabase(tester);
    await tester.pump(wholeFlight);
    await tester.pump();

    expect(_boxIn(TaskStatus.todo, 'task0', '[!]'), findsOneWidget);
    expect(tester.getRect(cardPart('task0')), slotOf(tester, 'task0'));
    expectAllLanded(tester, container);
  });
}
