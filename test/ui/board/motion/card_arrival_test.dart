import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/board/motion/arrival_move.dart';
import 'package:terminasks/ui/board/motion/card_arrival.dart';
import 'package:terminasks/ui/board/motion/day_flight_path.dart';
import 'package:terminasks/ui/shared/motion/motion_place.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/motion/day_scene.dart';
import '../../../support/motion/last_minute.dart';
import '../../../support/motion/seen_through_fades.dart';
import '../../../support/pump/pump_themed.dart';

const Rect _place = Rect.fromLTWH(505, 264, 434, 127);
const Rect _tab = Rect.fromLTWH(760, 6, 96, 28);
final Finder _card = find.byKey(const ValueKey('inside'));
final Finder _ring = find.byKey(const ValueKey('lateRing'));

Future<void> _pump(
  WidgetTester tester,
  ArrivalMove? move, {
  bool isSettled = true,
  bool isMotionReduced = false,
}) {
  return pumpThemed(
    tester,
    MotionPlaces(
      child: Stack(
        children: [
          Positioned.fromRect(
            rect: _tab,
            child: const MotionPlace(name: 'tab', child: SizedBox.expand()),
          ),
          Positioned.fromRect(
            rect: _place,
            child: MotionPlace(
              name: placeOfCard('t1'),
              child: CardArrival(
                id: 't1',
                move: move,
                isSettled: isSettled,
                child: const SizedBox.expand(key: ValueKey('inside')),
              ),
            ),
          ),
        ],
      ),
    ),
    isMotionReduced: isMotionReduced,
  );
}

/// A way from the tab after a [delay], which adds to [landed] how it ends.
ArrivalMove _move(List<String> landed, {Duration delay = arriveStep}) {
  return ArrivalMove(
    from: 'tab',
    delay: delay,
    onLand: ({required isInPlace}) => landed.add(isInPlace ? 't1' : 'gone'),
  );
}

/// Expects the card to be as when [part] of its way is gone.
void _expectArriving(WidgetTester tester, double part) {
  final (:by, :scale, :degrees, :opacity) = arrivalPose(_place, _tab, part);
  expect(degrees, 0);
  final box = tester.renderObject<RenderBox>(_card);
  final from = box.localToGlobal(Offset.zero);
  final to = box.localToGlobal(box.size.bottomRight(Offset.zero));
  expect(
    (from + to) / 2,
    offsetMoreOrLessEquals(_place.center + by, epsilon: 0.05),
  );
  expect((to - from).dx / _place.width, closeTo(scale, 0.001));
  expect(seenThroughFades(tester, _card), closeTo(opacity, 0.001));
}

/// Expects the ring to be drawn as when [part] of its time is gone.
void _expectRing(WidgetTester tester, double part) {
  final red = clayPalette(Tone.dark).red;
  expect(
    tester.renderObject(_ring),
    paints..drrect(
      outer: RRect.fromRectAndRadius(
        (Offset.zero & _place.size).inflate(1.5),
        const Radius.circular(7.5),
      ),
      inner: RRect.fromRectAndRadius(
        Offset.zero & _place.size,
        const Radius.circular(6),
      ),
      color: red.withValues(alpha: 1 - glide.transform(part)),
    ),
  );
}

void main() {
  testWidgets('a card with nothing to do is in its place, with no ring', (
    tester,
  ) async {
    await _pump(tester, null);

    _expectArriving(tester, 1);
    expect(tester.renderObject(_ring), paintsNothing);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('it waits unseen in the tab, and then comes to its place in 640 '
      'ms', (tester) async {
    final landed = <String>[];
    await _pump(tester, null);
    await _pump(tester, _move(landed));

    _expectArriving(tester, 0);
    await tester.pump(arriveStep);
    _expectArriving(tester, 0);
    await tester.pump(flyIn * 0.1);
    _expectArriving(tester, 0.1);
    await tester.pump(flyIn * 0.4);
    _expectArriving(tester, 0.5);
    await tester.pump(flyIn * 0.5 - const Duration(milliseconds: 10));
    _expectArriving(tester, 630 / 640);
    expect(tester.renderObject(_ring), paintsNothing);
    expect(landed, isEmpty);
    await tester.pump(const Duration(milliseconds: 10));

    _expectArriving(tester, 1);
    expect(landed, ['t1']);
    _expectRing(tester, 0);
  });

  testWidgets('once in its place it has a red ring, which is gone in 900 '
      'ms', (tester) async {
    final landed = <String>[];
    await _pump(tester, null);
    await _pump(tester, _move(landed));
    await tester.pump(arriveStep + flyIn);

    await tester.pump(lateRing * 0.5);
    _expectRing(tester, 0.5);
    _expectArriving(tester, 1);
    await tester.pump(lateRing * 0.5 - const Duration(milliseconds: 10));
    expect(tester.renderObject(_ring), paints..drrect());
    await tester.pump(const Duration(milliseconds: 10));
    expect(tester.renderObject(_ring), paintsNothing);

    await tester.pump(instant);
    expect(tester.hasRunningAnimations, isFalse);
    expect(landed, ['t1']);
  });

  testWidgets('taken back, it goes on to the end, unless everything '
      'settles', (tester) async {
    final landed = <String>[];
    await _pump(tester, null);
    await _pump(tester, _move(landed));
    await tester.pump(arriveStep + flyIn * 0.5);

    await _pump(tester, null, isSettled: false);
    _expectArriving(tester, 0.5);
    await tester.pump(flyIn * 0.25);
    _expectArriving(tester, 0.75);
    await _pump(tester, null);

    _expectArriving(tester, 1);
    expect(tester.renderObject(_ring), paintsNothing);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a card that goes away in the middle tells that it does not '
      'arrive anymore', (tester) async {
    final landed = <String>[];
    await _pump(tester, null);
    await _pump(tester, _move(landed));
    await tester.pump(arriveStep);

    await tester.pumpWidget(const SizedBox());

    expect(landed, ['gone']);
  });

  testWidgets('with motion reduced it is in its place at once, with no '
      'ring', (tester) async {
    final landed = <String>[];
    await _pump(tester, null, isMotionReduced: true);
    await _pump(
      tester,
      _move(landed, delay: Duration.zero),
      isMotionReduced: true,
    );
    await tester.pump(instant);

    _expectArriving(tester, 1);
    expect(tester.renderObject(_ring), paintsNothing);
    expect(landed, ['t1']);
  });
}
