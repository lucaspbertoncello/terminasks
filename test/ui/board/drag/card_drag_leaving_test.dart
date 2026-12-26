import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/drag/card_in_hand.dart';
import '../../../support/motion/day_scene.dart';
import '../../../support/motion/flying_cards.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/motion/trip_scene.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/pump/pump_until_done.dart';

const Duration _step = Duration(milliseconds: 20);

/// Shows [saturday] with `t0` to `t3` under way, and completes `t0`: its copy
/// flies to [today], and its place is still among the others.
Future<ProviderContainer> _sendFirstAway(WidgetTester tester) async {
  final container = await pumpDay(
    tester,
    tasks: tasksOn(saturday, TaskStatus.doing, 4, 't'),
  );
  container.open(saturday);
  await waitForDatabase(tester);
  await tester.pump(wholeFlight);
  await pumpUntilDone(tester, () => container.toggle('t0'));
  await waitForDatabase(tester);
  expect(flyingCopy('t0'), findsOneWidget);
  return container;
}

/// The cards under way, without the one that is leaving.
List<String> _staying(WidgetTester tester) {
  return cardsIn(tester, TaskStatus.doing)..remove('t0');
}

void main() {
  testWidgets('a card that leaves from above the frame takes nothing from its '
      'place, and one place down is another order', (tester) async {
    final container = await _sendFirstAway(tester);
    final hand = await CardInHand.take(tester, 't1');

    await landCopy(tester, 't0');
    await tester.pump();
    expect(cardsIn(tester, TaskStatus.doing), ['t1', 't2', 't3']);
    await tester.pump(dragRoom);
    await hand.bringOver(TaskStatus.doing, 't2', above: 5);
    expect(cardsIn(tester, TaskStatus.doing), ['t2', 't1', 't3']);
    await hand.drop();
    await settleDrop(tester);

    expect(cardsIn(tester, TaskStatus.doing), ['t2', 't1', 't3']);
    expectAllLanded(tester, container);
    await tester.pump(const Duration(seconds: 4));
  }, variant: onWindows);

  testWidgets('dropped one place down while the other one leaves, it stays '
      'there', (tester) async {
    final container = await _sendFirstAway(tester);
    final hand = await CardInHand.take(tester, 't1');
    await hand.bringOver(TaskStatus.doing, 't2', above: 5);
    expect(_staying(tester), ['t2', 't1', 't3']);

    await hand.drop();
    for (var time = Duration.zero; time < dayFlight; time += _step) {
      expect(_staying(tester), ['t2', 't1', 't3']);
      await tester.pump(_step);
    }

    await settleDrop(tester);
    expect(cardsIn(tester, TaskStatus.doing), ['t2', 't1', 't3']);
    expectAllLanded(tester, container);
    await tester.pump(const Duration(seconds: 4));
  }, variant: onWindows);

  for (final (name, wait) in [
    ('after the other one left', dayFlight + _step),
    ('while the other one leaves', dayFlight - fallTime * 0.5),
  ]) {
    testWidgets('cancelled $name, it goes back above the neighbor that it had '
        'below', (tester) async {
      final container = await _sendFirstAway(tester);
      final hand = await CardInHand.take(tester, 't1');
      await hand.bringTo(const Offset(1600, 500));
      await tester.pump(wait);
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      for (var time = Duration.zero; time < dayFlight; time += _step) {
        await tester.pump();
        expect(_staying(tester), ['t1', 't2', 't3']);
        await tester.pump(_step);
      }

      expect(isDragging(container), isFalse);
      expect(tester.getRect(cardPart('t1')), slotOf(tester, 't1'));
      await hand.release();
      await settleDrop(tester);
      expectAllLanded(tester, container);
      await tester.pump(const Duration(seconds: 4));
    }, variant: onWindows);
  }
}
