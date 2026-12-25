import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/motion/day_change_motion.dart';
import 'package:terminasks/ui/board/motion/day_move.dart';

import '../../../support/motion/day_scene.dart';
import '../../../support/motion/seen_through_fades.dart';
import '../../../support/pump/pump_themed.dart';

const Rect _place = Rect.fromLTWH(50, 100, 400, 100);
const Duration _delay = Duration(milliseconds: 60);
final Finder _card = find.byKey(const ValueKey('card'));

Future<void> _pump(
  WidgetTester tester,
  DayMove? move, {
  bool isSettled = true,
  bool isMotionReduced = false,
}) {
  return pumpThemed(
    tester,
    Stack(
      children: [
        Positioned.fromRect(
          rect: _place,
          child: DayChangeMotion(
            move: move,
            isSettled: isSettled,
            child: const SizedBox(key: ValueKey('card')),
          ),
        ),
      ],
    ),
    isMotionReduced: isMotionReduced,
  );
}

void _expectSeen(WidgetTester tester, double aside, double opacity) {
  expect(tester.getTopLeft(_card).dx - _place.left, closeTo(aside, 0.01));
  expect(tester.getTopLeft(_card).dy, _place.top);
  expect(seenThroughFades(tester, _card), closeTo(opacity, 0.001));
}

DayMove _into({bool isLater = true}) {
  return DayMove.into(isLater: isLater, delay: _delay);
}

void main() {
  testWidgets('a card with nothing to do is in its place', (tester) async {
    await _pump(tester, null);

    _expectSeen(tester, 0, 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  for (final (isLater, side) in [(true, 1), (false, -1)]) {
    final when = isLater ? 'a later' : 'an earlier';

    testWidgets('a card of before $when day goes 16 px to the other side in '
        '140 ms', (tester) async {
      await _pump(tester, null);
      await _pump(tester, DayMove.away(isLater: isLater));

      _expectSeen(tester, 0, 1);
      for (final milliseconds in [70, 60, 10]) {
        await tester.pump(Duration(milliseconds: milliseconds));
        final gone = leave.transform(switch (milliseconds) {
          70 => 0.5,
          60 => 130 / 140,
          _ => 1,
        });
        _expectSeen(tester, -16 * side * gone, 1 - gone);
      }
      await tester.pump(const Duration(milliseconds: 1));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('a card of $when day waits, and comes from 22 px of its side '
        'in 380 ms', (tester) async {
      await _pump(tester, _into(isLater: isLater));

      _expectSeen(tester, 22.0 * side, 0);
      await tester.pump(_delay);
      _expectSeen(tester, 22.0 * side, 0);
      await tester.pump(dayIn * 0.5);
      final halfway = glide.transform(0.5);
      _expectSeen(tester, 22 * side * (1 - halfway), halfway);
      await tester.pump(dayIn * 0.5 - const Duration(milliseconds: 10));
      final nearly = glide.transform(370 / 380);
      _expectSeen(tester, 22 * side * (1 - nearly), nearly);
      await tester.pump(const Duration(milliseconds: 10));
      _expectSeen(tester, 0, 1);
      await tester.pump(const Duration(milliseconds: 1));
      expect(tester.hasRunningAnimations, isFalse);
    });
  }

  testWidgets('the same movement does not begin again, and one that is taken '
      'back goes on to the end', (tester) async {
    final move = _into();
    await _pump(tester, move);
    await tester.pump(_delay + dayIn * 0.5);
    final halfway = glide.transform(0.5);

    await _pump(tester, move);
    _expectSeen(tester, 22 * (1 - halfway), halfway);
    await _pump(tester, null, isSettled: false);
    _expectSeen(tester, 22 * (1 - halfway), halfway);
    await tester.pump(dayIn * 0.5);

    _expectSeen(tester, 0, 1);
  });

  testWidgets('a card that settles is in its place at once', (tester) async {
    await _pump(tester, DayMove.away(isLater: true));
    await tester.pump(dayOut);
    _expectSeen(tester, -16, 0);

    await _pump(tester, null);

    _expectSeen(tester, 0, 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('with motion reduced it comes in at once', (tester) async {
    final move = DayMove.into(isLater: true, delay: Duration.zero);
    await _pump(tester, move, isMotionReduced: true);

    _expectSeen(tester, 0, 1);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
