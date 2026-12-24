import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../../support/oracle_file.dart';

List<Map<String, Object?>> _entries(Object? list) {
  return (list as List<Object?>).cast<Map<String, Object?>>();
}

Day _day(Object? code) => Day.tryParse(code as String)!;

void main() {
  final rules = readOracleFile('day_rules.json') as Map<String, Object?>;
  final names = _entries(rules['names']);
  final additions = _entries(rules['addDays']);

  test('there are 14 days and 98 sums of today app to compare with', () {
    expect(names, hasLength(14));
    expect(additions, hasLength(98));
  });

  for (final entry in names) {
    test('names of ${entry['day']}', () {
      final day = _day(entry['day']);

      expect(day.weekday, entry['weekday']);
      expect(weekdayShort(day.weekday), entry['short']);
      expect(weekdayLong(day.weekday), entry['long']);
      expect(day.dayOfMonth, entry['dayOfMonth']);
      expect(monthLong(day.month), entry['month']);
      expect(monthShort(day.month), entry['monthShort']);
      expect(day.year, entry['year']);
      expect(day.weekStart.code, entry['weekStart']);
      expect(day.monthStart.code, entry['monthStart']);
      expect(day.monthEnd.code, entry['monthEnd']);
    });
  }

  for (final (index, entry) in additions.indexed) {
    final count = entry['count'] as int;

    test('addDays $index: ${entry['day']} by $count', () {
      expect(_day(entry['day']).addDays(count).code, entry['result']);
    });

    test('daysUntil $index: ${entry['day']} to ${entry['result']}', () {
      final from = _day(entry['day']);
      final to = _day(entry['result']);

      expect(from.daysUntil(to), count);
      expect(to.daysUntil(from), -count);
    });
  }

  test('isBefore and isAfter follow the calendar', () {
    final earlier = Day(2026, 12, 31);
    final later = Day(2027, 1, 1);

    expect(earlier.isBefore(later), isTrue);
    expect(later.isBefore(earlier), isFalse);
    expect(earlier.isBefore(Day(2026, 12, 31)), isFalse);
    expect(later.isAfter(earlier), isTrue);
    expect(earlier.isAfter(later), isFalse);
    expect(later.isAfter(Day(2027, 1, 1)), isFalse);
  });

  test('refuses to go past the year 9999 or before the year 0', () {
    expect(() => Day(9999, 12, 31).addDays(1), throwsArgumentError);
    expect(() => Day(0, 1, 1).addDays(-1), throwsArgumentError);
  });

  test('ends the last month of the last year on its last day', () {
    expect(Day(9999, 12, 1).monthEnd, Day(9999, 12, 31));
  });
}
