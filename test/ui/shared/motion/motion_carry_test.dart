import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/motion/motion_place.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';

import '../../../support/cursor/places_of.dart';
import '../../../support/motion/pump_places.dart';
import '../../../support/pump/pump_themed.dart';

const Curve _glide = Cubic(0.16, 1, 0.3, 1);

/// Shows two groups, one below the other, with the place `a` in the one [at],
/// 0 or 1, or in none.
Future<void> _pumpIn(WidgetTester tester, int? at) {
  return pumpThemed(
    tester,
    MotionPlaces(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final group in [0, 1])
            SizedBox(
              key: ValueKey(group),
              height: 100,
              child: group == at
                  ? MotionPlace(
                      name: 'a',
                      child: SizedBox.fromSize(
                        key: insideOf('a'),
                        size: placeSize,
                      ),
                    )
                  : null,
            ),
        ],
      ),
    ),
  );
}

void main() {
  // Going down, the old one leaves first; going up, the new one comes first.
  for (final (from, to) in [(0, 1), (1, 0)]) {
    testWidgets('a name that another box takes goes on from where it was seen, '
        'from the group $from to $to', (tester) async {
      await _pumpIn(tester, from);

      placesOf(tester).carry('a', slideTime);
      await _pumpIn(tester, to);

      expect(placesOf(tester).slotOf('a')?.top, 100.0 * to);
      expect(drawnAt(tester, 'a').dy, 100.0 * from);
      await tester.pump(slideTime * 0.25);
      final way = from + (to - from) * _glide.transform(0.25);
      expect(drawnAt(tester, 'a').dy, closeTo(100 * way, 0.01));
      await tester.pump(slideTime * 0.75);
      expect(drawnAt(tester, 'a').dy, 100.0 * to);
    });
  }

  testWidgets('only the next layout counts', (tester) async {
    await _pumpIn(tester, 0);
    placesOf(tester).carry('a', slideTime);
    await _pumpIn(tester, 0);

    await _pumpIn(tester, 1);

    expect(drawnAt(tester, 'a').dy, 100);
  });

  testWidgets('a name that is then told to stand still does not go on', (
    tester,
  ) async {
    await _pumpIn(tester, 0);
    final places = placesOf(tester)..carry('a', slideTime);

    places.slide({'a': places.shownOf('a')!}, Duration.zero);
    await _pumpIn(tester, 1);

    expect(drawnAt(tester, 'a').dy, 100);
  });

  testWidgets('a name without a place is not carried', (tester) async {
    await _pumpIn(tester, null);

    placesOf(tester).carry('a', slideTime);
    await _pumpIn(tester, 1);

    expect(drawnAt(tester, 'a').dy, 100);
  });
}
