import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/part_of.dart';

import '../../support/oracle/oracle_file.dart';
import '../../support/oracle/oracle_routines.dart';
import '../../support/routines/sample_part.dart';

void main() {
  final rules = readOracleFile('routine_rules.json') as Map<String, Object?>;
  final parts = [
    for (final json in oracleEntries(rules['split'])) oraclePart(json),
  ];
  final cases = oracleEntries(rules['partOf']);

  test('there are 8 parts of a day of today app to compare with', () {
    expect(cases, hasLength(8));
  });

  for (final entry in cases) {
    final day = oracleDay(entry['day']);

    test('the part of $day is ${entry['part']}', () {
      expect(partOf(parts, 'r1', day)?.id, entry['part']);
    });
  }

  test('takes the one that starts last, in whatever order they come', () {
    final part = partOf(parts.reversed, 'r1', Day(2026, 12, 1));

    expect(part?.id, 'p3');
  });

  test('takes the part that covers a day the routine does not fall on', () {
    // A Saturday inside p1, which goes from Monday to Friday.
    final part = partOf(parts, 'r1', Day(2026, 12, 12));

    expect(part?.id, 'p1');
  });

  test('looks only at the parts of the routine', () {
    final both = [
      samplePart(routineId: 'r2', id: 'q1'),
      samplePart(sinceDay: Day(2027, 1, 1)),
    ];

    expect(partOf(both, 'r1', Day(2026, 12, 24))?.id, 'p1');
  });

  test('has none for a routine with no part', () {
    expect(partOf(parts, 'r9', Day(2026, 12, 24)), isNull);
    expect(partOf(const [], 'r1', Day(2026, 12, 24)), isNull);
  });
}
