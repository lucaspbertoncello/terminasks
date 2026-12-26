import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_day_text.dart';
import 'package:terminasks/domain/calendar/day.dart';

final Day _today = Day(2026, 12, 24);

void main() {
  test('names the day of today and the one before it', () {
    expect(backupDayText(_today, today: _today), 'hoje');
    expect(backupDayText(Day(2026, 12, 23), today: _today), 'ontem');
  });

  test('tells another day by its weekday and its digits', () {
    expect(backupDayText(Day(2026, 12, 22), today: _today), 'ter 22/12');
    expect(backupDayText(Day(2026, 1, 2), today: _today), 'sex 02/01');
  });

  test('a day of another year says the year', () {
    expect(backupDayText(Day(2025, 12, 23), today: _today), 'ter 23/12/2025');
  });

  test('the day before the first of the year is still yesterday', () {
    final newYear = Day(2027, 1, 1);

    expect(backupDayText(Day(2026, 12, 31), today: newYear), 'ontem');
    expect(backupDayText(Day(2026, 12, 30), today: newYear), 'qua 30/12/2026');
  });

  test('a day ahead of the clock, which was set back, is told as a day', () {
    expect(backupDayText(Day(2026, 12, 25), today: _today), 'sex 25/12');
  });
}
