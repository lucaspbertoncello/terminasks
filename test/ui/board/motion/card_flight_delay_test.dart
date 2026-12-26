import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/card/task_card_view.dart';
import 'package:terminasks/ui/board/motion/card_flight.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';
import 'package:terminasks/ui/board/motion/day_flight_path.dart';
import 'package:terminasks/ui/board/week/week_places.dart';

import '../../../support/motion/flying_cards.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/motion/seen_through_fades.dart';
import '../../../support/motion/trip_scene.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_week.dart';
import '../../../support/tasks/sample_task.dart';

const Duration _delay = Duration(milliseconds: 110);

/// Sends the card of `t1` to the tab of [saturday] after a [_delay], and writes
/// down in [landed] whether it got there.
Future<Rect> _send(
  WidgetTester tester,
  ProviderContainer container,
  List<bool> landed,
) async {
  final from = shownOf(tester, 't1');
  final landing = container
      .read(cardFlightsProvider.notifier)
      .fly(
        task: sampleTask(),
        isNarrow: false,
        from: from,
        kind: FlightKind.toDay,
        target: placeOfDay(saturday),
        delay: _delay,
      );
  unawaited(landing.then(landed.add));
  await tester.pump();
  await tester.pump();
  return from;
}

/// Where the middle of the copy of `t1` is seen.
Offset _middle(WidgetTester tester) => tester.getCenter(flyingCopy('t1'));

void main() {
  testWidgets('a copy that waits stays over its card, already lifted', (
    tester,
  ) async {
    final container = await pumpTwoTasks(tester);
    final from = await _send(tester, container, []);

    for (final step in [Duration.zero, _delay]) {
      await tester.pump(step);
      expect(
        _middle(tester),
        offsetMoreOrLessEquals(from.center, epsilon: 0.01),
      );
      expect(seenThroughFades(tester, flyingCopy('t1')), 1);
      expect(isVeiled(tester, cardPart('t1')), isTrue);
      final copy = tester.widget<TaskCardView>(
        find.ancestor(
          of: flyingCopy('t1'),
          matching: find.byType(TaskCardView),
        ),
      );
      expect(copy.isLifted, isTrue);
    }
    await tester.pump(wholeFlight);
  });

  testWidgets('after its delay a copy takes the whole time of its flight', (
    tester,
  ) async {
    final container = await pumpTwoTasks(tester);
    final landed = <bool>[];
    final from = await _send(tester, container, landed);
    final tab = tester.getRect(weekPart('day:${saturday.code}'));

    await tester.pump(_delay + dayFlight * 0.5);
    expect(
      _middle(tester),
      offsetMoreOrLessEquals(
        from.center + departurePose(from, tab, 0.5).by,
        epsilon: 0.5,
      ),
    );
    await tester.pump(dayFlight * 0.5 - const Duration(milliseconds: 10));
    expect(flyingCopy('t1'), findsOneWidget);
    expect(landed, isEmpty);
    await tester.pump(const Duration(milliseconds: 11));

    expect(flyingCopy('t1'), findsNothing);
    expect(landed, [true]);
  });
}
