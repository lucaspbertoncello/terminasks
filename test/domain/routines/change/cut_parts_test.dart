import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/cut_parts.dart';
import 'package:terminasks/domain/routines/routine_content.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';

import '../../../support/oracle/oracle_file.dart';
import '../../../support/oracle/oracle_routines.dart';
import '../../../support/oracle/oracle_saves.dart';
import '../../../support/routines/sample_part.dart';

/// The first day of December that two of [parts] cover, or of January, or null.
Day? _firstCrossing(List<RoutinePart> parts) {
  final first = Day(2026, 12, 1);
  for (var offset = 0; offset <= first.daysUntil(Day(2027, 1, 31)); offset++) {
    final day = first.addDays(offset);
    if (parts.where((part) => part.covers(day)).length > 1) {
      return day;
    }
  }
  return null;
}

void main() {
  final rules = readOracleFile('routine_rules.json') as Map<String, Object?>;
  final parts = oracleEntries(rules['split']).map(oraclePart).toList();
  final edits = oracleEntries(rules['edit']);
  final stops = oracleEntries(rules['stop']);
  final change = oracleEntries(rules['change']).single;
  final content = RoutineContent.of(
    oracleDraft({...change, 'day': rules['today']}),
    Weekdays((change['weekdays'] as List<Object?>).cast<int>()),
  );

  List<RoutinePart> edited(Day cut) =>
      editedParts(parts, cut: cut, content: content, newPartId: oracleNewId);

  test('there are 9 changes and 9 stops of today app to compare with', () {
    expect(edits, hasLength(9));
    expect(stops, hasLength(9));
  });

  for (final entry in edits) {
    final cut = oracleDay(entry['from']);

    test('changes the parts from $cut on', () {
      expect(edited(cut), oracleEntries(entry['result']).map(oraclePart));
    });

    test('leaves no day in two parts when they change from $cut on', () {
      expect(_firstCrossing(edited(cut)), isNull);
    });
  }

  for (final entry in stops) {
    final cut = oracleDay(entry['from']);
    final stopped = stoppedParts(parts, cut: cut);

    test('stops the parts from $cut on', () {
      expect(stopped, oracleEntries(entry['result']).map(oraclePart));
    });

    test('leaves no day in two parts when they stop from $cut on', () {
      expect(_firstCrossing(stopped), isNull);
    });
  }

  group('routineCut', () {
    final today = Day(2026, 12, 24);

    for (final (name, openDay, cut) in [
      ('is today for a day that is gone', Day(2026, 12, 22), today),
      ('is today for today', today, today),
      ('is the open day when it is to come', Day(2027, 1, 2), Day(2027, 1, 2)),
    ]) {
      test(name, () {
        expect(routineCut(openDay, today: today), cut);
      });
    }
  });

  group('routineGoesOn', () {
    final cut = Day(2026, 12, 24);

    for (final (name, goesOn, parts) in [
      ('is false with no part', false, <RoutinePart>[]),
      (
        'is false when every part ended the day before the cut, or earlier',
        false,
        [
          samplePart(untilDay: Day(2026, 12, 10)),
          samplePart(
            id: 'p2',
            sinceDay: Day(2026, 12, 11),
            untilDay: Day(2026, 12, 23),
          ),
        ],
      ),
      (
        'is true when a part ends on the cut',
        true,
        [samplePart(untilDay: cut)],
      ),
      ('is true when a part has no end', true, [samplePart()]),
      (
        'is true when a part is still to start',
        true,
        [
          samplePart(untilDay: Day(2026, 12, 10)),
          samplePart(id: 'p2', sinceDay: Day(2027, 1, 4)),
        ],
      ),
    ]) {
      test(name, () {
        expect(routineGoesOn(parts, cut: cut), goesOn);
      });
    }
  });
}
