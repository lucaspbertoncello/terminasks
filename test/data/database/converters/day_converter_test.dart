import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/converters/day_converter.dart';
import 'package:terminasks/domain/calendar/day.dart';

void main() {
  const converter = DayConverter();

  test('saves the code of the day and reads the same day back', () {
    final day = Day(2026, 2, 9);

    expect(converter.toSql(day), '2026-02-09');
    expect(converter.fromSql('2026-02-09'), day);
  });

  test('refuses a saved day that does not exist', () {
    expect(() => converter.fromSql('2026-13-01'), throwsFormatException);
  });
}
