import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';

void main() {
  group('ClockTime', () {
    test('writes its code with two and two digits', () {
      expect(ClockTime(8, 5).code, '08:05');
      expect(ClockTime(23, 59).code, '23:59');
    });

    for (final (hour, minute) in [(24, 0), (-1, 0), (8, 60), (8, -1)]) {
      test('refuses $hour and $minute, which no clock shows', () {
        expect(() => ClockTime(hour, minute), throwsArgumentError);
      });
    }

    test('is equal to another one of the same minute', () {
      expect(ClockTime(8, 5), ClockTime(8, 5));
      expect(ClockTime(8, 5).hashCode, ClockTime(8, 5).hashCode);
      expect(ClockTime(8, 5), isNot(ClockTime(8, 6)));
      expect(ClockTime(8, 5), isNot(ClockTime(9, 5)));
    });

    test('sorts by the clock', () {
      final times = [
        ClockTime(14, 0),
        ClockTime(8, 30),
        ClockTime(0, 45),
        ClockTime(8, 5),
      ]..sort();

      expect(times.map((time) => time.code), [
        '00:45',
        '08:05',
        '08:30',
        '14:00',
      ]);
    });
  });

  group('ClockTime.isBefore', () {
    test('follows the clock', () {
      expect(ClockTime(9, 59).isBefore(ClockTime(10, 0)), isTrue);
      expect(ClockTime(10, 0).isBefore(ClockTime(9, 59)), isFalse);
      expect(ClockTime(10, 0).isBefore(ClockTime(10, 0)), isFalse);
    });
  });

  group('ClockTime.ofMinute', () {
    for (final (code, minute) in [
      ('00:00', 0),
      ('01:00', 60),
      ('14:36', 876),
      ('23:59', 1439),
    ]) {
      test('$code is the minute $minute of the day', () {
        expect(ClockTime.ofMinute(minute).code, code);
        expect(ClockTime.ofMinute(minute).minuteOfDay, minute);
      });
    }

    for (final minute in [-1, 1440]) {
      test('refuses $minute, which is out of the day', () {
        expect(() => ClockTime.ofMinute(minute), throwsRangeError);
      });
    }
  });

  group('ClockTime.tryParse', () {
    for (final code in ['00:00', '08:05', '19:30', '23:59']) {
      test('reads $code', () {
        expect(ClockTime.tryParse(code)?.code, code);
      });
    }

    for (final text in [
      '',
      '24:00',
      '8:05',
      '08:60',
      '08:5',
      '08:05:00',
      ' 08:05',
      '08:05\n',
      '0805',
    ]) {
      test('refuses "${text.replaceAll('\n', r'\n')}"', () {
        expect(ClockTime.tryParse(text), isNull);
      });
    }
  });
}
