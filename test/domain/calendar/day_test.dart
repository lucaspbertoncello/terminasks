import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';

void main() {
  group('Day', () {
    test('writes its code with four, two and two digits', () {
      expect(Day(2026, 12, 24).code, '2026-12-24');
      expect(Day(812, 3, 4).code, '0812-03-04');
    });

    for (final (year, month, day) in [
      (2026, 2, 29),
      (2026, 4, 31),
      (2026, 13, 1),
      (2026, 0, 1),
      (2026, 1, 0),
      (-1, 1, 1),
      (10000, 1, 1),
    ]) {
      test('refuses $year, $month, $day, which does not exist', () {
        expect(() => Day(year, month, day), throwsArgumentError);
      });
    }

    test('is made from its numbers, or not at all', () {
      expect(Day.tryFrom(2028, 2, 29), Day(2028, 2, 29));
      expect(Day.tryFrom(2026, 2, 29), isNull);
      expect(Day.tryFrom(10000, 1, 1), isNull);
    });

    test('is equal to another one of the same day', () {
      expect(Day(2026, 12, 24), Day(2026, 12, 24));
      expect(Day(2026, 12, 24).hashCode, Day(2026, 12, 24).hashCode);
      expect(Day(2026, 12, 24), isNot(Day(2026, 12, 25)));
      expect(Day(2026, 12, 24), isNot(Day(2026, 11, 24)));
      expect(Day(2026, 12, 24), isNot(Day(2025, 12, 24)));
    });

    test('sorts by the calendar', () {
      final days = [
        Day(2027, 1, 1),
        Day(2026, 12, 2),
        Day(2026, 2, 28),
        Day(2026, 12, 1),
      ]..sort();

      expect(days.map((day) => day.code), [
        '2026-02-28',
        '2026-12-01',
        '2026-12-02',
        '2027-01-01',
      ]);
    });
  });

  group('Day.of', () {
    test('drops the time', () {
      expect(Day.of(DateTime(2026, 12, 24, 23, 59)).code, '2026-12-24');
      expect(Day.of(DateTime(2026, 12, 24)).code, '2026-12-24');
    });

    test('keeps the day of the zone the moment is in', () {
      expect(Day.of(DateTime.utc(2026, 12, 25, 0, 30)).code, '2026-12-25');
      expect(Day.of(DateTime.utc(2026, 12, 24, 23, 30)).code, '2026-12-24');
    });
  });

  group('Day.tryParse', () {
    for (final code in ['2026-12-24', '2028-02-29', '0001-01-01']) {
      test('reads $code', () {
        expect(Day.tryParse(code)?.code, code);
      });
    }

    for (final text in [
      '',
      '2026-02-29',
      '2026-13-01',
      '2026-00-10',
      '2026-2-9',
      '2026-12-24T10:00',
      ' 2026-12-24',
      '2026-12-24\n',
      '20261224',
      '12026-12-24',
    ]) {
      test('refuses "${text.replaceAll('\n', r'\n')}"', () {
        expect(Day.tryParse(text), isNull);
      });
    }
  });
}
