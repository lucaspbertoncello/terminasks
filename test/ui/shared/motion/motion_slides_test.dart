import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/cursor/places_of.dart';
import '../../../support/motion/pump_places.dart';
import '../../../support/pump/pump_themed.dart';

const Curve _glide = Cubic(0.16, 1, 0.3, 1);

/// Expects `a` to be seen [way] of the way from [from] to [to], both drawn and
/// told, and its slot to be [to].
void _expectOnTheWay(WidgetTester tester, Offset from, Offset to, double way) {
  final at = Offset.lerp(from, to, _glide.transform(way))!;
  expect(drawnAt(tester, 'a'), offsetMoreOrLessEquals(at, epsilon: 0.01));
  final places = placesOf(tester);
  expect(
    places.shownOf('a'),
    rectMoreOrLessEquals(at & placeSize, epsilon: 0.01),
  );
  expect(places.slotOf('a'), to & placeSize);
}

void main() {
  testWidgets('a place goes from where it was seen to its new slot, in the '
      'time that was given', (tester) async {
    final (from, to) = (const Offset(20, 300), const Offset(60, 100));

    await slideA(tester, from: from, to: to);

    _expectOnTheWay(tester, from, to, 0);
    for (final way in [0.25, 0.5, 0.75, 1.0]) {
      await tester.pump(slideTime * 0.25);
      _expectOnTheWay(tester, from, to, way);
    }
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('one that is not told to slide takes its slot at once', (
    tester,
  ) async {
    await pumpPlaces(tester, {'a': Offset.zero, 'b': const Offset(0, 100)});
    final places = placesOf(tester);
    places.slide({'a': places.shownOf('a')!}, slideTime);

    await pumpPlaces(tester, {
      'a': const Offset(0, 100),
      'b': const Offset(0, 200),
    });

    expect(drawnAt(tester, 'a'), Offset.zero);
    expect(drawnAt(tester, 'b'), const Offset(0, 200));
    await tester.pump(slideTime);
    expect(drawnAt(tester, 'b'), const Offset(0, 200));
  });

  testWidgets('a new slide starts from where it is seen', (tester) async {
    final (from, to) = (const Offset(0, 300), const Offset(0, 100));
    await slideA(tester, from: from, to: to);
    await tester.pump(slideTime * 0.1);
    final places = placesOf(tester);
    final seen = places.shownOf('a')!;
    expect(seen.top, inExclusiveRange(110, 290));

    places.slide({'a': seen}, slideTime);
    await pumpPlaces(tester, {'a': const Offset(0, 500)});

    _expectOnTheWay(tester, seen.topLeft, const Offset(0, 500), 0);
    await tester.pump(slideTime * 0.5);
    _expectOnTheWay(tester, seen.topLeft, const Offset(0, 500), 0.5);
    await tester.pump(slideTime * 0.5);
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets(
    'two slides told before the window is laid out are the last one',
    (tester) async {
      final (from, to) = (const Offset(0, 300), const Offset(0, 100));
      await pumpPlaces(tester, {'a': from});
      final places = placesOf(tester);
      places.slide({'a': from & placeSize}, slideTime);
      expect(places.shownOf('a'), from & placeSize);
      places.slide({'a': places.shownOf('a')!}, slideTime);

      await pumpPlaces(tester, {'a': to});
      await tester.pump(slideTime * 0.5);

      _expectOnTheWay(tester, from, to, 0.5);
    },
  );

  testWidgets('less than half a pixel is no distance', (tester) async {
    await slideA(
      tester,
      from: const Offset(0, 100.4),
      to: const Offset(0, 100),
    );
    expect(drawnAt(tester, 'a').dy, 100);

    await slideA(
      tester,
      from: const Offset(0, 100.6),
      to: const Offset(0, 100),
    );
    expect(drawnAt(tester, 'a').dy, closeTo(100.6, 0.001));
  });

  testWidgets('without time to take, it is in its slot at once, also when it '
      'was sliding', (tester) async {
    final (from, to) = (const Offset(0, 300), const Offset(0, 100));
    await slideA(tester, from: from, to: to);
    await tester.pump(slideTime * 0.1);

    final places = placesOf(tester);
    places.slide({'a': places.shownOf('a')!}, Duration.zero);
    await tester.pump();

    expect(drawnAt(tester, 'a'), to);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a place that leaves the window while it slides leaves nothing '
      'running', (tester) async {
    await slideA(tester, from: const Offset(0, 300), to: Offset.zero);

    await pumpPlaces(tester, {});
    await tester.pump(slideTime);
    await tester.pump(const Duration(milliseconds: 1));

    expect(placesOf(tester).shownOf('a'), isNull);
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the window may close in the middle of a slide', (tester) async {
    await slideA(tester, from: const Offset(0, 300), to: Offset.zero);

    await pumpThemed(tester, const SizedBox());

    expect(tester.takeException(), isNull);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
