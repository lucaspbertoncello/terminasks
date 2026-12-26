import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/typed_day.dart';

import '../../support/oracle/oracle_commands.dart';

final Day _today = Day(2026, 12, 24);
final Day _openDay = Day(2027, 4, 10);

void main() {
  final days = oracleTypedDays();

  test('there are 142 days of today app to compare with', () {
    expect(days, hasLength(142));
  });

  for (final (index, day) in days.indexed) {
    final scene = 'with ${day.openDay} open on ${day.today}';

    test('day $index, "${day.text}" $scene, is read as today', () {
      final read = parseTypedDay(
        day.text,
        openDay: day.openDay,
        today: day.today,
      );

      expect(read, day.result);
    });
  }

  for (final (typed, day) in [
    ('amanhã', Day(2026, 12, 25)),
    ('ontem', Day(2026, 12, 23)),
    ('hoje', Day(2026, 12, 24)),
  ]) {
    test('"$typed" counts from today, not from the open day', () {
      expect(_read(typed), day);
    });
  }

  for (final (typed, day) in [
    ('0001-01-01', Day(1, 1, 1)),
    ('9998-12-31', Day(9998, 12, 31)),
    ('31/12/9998', Day(9998, 12, 31)),
  ]) {
    test('"$typed" is at the edge of the years that are taken', () {
      expect(_read(typed), day);
    });
  }

  for (final typed in ['0000-12-31', '9999-01-01', '1/1/0000', '1/1/9999']) {
    test('"$typed" is of a year whose week a day cannot hold', () {
      expect(_read(typed), isNull);
    });
  }

  for (final typed in ['2026-12-31x', '2026-12-311', 'x2026-12-31']) {
    test('"$typed" has something beside a saved day, and is no day', () {
      expect(_read(typed), isNull);
    });
  }

  test('the year of the open day is held to the same limit', () {
    final read = parseTypedDay('5', openDay: Day(9999, 1, 1), today: _today);

    expect(read, isNull);
  });
}

Day? _read(String typed) {
  return parseTypedDay(typed, openDay: _openDay, today: _today);
}
