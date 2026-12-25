import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/tasks/form/time_options.dart';

void main() {
  final last = ClockTime(23, 59);

  test('a start may be at every quarter of the day', () {
    final options = startOptions();

    expect(options, hasLength(96));
    expect(options.first, ClockTime(0, 0));
    expect(options[1], ClockTime(0, 15));
    expect(options.last, ClockTime(23, 45));
  });

  test('with no start, the ends are every quarter and then 23:59', () {
    final options = endOptions(start: null);

    expect(options, hasLength(97));
    expect(options.first, ClockTime(0, 0));
    expect(options[95], ClockTime(23, 45));
    expect(options.last, last);
  });

  test('the ends come after the start', () {
    final options = endOptions(start: ClockTime(14, 0));

    expect(options.first, ClockTime(14, 15));
    expect(options[options.length - 2], ClockTime(23, 45));
    expect(options.last, last);
  });

  test('the ends go by quarters from the start', () {
    expect(endOptions(start: ClockTime(14, 7)).take(2), [
      ClockTime(14, 22),
      ClockTime(14, 37),
    ]);
  });

  for (final start in [ClockTime(23, 44), ClockTime(23, 50), last]) {
    test('from $start, the only end is 23:59', () {
      expect(endOptions(start: start), [last]);
    });
  }

  for (final (time, later, earlier) in [
    (ClockTime(14, 0), ClockTime(14, 15), ClockTime(13, 45)),
    (ClockTime(14, 7), ClockTime(14, 15), ClockTime(14, 0)),
    (ClockTime(0, 0), ClockTime(0, 15), ClockTime(0, 0)),
    (last, ClockTime(23, 45), ClockTime(23, 45)),
    (null, ClockTime(9, 15), ClockTime(8, 45)),
  ]) {
    test('a step from $time goes to $later or $earlier', () {
      expect(steppedTime(time, isLater: true), later);
      expect(steppedTime(time, isLater: false), earlier);
    });
  }
}
