import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';

import '../support/clock/moved_clock.dart';
import '../support/drag/card_in_hand.dart';
import '../support/input/click_on.dart';
import '../support/motion/day_scene.dart';
import '../support/motion/flying_cards.dart';
import '../support/motion/last_minute.dart';
import '../support/motion/watch_builds.dart';
import '../support/pump/pump_calendar.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_week.dart';

/// Shows the app in the middle of the flights to the tab of the new day.
Future<(ProviderContainer, MovedClock)> _pumpTurning(
  WidgetTester tester,
) async {
  final (container, clock) = await pumpLastMinute(tester);
  await strike(tester, clock);
  await tester.pump(const Duration(milliseconds: 300));
  expect(container.isTurning, isTrue);
  return (container, clock);
}

void main() {
  testWidgets('in the middle of the turn a new task, two clicks on a card and '
      'a drag do nothing, and after it they do', (tester) async {
    final (container, _) = await _pumpTurning(tester);

    await clickOn(tester, newTaskButton);
    await clickOn(tester, cardPart('done0', 'title'));
    await clickOn(tester, cardPart('done0', 'title'));
    expect(container.read(openLayerProvider), isNull);
    final idle = await CardInHand.take(tester, 'done0');
    expect(isDragging(container), isFalse);
    await idle.release();
    await settleTurn(tester);

    final hand = await CardInHand.take(tester, 'new0');
    expect(isDragging(container), isTrue);
    await hand.drop();
    await settleDrop(tester);
    await openTask(tester, 'new0');
    expect(formBox, findsOneWidget);
    await letNoticesLeave(tester);
  });

  testWidgets('the calendar closes when the day begins to turn', (
    tester,
  ) async {
    final (_, clock) = await pumpLastMinute(tester);
    await clickOnDate(tester);
    expect(calendarPanel, findsOneWidget);

    await strike(tester, clock);

    expect(calendarPanel, findsNothing);
    await settleTurn(tester);
    await letNoticesLeave(tester);
  });

  testWidgets('a click on another tab in the middle does not stop the turn, '
      'which ends with the new day open', (tester) async {
    final (container, _) = await _pumpTurning(tester);
    final opened = <String>[];
    container.listen(openDayProvider, (_, day) => opened.add(day.code));

    await clickOn(tester, weekPart('day:2026-12-26'));
    await settleTurn(tester);
    expect(opened, ['2026-12-26', friday.code]);

    expect(container.openCode, friday.code);
    expect(container.isTurning, isFalse);
    expect(container.toasts, [turnText]);
    expectAllLanded(tester, container);
    expectAllAtRest(tester, ['old0', 'old1', 'new0']);
    await letNoticesLeave(tester);
  });

  testWidgets('a click on the tab of the new day in the middle opens it at '
      'once, with no card left unseen in it', (tester) async {
    final (container, _) = await _pumpTurning(tester);

    await clickOn(tester, weekPart('day:${friday.code}'));
    await waitForDatabase(tester);
    await tester.pump(const Duration(seconds: 1));
    await waitForDatabase(tester);
    expect(container.isTurning, isFalse);
    expect(container.toasts, [turnText]);
    await settleTurn(tester);

    expect(container.openCode, friday.code);
    expectAllLanded(tester, container);
    expectAllAtRest(tester, ['old0', 'old1', 'new0']);
    await letNoticesLeave(tester);
  });

  testWidgets('a click on another tab while the late cards arrive opens it, '
      'and the turn is over', (tester) async {
    final (container, clock) = await pumpLastMinute(tester);
    await strike(tester, clock);
    await letLeave(tester);
    await letDayIn(tester);
    await tester.pump(lateDelay);
    await tester.pump(flyIn * 0.3);

    await clickOn(tester, weekPart('day:2026-12-26'));
    await tester.pump();
    await tester.pump(instant);
    expect(container.isTurning, isFalse);
    expect(container.toasts, [turnText]);
    await settleTurn(tester);

    expect(container.openCode, '2026-12-26');
    expect(cardPart('old0'), findsNothing);
    await letNoticesLeave(tester);
  });

  testWidgets(
    'a late card cannot be done while it arrives, and in its place it '
    'can',
    (tester) async {
      final (container, clock) = await pumpLastMinute(tester);
      await strike(tester, clock);
      await letLeave(tester);
      await letDayIn(tester);
      await tester.pump(lateDelay);
      await tester.pump(flyIn * 0.5);
      expect(container.isTurning, isTrue);

      await clickOn(tester, cardPart('old0', 'box'));
      await settleTurn(tester);
      expect(cardsIn(tester, TaskStatus.late), contains('old0'));

      await clickOn(tester, cardPart('old0', 'box'));
      await settleTurn(tester);
      expect(cardsIn(tester, TaskStatus.done), contains('old0'));
      await letNoticesLeave(tester);
    },
  );

  testWidgets('no card is built again while the late ones arrive', (
    tester,
  ) async {
    final (container, clock) = await pumpLastMinute(tester);
    await strike(tester, clock);
    await letLeave(tester);
    await letDayIn(tester);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(instant);
    final built = watchBuilds();

    await tester.pump(flyIn * 0.2);
    await tester.pump(flyIn * 0.2);

    expect(container.isTurning, isTrue);
    expect(
      built.map((type) => '$type'),
      isNot(contains(anyOf('TaskCard', 'TaskCardView'))),
    );
    await settleTurn(tester);
    await letNoticesLeave(tester);
  });

  testWidgets('a card that is in the air when the day turns lands, and the '
      'turn is only told', (tester) async {
    final (container, clock) = await pumpLastMinute(tester);
    await clickOn(tester, cardPart('old0', 'box'));
    await waitForDatabase(tester);
    expect(flyingCopy('old0'), findsOneWidget);

    await strike(tester, clock);
    await waitForDatabase(tester);

    expect(container.isTurning, isFalse);
    expect(container.read(cardFlightsProvider).single.task.id, 'old0');
    expect(container.openCode, '2026-12-24');
    expect(container.toasts, ['virou o dia: 1 tarefa foi para atrasado']);
    await settleTurn(tester);
    expect(cardPart('old0'), findsOneWidget);
    expect(cardPart('old1'), findsNothing);
    await letNoticesLeave(tester);
  });
}
