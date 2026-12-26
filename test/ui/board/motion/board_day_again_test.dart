import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../../../support/motion/day_scene.dart';
import '../../../support/motion/flying_cards.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/motion/trip_scene.dart';
import '../../../support/platform/window_visibility.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/pump/pump_layers.dart';

const Duration _soon = Duration(milliseconds: 60);

void main() {
  testWidgets('another day opened while the cards go away only changes which '
      'ones come in', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: [...twoDays, ...tasksOn(saturday, TaskStatus.todo, 1, 'last')],
    );
    container.open(friday);
    await tester.pump();
    await tester.pump(_soon);

    container.open(saturday);
    await tester.pump();
    final gone = leave.transform(60 / 140);
    expectSeen(tester, 'old0', aside: -16 * gone, opacity: 1 - gone);
    await tester.pump(dayInDelay - _soon);

    expect(cardPart('old0'), findsNothing);
    expect(cardPart('new0'), findsNothing);
    expectSeen(tester, 'last0', aside: 22, opacity: 0);
  });

  testWidgets('the day after and, 60 ms later, the day before end on the first '
      'one, with its cards coming from the left', (tester) async {
    final container = await pumpTwoDays(tester);
    final places = [
      for (final id in ['old0', 'old1']) slotOf(tester, id),
    ];
    container.open(friday);
    await tester.pump();
    await tester.pump(_soon);

    container.open(today);
    await tester.pump();
    await tester.pump(dayInDelay - _soon);
    expectSeen(tester, 'old0', aside: -22, opacity: 0);
    await tester.pump(const Duration(seconds: 1));

    for (final (index, id) in ['old0', 'old1'].indexed) {
      expectAtRest(tester, id);
      expect(tester.getRect(cardPart(id)), places[index]);
    }
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('cards that are still coming in leave from where they are seen', (
    tester,
  ) async {
    final container = await pumpTwoDays(tester);
    container.open(friday);
    await tester.pump();
    await tester.pump(dayInDelay);
    await tester.pump(const Duration(milliseconds: 34) + dayIn * 0.25);
    final (aside, seen) = (asideOf(tester, 'new0'), opacityOf(tester, 'new0'));
    expect(seen, inExclusiveRange(0.3, 0.95));

    container.open(today);
    await tester.pump();

    expectSeen(tester, 'new0', aside: aside, opacity: seen);
    await tester.pump(dayOut * 0.5);
    final gone = leave.transform(0.5);
    expectSeen(
      tester,
      'new0',
      aside: aside + (16 - aside) * gone,
      opacity: seen * (1 - gone),
    );
  });

  for (final every in [30, 60, 200]) {
    testWidgets('ten days in a row, one each $every ms, end on the last one', (
      tester,
    ) async {
      final last = today.addDays(10);
      final container = await pumpDay(
        tester,
        tasks: [
          for (var index = 0; index <= 10; index++)
            ...tasksOn(today.addDays(index), TaskStatus.todo, 2, 'day$index-'),
        ],
      );

      for (var index = 1; index <= 10; index++) {
        container.open(today.addDays(index));
        await tester.pump();
        await tester.pump(Duration(milliseconds: every));
      }
      await waitForDatabase(tester);
      await tester.pump(dayInDelay);
      await tester.pump(const Duration(seconds: 1));

      expect(find.byKey(ValueKey('day:${last.code}')), findsOneWidget);
      expect(cardPart('day9-0'), findsNothing);
      expectAllAtRest(tester, ['day10-0', 'day10-1']);
      await tester.pump(const Duration(milliseconds: 1));
      expect(tester.hasRunningAnimations, isFalse);
    });
  }

  testWidgets('the form opened while the cards go away does not keep the new '
      'ones out', (tester) async {
    final container = await pumpTwoDays(tester);
    container.open(friday);
    await tester.pump();

    layersOf(tester).open(const TaskFormLayer(NewTaskTarget()));
    await tester.pump(dayInDelay);
    await tester.pump(const Duration(seconds: 1));

    expect(cardPart('old0'), findsNothing);
    expectAtRest(tester, 'new0');
  });

  testWidgets('a filter chosen while the cards go away counts for the new '
      'ones', (tester) async {
    final container = await pumpTwoDays(tester);
    container.open(friday);
    await tester.pump();
    await tester.pump(_soon);

    container
        .read(boardFilterProvider.notifier)
        .toggle(FilterFacet.status, 'todo');
    await tester.pump();
    expect(opacityOf(tester, 'old0'), inExclusiveRange(0, 1));
    await tester.pump(dayInDelay - _soon);

    expectSeen(tester, 'new0', aside: 22, opacity: 0);
    expect(cardPart('done0'), findsNothing);
  });

  testWidgets('the window hidden while the cards go away shows the new day in '
      'its first frame', (tester) async {
    final container = await pumpTwoDays(tester);
    container.open(friday);
    await tester.pump();
    await tester.pump(_soon);

    hideWindow(tester);
    await tester.binding.delayed(const Duration(seconds: 5));
    showWindow(tester);
    await tester.pump();

    expect(cardPart('old0'), findsNothing);
    expectAllAtRest(tester, ['new0', 'new1', 'done0']);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a day opened with the window hidden is whole in the first '
      'frame', (tester) async {
    final container = await pumpTwoDays(tester);

    hideWindow(tester);
    container.open(friday);
    await tester.binding.delayed(dayInDelay);
    showWindow(tester);
    await tester.pump();

    expectAllAtRest(tester, ['new0', 'new1', 'done0']);
  });

  testWidgets('a card in the air is not left out of sight by another day nor '
      'on the way back', (tester) async {
    final container = await pumpTwoTasks(tester);
    await takeOff(tester, container);

    container.open(saturday);
    await tester.pump();
    expect(flyingCopy('t1'), findsNothing);
    await tester.pump(wholeFlight);
    expect(cardPart('t1'), findsNothing);
    container.open(today);
    await tester.pump();
    await tester.pump(wholeFlight);

    expectAtRest(tester, 't1');
    expectAllLanded(tester, container);
  });
}
