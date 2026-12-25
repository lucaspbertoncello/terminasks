import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/stop_routine.dart';
import 'package:terminasks/domain/routines/occurrence.dart';

import '../../../support/routines/sample_part.dart';

void main() {
  final today = Day(2026, 12, 24);

  for (final (name, openDay, since) in [
    ('today, when the open day is gone', Day(2026, 12, 22), today),
    ('the open day, when it is to come', Day(2026, 12, 28), null),
  ]) {
    test('drops what was not done since $name', () {
      final change = stopRoutine(
        occurrenceOf(samplePart(), openDay),
        parts: [samplePart()],
        today: today,
      ).change;

      expect(change.dropsOpenSince, since ?? openDay);
      expect(change.updated, isEmpty);
      expect(change.created, isNull);
    });
  }
}
