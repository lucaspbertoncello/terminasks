import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/motion/card_arrivals.dart';
import 'package:terminasks/ui/board/motion/card_entrance.dart';

import '../../../support/motion/seen_through_fades.dart';
import '../../../support/pump/pump_themed.dart';

const Duration _delay = Duration(milliseconds: 140);
const Duration _time = Duration(milliseconds: 440);
const Duration _instant = Duration(milliseconds: 1);
const Curve _glide = Cubic(0.16, 1, 0.3, 1);

const Rect _place = Rect.fromLTWH(50, 100, 400, 100);
final Finder _card = find.byKey(const ValueKey('card'));

Future<void> _pump(
  WidgetTester tester, {
  required bool isNew,
  bool isSettled = false,
  bool isMotionReduced = false,
  BoardPlace? boardPlace,
}) {
  return pumpThemed(
    tester,
    Stack(
      children: [
        Positioned.fromRect(
          rect: _place,
          child: CardEntrance(
            isNew: isNew,
            isSettled: isSettled,
            boardPlace: boardPlace,
            child: const SizedBox(key: ValueKey('card')),
          ),
        ),
      ],
    ),
    isMotionReduced: isMotionReduced,
  );
}

void _expectWhole(WidgetTester tester) {
  expect(tester.getRect(_card), _place);
  expect(seenThroughFades(tester, _card), 1);
}

void main() {
  testWidgets('a new card is not seen for 140 ms, and then comes in 440 ms '
      'from 12 px above and 0.97 of its size', (tester) async {
    await _pump(tester, isNew: true);

    void expectOnTheWay(double way) {
      final seen = _glide.transform(way);
      final scale = 0.97 + 0.03 * seen;
      expect(
        tester.getRect(_card),
        rectMoreOrLessEquals(
          Rect.fromCenter(
            center: _place.center.translate(0, -12 * (1 - seen)),
            width: _place.width * scale,
            height: _place.height * scale,
          ),
          epsilon: 0.01,
        ),
      );
      expect(seenThroughFades(tester, _card), closeTo(seen, 0.001));
    }

    expectOnTheWay(0);
    await tester.pump(_delay * 0.5);
    expectOnTheWay(0);
    await tester.pump(_delay * 0.5 - _instant);
    expectOnTheWay(0);
    await tester.pump(_instant);
    for (final way in [0.25, 0.5, 0.75]) {
      await tester.pump(_time * 0.25);
      expectOnTheWay(way);
    }
    await tester.pump(_time * 0.25);
    _expectWhole(tester);
    await tester.pump(_instant);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a card that was already there does not move', (tester) async {
    await _pump(tester, isNew: false);

    _expectWhole(tester);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a card goes on coming in when it is not new anymore, and does '
      'not come in twice', (tester) async {
    await _pump(tester, isNew: true);
    await tester.pump(_delay + _time * 0.1);
    final seen = seenThroughFades(tester, _card);
    expect(seen, inExclusiveRange(0.1, 0.9));

    await _pump(tester, isNew: false);
    expect(seenThroughFades(tester, _card), seen);
    await tester.pump(_time);
    _expectWhole(tester);

    await _pump(tester, isNew: true);
    _expectWhole(tester);
    await tester.pump(_instant);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a card that settles while it comes in is there at once', (
    tester,
  ) async {
    await _pump(tester, isNew: true);
    await tester.pump(_delay + _time * 0.1);

    await _pump(tester, isNew: true, isSettled: true);

    _expectWhole(tester);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('with motion reduced a new card is there at once', (
    tester,
  ) async {
    await _pump(tester, isNew: true, isMotionReduced: true);

    _expectWhole(tester);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a card that comes with the board waits for the ones before it, '
      'and then comes in 380 ms from 22 px at the right', (tester) async {
    const wait = Duration(milliseconds: 3 * 34 + 2 * 26);
    const time = Duration(milliseconds: 380);
    await _pump(tester, isNew: true, boardPlace: (column: 3, row: 2));
    void expectOnTheWay(double way) {
      final seen = _glide.transform(way);
      final Rect(:left, :top, :size) = tester.getRect(_card);
      expect(left, closeTo(_place.left + 22 * (1 - seen), 0.01));
      expect((top, size), (_place.top, _place.size));
      expect(seenThroughFades(tester, _card), closeTo(seen, 0.001));
    }

    expectOnTheWay(0);
    await tester.pump(wait);
    expectOnTheWay(0);
    await tester.pump(time * 0.5);
    expectOnTheWay(0.5);

    // What comes next is not of the board: it goes on as it was.
    await _pump(tester, isNew: false);
    expectOnTheWay(0.5);
    await tester.pump(time * 0.5 - _instant * 10);
    expect(tester.getRect(_card), isNot(_place));
    await tester.pump(_instant * 10);
    _expectWhole(tester);
  });
}
