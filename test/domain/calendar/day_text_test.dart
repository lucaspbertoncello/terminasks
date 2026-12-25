import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/day_text.dart';

void main() {
  test('writes the day and the month in full', () {
    expect(dayAndMonth(Day(2026, 12, 25)), '25 de dezembro');
    expect(dayAndMonth(Day(2027, 3, 1)), '1 de março');
  });

  test('writes the day and the month in digits, two of each', () {
    expect(dayMonthDigits(Day(2026, 12, 25)), '25/12');
    expect(dayMonthDigits(Day(2027, 1, 2)), '02/01');
  });

  test('writes the date of a notice with the short weekday', () {
    expect(noticeDate(Day(2026, 12, 25)), 'sex, 25 de dezembro');
    expect(noticeDate(Day(2027, 1, 2)), 'sáb, 2 de janeiro');
  });

  test('writes a day as its short weekday and its number', () {
    expect(shortDay(Day(2026, 12, 26)), 'sáb 26');
    expect(shortDay(Day(2027, 1, 1)), 'sex 1');
  });
}
