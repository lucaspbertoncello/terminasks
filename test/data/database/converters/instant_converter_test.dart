import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/converters/instant_converter.dart';

void main() {
  const converter = InstantConverter();

  test('saves three decimal places, without the microseconds', () {
    final instant = DateTime.utc(2026, 12, 24, 17, 36, 0, 0, 900);

    expect(converter.toSql(instant), '2026-12-24T17:36:00.000Z');
  });

  test('saves the same text for the same instant in local time', () {
    final instant = DateTime.utc(2026, 12, 24, 17, 36, 0, 0, 900);

    expect(converter.toSql(instant.toLocal()), '2026-12-24T17:36:00.000Z');
  });

  test('reads the same instant back, in UTC', () {
    final instant = DateTime.utc(2026, 12, 24, 17, 36, 5, 42);

    expect(converter.toSql(instant), '2026-12-24T17:36:05.042Z');
    expect(converter.fromSql('2026-12-24T17:36:05.042Z'), instant);
  });
}
