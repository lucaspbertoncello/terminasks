import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../support/drag/block_in_hand.dart';
import '../support/pixels/ground_of.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/tasks/agenda_tasks.dart';

typedef _Look = ({Color ground, double shadow});

/// The ground of the block of `noon` and how far its shadow goes, now.
_Look _lookOf(WidgetTester tester) {
  final block = agendaBlock('noon');
  // The first box has the ring and the shadow; the second, the ground.
  final boxes = find.descendant(of: block, matching: find.byType(DecoratedBox));
  return (
    ground: groundOf(tester, boxes.at(1))!,
    shadow: shadowsOf(tester, block)?.firstOrNull?.blurRadius ?? 0,
  );
}

/// Expects the block, which starts to change in this frame, to go from [before]
/// little by little: the ground in 140 ms, and the shadow in 160. Gives how it
/// ends.
Future<_Look> _expectSlowChange(WidgetTester tester, _Look before) async {
  expect(_lookOf(tester), before);
  await tester.pump(const Duration(milliseconds: 70));
  final half = _lookOf(tester);
  await tester.pump(const Duration(milliseconds: 60));
  final groundAlmost = _lookOf(tester).ground;
  await tester.pump(const Duration(milliseconds: 11));
  final ground = _lookOf(tester).ground;
  await tester.pump(const Duration(milliseconds: 9));
  final shadowAlmost = _lookOf(tester).shadow;
  await tester.pump(const Duration(milliseconds: 11));
  final after = _lookOf(tester);

  expect(half.ground, isNot(anyOf(before.ground, after.ground)));
  expect(half.shadow, isNot(anyOf(before.shadow, after.shadow)));
  expect(groundAlmost, isNot(after.ground));
  expect(ground, after.ground);
  expect(shadowAlmost, isNot(after.shadow));
  await tester.pump(const Duration(seconds: 1));
  expect(_lookOf(tester), after);
  return after;
}

void main() {
  testWidgets('the ground and the shadow of a block change little by little '
      'when it is taken, and when it is let go', (tester) async {
    await pumpAgendaDay(tester, tasks: [timedTask('noon', start: 12, end: 14)]);
    final still = _lookOf(tester);
    expect(still.shadow, 0);

    final hand = await BlockInHand.take(tester, 'noon');
    final held = await _expectSlowChange(tester, still);
    expect(held.shadow, greaterThan(0));

    // Back in its place, the block is not under the mouse.
    await hand.bringToDay(Day(2026, 12, 25));
    await hand.loseMouse();
    final back = await _expectSlowChange(tester, held);
    expect(back, still);
  }, variant: onWindows);
}
