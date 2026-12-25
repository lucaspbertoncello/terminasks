import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_label.dart';

import '../../support/oracle/oracle.dart';

void main() {
  final recorded = oracleClockLabels();

  test('there are 23 moments of today app to compare with', () {
    expect(recorded, hasLength(23));
  });

  for (final (:now, :label) in recorded) {
    test('writes "$label" as today', () {
      expect(clockLabel(now), label);
    });
  }
}
