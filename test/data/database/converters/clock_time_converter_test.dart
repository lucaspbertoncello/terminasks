import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/converters/clock_time_converter.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';

void main() {
  const converter = ClockTimeConverter();

  test('saves the code of the time and reads the same time back', () {
    final time = ClockTime(8, 5);

    expect(converter.toSql(time), '08:05');
    expect(converter.fromSql('08:05'), time);
  });

  test('refuses a saved time that no clock shows', () {
    expect(() => converter.fromSql('24:00'), throwsFormatException);
  });
}
