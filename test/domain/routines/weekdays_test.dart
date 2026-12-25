import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/routines/weekdays.dart';

import '../../support/oracle/oracle_file.dart';

void main() {
  final rules = readOracleFile('routine_rules.json') as Map<String, Object?>;
  final cases = oracleEntries(rules['daysText']);

  test('there are 127 texts of today app to compare with', () {
    expect(cases, hasLength(127));
  });

  for (final entry in cases) {
    final days = (entry['weekdays'] as List<Object?>).cast<int>();

    test('the days $days read as ${entry['text']}', () {
      expect(Weekdays(days).text, entry['text']);
    });
  }

  test('keeps the days in order and counts a repeated one once', () {
    expect(Weekdays([5, 1, 1, 3]).inOrder, [1, 3, 5]);
  });

  test('is equal to the same days given in another order', () {
    expect(Weekdays([5, 1, 3]), Weekdays([1, 3, 5]));
    expect(Weekdays([5, 1, 3]).hashCode, Weekdays([1, 3, 5]).hashCode);
    expect(Weekdays([1, 3]), isNot(Weekdays([1, 3, 5])));
  });

  for (final day in [-1, 0, 8]) {
    test('refuses the day $day', () {
      expect(() => Weekdays([1, day]), throwsArgumentError);
    });

    test('refuses to toggle the day $day', () {
      expect(() => Weekdays.workdays.toggled(day), throwsArgumentError);
    });
  }

  test('has the seven days of every day and the five of the workdays', () {
    expect(Weekdays.everyDay.inOrder, [1, 2, 3, 4, 5, 6, 7]);
    expect(Weekdays.workdays.inOrder, [1, 2, 3, 4, 5]);
  });

  test('tells whether it has no day', () {
    expect(Weekdays(const []).isEmpty, isTrue);
    expect(Weekdays(const [7]).isEmpty, isFalse);
  });

  test('tells which days it has', () {
    final days = Weekdays([1, 7]);

    expect(
      [for (var day = 1; day <= 7; day++) days.contains(day)],
      [true, false, false, false, false, false, true],
    );
  });

  test('toggles a day in and out', () {
    final days = Weekdays([1, 5]);

    expect(days.toggled(3).inOrder, [1, 3, 5]);
    expect(days.toggled(5).inOrder, [1]);
    expect(days.toggled(3).toggled(3), days);
  });
}
