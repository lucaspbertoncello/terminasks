import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/week/day_tab.dart';

import '../../../support/motion/day_scene.dart';
import '../../../support/motion/seen_through_fades.dart';
import '../../../support/motion/watch_builds.dart';
import '../../../support/pump/pump_week.dart';

const Duration _time = Duration(milliseconds: 320);

/// A Thursday two weeks after the measured one: today is in neither its week
/// nor the ones beside it, so every tab has its place.
final Day _far = Day(2027, 1, 7);

final Finder _marker = find.byKey(const ValueKey('dayIndicator'));

Future<void> _open(WidgetTester tester, Day day, {bool isReduced = false}) {
  return pumpWeek(
    tester,
    measuredWeek(openDay: day),
    isMotionReduced: isReduced,
  );
}

/// Where each tab of the week of [day] is seen, from the left, and the marker.
List<double> _lefts(WidgetTester tester, Day day) {
  return [
    for (var index = 0; index < DateTime.daysPerWeek; index++)
      tester
          .getTopLeft(weekPart('day:${day.weekStart.addDays(index).code}'))
          .dx,
    tester.getTopLeft(_marker).dx,
  ];
}

/// Where the arrows are seen, from the left, and how much of them.
List<double> _arrows(WidgetTester tester) {
  return [
    for (final name in ['weekPrevious', 'weekNext']) ...[
      tester.getTopLeft(weekPart(name)).dx,
      seenThroughFades(tester, weekPart(name)),
    ],
  ];
}

void _expectSeen(WidgetTester tester, Day day, List<double> rest, double way) {
  final side = day.isAfter(_far) ? 18 : -18;
  final lefts = _lefts(tester, day);
  for (final (index, left) in lefts.indexed) {
    expect(left, closeTo(rest[index] + side * (1 - way), 0.01));
  }
  for (final part in [_marker, weekPart('day:${day.code}')]) {
    expect(seenThroughFades(tester, part), closeTo(way, 0.001));
  }
}

void main() {
  for (final (name, day) in [
    ('later week comes from 18 px to the right', _far.addDays(7)),
    ('earlier week comes from 18 px to the left', _far.addDays(-7)),
  ]) {
    testWidgets('a $name in 320 ms, with its marker, and the arrows stand '
        'still', (tester) async {
      await _open(tester, _far);
      final (rest, arrows) = (_lefts(tester, _far), _arrows(tester));
      _expectSeenAtRest(tester);

      await _open(tester, day);
      _expectSeen(tester, day, rest, 0);
      expect(_arrows(tester), arrows);
      await tester.pump(_time * 0.5);
      _expectSeen(tester, day, rest, glide.transform(0.5));
      expect(_arrows(tester), arrows);
      await tester.pump(_time * 0.5 - const Duration(milliseconds: 10));
      _expectSeen(tester, day, rest, glide.transform(310 / 320));
      await tester.pump(const Duration(milliseconds: 10));

      _expectSeen(tester, day, rest, 1);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isFalse);
    });
  }

  testWidgets('another day of the same week moves only the marker', (
    tester,
  ) async {
    await _open(tester, _far);
    final rest = _lefts(tester, _far);

    await _open(tester, _far.addDays(1));
    await tester.pump(_time * 0.25);

    expect(_lefts(tester, _far).take(7), rest.take(7));
    expect(seenThroughFades(tester, _marker), 1);
  });

  testWidgets('with motion reduced the new week is in its place at once', (
    tester,
  ) async {
    await _open(tester, _far, isReduced: true);
    final rest = _lefts(tester, _far);

    await _open(tester, _far.addDays(7), isReduced: true);

    expect(_lefts(tester, _far.addDays(7)), rest);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('no tab is built again on the way', (tester) async {
    await _open(tester, _far);
    await _open(tester, _far.addDays(7));
    final built = watchBuilds();

    await tester.pump(_time * 0.5);
    await tester.pump(_time * 0.5);

    expect(built, isNot(contains(DayTab)));
  });
}

/// Expects the week that is first shown to be whole and still.
void _expectSeenAtRest(WidgetTester tester) {
  expect(seenThroughFades(tester, _marker), 1);
  expect(tester.hasRunningAnimations, isFalse);
}
