import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/card/task_card.dart';

import '../../../support/input/has_focus.dart';
import '../../../support/motion/day_scene.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/motion/reduce_motion.dart';
import '../../../support/motion/trip_scene.dart';
import '../../../support/motion/watch_builds.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

void main() {
  testWidgets('the cards of before go 16 px to the left, with the date, the '
      'week and the summary already of the new day', (tester) async {
    final container = await pumpTwoDays(tester);
    expect(find.text('0 de 2'), findsOneWidget);

    container.open(friday);
    await tester.pump();

    expect(find.text('sexta-feira'), findsOneWidget);
    expect(find.text('1 de 3'), findsOneWidget);
    for (final milliseconds in [0, 70, 50]) {
      await tester.pump(Duration(milliseconds: milliseconds));
    }
    // 10 ms before the new ones take their place.
    final gone = leave.transform(120 / 140);
    for (final id in ['old0', 'old1']) {
      expectSeen(tester, id, aside: -16 * gone, opacity: 1 - gone);
    }
    expect(cardPart('new0'), findsNothing);
    await tester.pump(const Duration(milliseconds: 10));
    expect(cardPart('old0'), findsNothing);
    expect(cardPart('new0'), findsOneWidget);
  });

  testWidgets('halfway out they are halfway of its curve', (tester) async {
    final container = await pumpTwoDays(tester);

    container.open(friday);
    await tester.pump();
    expectAtRest(tester, 'old0');
    await tester.pump(dayOut * 0.5);

    final gone = leave.transform(0.5);
    expectSeen(tester, 'old0', aside: -16 * gone, opacity: 1 - gone);
  });

  testWidgets('130 ms later the new ones come from 22 px to the right, each '
      'column 34 ms after the one before and each row 26 ms after the one '
      'above', (tester) async {
    final container = await pumpTwoDays(tester);
    container.open(friday);
    await tester.pump();
    await tester.pump(dayInDelay);

    // The column of the late ones counts, though it is not there.
    final delays = {'new0': 34, 'new1': 60, 'done0': 102};
    for (final id in delays.keys) {
      expectSeen(tester, id, aside: 22, opacity: 0);
    }
    var now = 0;
    for (final time in [34, 60, 102, 224, 250, 292, 404, 430, 472]) {
      await tester.pump(Duration(milliseconds: time - now));
      now = time;
      for (final MapEntry(key: id, value: delay) in delays.entries) {
        final way = ((time - delay) / 380).clamp(0.0, 1.0);
        final seen = glide.transform(way);
        expectSeen(tester, id, aside: 22 * (1 - seen), opacity: seen);
      }
    }
    await tester.pump(const Duration(milliseconds: 10));
    expectAllAtRest(tester, delays.keys);
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('an earlier day comes from the left, and the later one goes to '
      'the right', (tester) async {
    final container = await pumpTwoDays(tester);
    container.open(friday);
    await tester.pump();
    await tester.pump(dayInDelay);
    await tester.pump(const Duration(seconds: 1));

    container.open(today);
    await tester.pump();
    await tester.pump(dayOut * 0.5);
    final gone = leave.transform(0.5);
    expectSeen(tester, 'new0', aside: 16 * gone, opacity: 1 - gone);
    await tester.pump(dayInDelay - dayOut * 0.5);

    expectSeen(tester, 'old0', aside: -22, opacity: 0);
  });

  testWidgets('after an empty day the new cards come in at once', (
    tester,
  ) async {
    final container = await pumpDay(
      tester,
      tasks: tasksOn(friday, TaskStatus.todo, 1, 'new'),
    );

    container.open(friday);
    await tester.pump();

    expectSeen(tester, 'new0', aside: 22, opacity: 0);
    await tester.pump(const Duration(milliseconds: 34) + dayIn * 0.5);
    expect(opacityOf(tester, 'new0'), closeTo(glide.transform(0.5), 0.002));
    await tester.pump(dayIn * 0.5);
    expectAtRest(tester, 'new0');
  });

  testWidgets('the cards that go away take neither the mouse nor the focus', (
    tester,
  ) async {
    final container = await pumpTwoDays(tester);
    await tester.tapAt(tester.getCenter(cardPart('old0')));
    await tester.pump();
    expect(hasFocus(tester, cardPart('old0')), isTrue);

    container.open(friday);
    await tester.pump();
    await tester.pump(dayOut * 0.5);

    expect(hasFocus(tester, cardPart('old0')), isFalse);
    await tester.tapAt(tester.getCenter(cardPart('old1')));
    await tester.pump();
    expect(hasFocus(tester, cardPart('old1')), isFalse);
    expect(container.selected, 'old0');
  });

  testWidgets('with motion reduced the new day is there in one frame', (
    tester,
  ) async {
    reduceMotion(tester);
    final container = await pumpTwoDays(tester);

    container.open(friday);
    await tester.pump();

    expect(cardPart('old0'), findsNothing);
    expectAllAtRest(tester, ['new0', 'new1', 'done0']);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('no card is built again on its way', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: [
        ...tasksInARow(TaskStatus.doing, 30, name: 'old'),
        ...tasksOn(friday, TaskStatus.doing, 30, 'new'),
      ],
    );
    container.open(friday);
    await tester.pump();
    final built = watchBuilds();
    Future<void> advance() => tester.pump(const Duration(milliseconds: 20));

    for (var frame = 0; frame < 6; frame++) {
      await advance();
    }
    expect(opacityOf(tester, 'old0'), lessThan(0.5));
    expect(built, isNot(contains(TaskCard)));
    await advance();
    expect(cardPart('new29'), findsOneWidget);
    built.clear();
    for (var frame = 0; frame < 20; frame++) {
      await advance();
    }

    expect(opacityOf(tester, 'new0'), greaterThan(0.9));
    expect(built, isNot(contains(TaskCard)));
  });
}
