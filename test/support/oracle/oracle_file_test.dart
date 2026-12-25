import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';

import 'oracle_file.dart';

void main() {
  test('oracleDay reads a day', () {
    expect(oracleDay('2026-12-24'), Day(2026, 12, 24));
  });

  test('oracleDay tells the text that is not a day', () {
    expect(
      () => oracleDay('2026-02-30'),
      throwsA(
        isA<FormatException>().having(
          (error) => error.source,
          'source',
          '2026-02-30',
        ),
      ),
    );
  });
}
