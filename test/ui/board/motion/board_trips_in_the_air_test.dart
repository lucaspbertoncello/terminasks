import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/columns/board_columns_view.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/motion/card_flights_layer.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';

import '../../../support/database/board_container.dart';
import '../../../support/motion/change_board.dart';
import '../../../support/motion/flying_cards.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/motion/trip_scene.dart';
import '../../../support/platform/window_visibility.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/pump/pump_themed.dart';
import '../../../support/pump/pump_until_done.dart';
import '../../../support/tasks/sample_task.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

void main() {
  testWidgets('a task that is deleted in the air takes its copy along, and '
      'gets no selection', (tester) async {
    final container = await pumpTwoTasks(tester);
    await takeOff(tester, container);

    await changeBoard(tester, container, (tasks) => tasks.delete('t1'));

    expect(flyingCopy('t1'), findsNothing);
    await tester.pump(wholeFlight);
    expect(cardPart('t1'), findsNothing);
    expect(container.selected, isNull);
    expectAllLanded(tester, container);
  });

  testWidgets('a card whose task is deleted in the air is not seen in its '
      'place either, and the others close its room at once', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: [
        ...tasksInARow(TaskStatus.doing, 1),
        ...tasksInARow(TaskStatus.done, 2, name: 'done'),
      ],
    );
    final top = topOf(tester, 'done0');
    await pumpUntilDone(tester, () => container.toggle('task0'));
    await waitForDatabase(tester);
    await tester.pump(const Duration(milliseconds: 330));
    final below = topOf(tester, 'done0');
    expect(below, greaterThan(top + 50));

    await changeBoard(tester, container, (tasks) => tasks.delete('task0'));

    expect(flyingCopy('task0'), findsNothing);
    expect(cardPart('task0'), findsNothing);
    expect(slotOf(tester, 'done0').top, top);
    expect(topOf(tester, 'done0'), closeTo(below, 0.001));
    await tester.pump(wholeFlight);
    expect(topOf(tester, 'done0'), top);
    expectAllLanded(tester, container);
  });

  testWidgets('a column that the filter hides takes the copy along', (
    tester,
  ) async {
    final container = await pumpTwoTasks(tester);
    await takeOff(tester, container);

    container
        .read(boardFilterProvider.notifier)
        .toggle(FilterFacet.status, 'todo');
    await tester.pump();
    await tester.pump();

    expect(flyingCopy('t1'), findsNothing);
    expect(columnOf(TaskStatus.done), findsNothing);
    expect(cardPart('t1'), findsNothing);
    expect(container.selected, isNull);
    expectAllLanded(tester, container);
  });

  for (final day in [saturday, anotherWeek]) {
    testWidgets('opening $day ends the flight at once', (tester) async {
      final container = await pumpTwoTasks(tester);
      await takeOff(tester, container);

      container.open(day);
      await tester.pump();

      expect(flyingCopy('t1'), findsNothing);
      expect(container.selected, isNull);
      expectAllLanded(tester, container);
      container.open(today);
      await waitForDatabase(tester);
      expectAllLanded(tester, container);
      await tester.pump(wholeFlight);
      await tester.pump(wholeFlight);
      expectAllLanded(tester, container);
    });
  }

  testWidgets('hiding the window ends the flight at once, with the selection '
      'and the focus', (tester) async {
    final container = await pumpTwoTasks(tester);
    await takeOff(tester, container);

    hideWindow(tester);
    await tester.pump(Duration.zero);
    expect(container.read(taskTripsProvider), isEmpty);
    expect(container.read(cardFlightsProvider), isEmpty);
    showWindow(tester);
    await tester.pump();
    await tester.pump();

    expectLanded(tester, container);
  });

  testWidgets('hiding the window before a write is drawn ends its trip too', (
    tester,
  ) async {
    final container = await pumpTwoTasks(tester);
    await container.toggle('t1');
    // The board hears of the write, and no frame is drawn.
    await tester.binding.delayed(Duration.zero);
    expect(container.read(taskTripsProvider), contains('t1'));

    hideWindow(tester);
    await tester.binding.delayed(Duration.zero);

    expect(container.read(taskTripsProvider), isEmpty);
    expect(container.read(cardFlightsProvider), isEmpty);
  });

  testWidgets('a board that leaves the screen ends the flight, and one that '
      'comes ends the trips that it finds', (tester) async {
    final container = await pumpUntilDone(
      tester,
      () => boardContainer(tasks: [sampleTask()]),
    );
    Future<void> show({required bool hasBoard}) async {
      await pumpThemed(
        tester,
        UncontrolledProviderScope(
          container: container,
          child: MotionPlaces(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (hasBoard) const BoardColumnsView(),
                const CardFlightsLayer(),
              ],
            ),
          ),
        ),
      );
      await waitForDatabase(tester);
    }

    await show(hasBoard: true);
    await takeOff(tester, container);

    await show(hasBoard: false);

    expect(flyingCopy('t1'), findsNothing);
    expectAllLanded(tester, container);

    await pumpUntilDone(tester, () => container.toggle('t1'));
    expect(container.read(taskTripsProvider), contains('t1'));
    await show(hasBoard: true);
    expectAllLanded(tester, container);
  });
}
