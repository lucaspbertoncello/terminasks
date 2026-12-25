import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/tasks/form/block_length.dart';

void main() {
  for (final (end, length) in [
    (ClockTime(8, 15), '15min'),
    (ClockTime(9, 0), '1h'),
    (ClockTime(9, 15), '1h15'),
    (ClockTime(9, 5), '1h05'),
    (ClockTime(23, 59), '15h59'),
  ]) {
    test('from 08:00 to $end is $length', () {
      expect(blockLength(ClockTime(8, 0), end), length);
    });
  }

  test('a block takes the minutes between its hours', () {
    expect(blockMinutes(ClockTime(8, 0), ClockTime(9, 30)), 90);
  });

  for (final (start, end) in [
    (null, ClockTime(9, 0)),
    (ClockTime(9, 0), null),
    (null, null),
    (ClockTime(9, 0), ClockTime(8, 0)),
    (ClockTime(9, 0), ClockTime(9, 0)),
  ]) {
    test('from $start to $end is taken as an hour', () {
      expect(blockMinutes(start, end), 60);
    });
  }

  test('the end follows the start by the length of the block', () {
    expect(carriedEnd(ClockTime(14, 0), minutes: 90), ClockTime(15, 30));
  });

  test('the end that follows the start stops at 23:59', () {
    expect(carriedEnd(ClockTime(22, 30), minutes: 120), ClockTime(23, 59));
  });
}
