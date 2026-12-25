import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/month_days.dart';

void main() {
  test('a month that starts on a Tuesday has one cell before its 31 days', () {
    final (:blanks, :days) = monthDays(Day(2026, 12, 24));

    expect(blanks, 1);
    expect(days, hasLength(31));
    expect(days.first, Day(2026, 12, 1));
    expect(days.last, Day(2026, 12, 31));
  });

  test('a month that starts on a Monday has no cell before its 28 days', () {
    final (:blanks, :days) = monthDays(Day(2027, 2, 1));

    expect(blanks, 0);
    expect(days, hasLength(28));
    expect(days.last, Day(2027, 2, 28));
  });

  test('a month that starts on a Sunday has six', () {
    expect(monthDays(Day(2026, 11, 30)).blanks, 6);
  });

  test('the title is the month in full and the year', () {
    expect(monthTitle(Day(2026, 12, 24)), 'dezembro de 2026');
    expect(monthTitle(Day(2027, 3, 1)), 'março de 2027');
  });
}
