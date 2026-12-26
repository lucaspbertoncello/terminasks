import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../../../support/motion/day_scene.dart';
import '../../../support/motion/seen_through_fades.dart';
import '../../../support/pump/pump_week.dart';

const Duration _time = Duration(milliseconds: 320);

/// A Thursday of a week without the measured day, so that every tab keeps its
/// place.
final Day _thursday = Day(2027, 1, 7);

/// The day to which the clock turns.
final Day _newToday = _thursday.addDays(1);

/// Opens [day] on the strip, whose today is [_newToday] unless it is given.
Future<void> _open(
  WidgetTester tester,
  Day day, {
  required bool isTurning,
  Day? today,
}) {
  return pumpWeek(
    tester,
    measuredWeek(openDay: day, today: today ?? _newToday, isTurning: isTurning),
  );
}

/// Expects the turn to [_newToday] to bring the tabs in from the right.
Future<void> _expectTurnsFromTheRight(WidgetTester tester) async {
  final rest = _left(tester);
  await _open(tester, _newToday, isTurning: true);
  expect(_left(tester), closeTo(rest + 18, 0.01));
  expect(seenThroughFades(tester, _tab), 0);
}

Finder get _tab => weekPart('day:${_thursday.code}');

double _left(WidgetTester tester) => tester.getTopLeft(_tab).dx;

void main() {
  for (final (name, day, side) in [
    ('later', _thursday.addDays(1), 18),
    ('earlier', _thursday.addDays(-1), -18),
  ]) {
    testWidgets('while the day turns, a new today that is $name in the same '
        'week brings all of them in, in 320 ms', (tester) async {
      await _open(tester, _thursday, isTurning: false, today: day);
      final rest = _left(tester);
      await _open(tester, _thursday, isTurning: true, today: day);
      expect(_left(tester), rest);

      await _open(tester, day, isTurning: true, today: day);
      expect(_left(tester), closeTo(rest + side, 0.01));
      expect(seenThroughFades(tester, _tab), 0);
      await tester.pump(_time * 0.5);
      final way = glide.transform(0.5);
      expect(_left(tester), closeTo(rest + side * (1 - way), 0.01));
      expect(seenThroughFades(tester, _tab), closeTo(way, 0.001));
      await tester.pump(_time * 0.5 - const Duration(milliseconds: 10));
      expect(seenThroughFades(tester, _tab), lessThan(1));
      await tester.pump(const Duration(milliseconds: 10));

      expect(_left(tester), rest);
      expect(seenThroughFades(tester, _tab), 1);
    });
  }

  testWidgets('the tabs come in for the new today also when they had come in '
      'with it before', (tester) async {
    await _open(tester, _newToday, isTurning: false);
    await _open(tester, _thursday, isTurning: false);

    await _expectTurnsFromTheRight(tester);
  });

  testWidgets('their side is the one of the day that was open, and not of the '
      'one with which they came in', (tester) async {
    await _open(tester, _thursday.addDays(4), isTurning: false);
    await _open(tester, _thursday.addDays(3), isTurning: false);
    await tester.pump(_time);
    await _open(tester, _thursday, isTurning: false);

    await _expectTurnsFromTheRight(tester);
  });

  testWidgets('another day of the same week opened in the middle of the turn '
      'moves nothing', (tester) async {
    await _open(tester, _thursday, isTurning: true);
    final rest = _left(tester);

    await _open(tester, _thursday.addDays(-1), isTurning: true);
    await tester.pump(_time * 0.25);

    expect(_left(tester), rest);
    expect(seenThroughFades(tester, _tab), 1);
  });

  testWidgets('the turn that ends moves nothing, nor does the day opened after '
      'it', (tester) async {
    await _open(tester, _thursday, isTurning: true);
    await _open(tester, _thursday.addDays(1), isTurning: true);
    await tester.pump(_time);
    final rest = _left(tester);

    await _open(tester, _thursday.addDays(1), isTurning: false);
    await tester.pump(_time * 0.25);
    expect(_left(tester), rest);
    await _open(tester, _thursday, isTurning: false);
    await tester.pump(_time * 0.25);

    expect(_left(tester), rest);
    expect(seenThroughFades(tester, _tab), 1);
  });
}
