import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../../support/oracle/oracle_file.dart';
import '../../support/oracle/oracle_routines.dart';
import '../../support/oracle/oracle_tasks.dart';
import '../../support/routines/sample_part.dart';
import '../../support/tasks/sample_task.dart';

/// The days that [saved] already take, as the database tells them.
Set<RoutineDay> _takenBy(Iterable<Task> saved) {
  return {
    for (final task in saved)
      if (task.routineId case final routineId?)
        (routineId: routineId, day: task.day),
  };
}

void main() {
  final rules = readOracleFile('routine_rules.json') as Map<String, Object?>;
  final parts = oracleEntries(rules['parts']);
  final stretches = oracleEntries(rules['occurrences']);
  final weeks = oracleEntries(rules['week']);

  test('there are 20 stretches and 1 week of today app to compare with', () {
    expect(stretches, hasLength(20));
    expect(weeks, hasLength(1));
  });

  for (final entry in stretches) {
    final first = oracleDay(entry['from']);
    final last = oracleDay(entry['to']);

    test('the part ${entry['part']} from $first to $last', () {
      final part = parts.singleWhere((part) => part['name'] == entry['part']);
      final occurrences = occurrencesBetween(
        [oraclePart(part['part'])],
        first,
        last,
        taken: const {},
      );

      expect([
        for (final task in occurrences) task.day,
      ], (entry['days'] as List<Object?>).map(oracleDay));
    });
  }

  for (final week in weeks) {
    test('joins to the saved tasks what nobody saved of the week', () {
      final saved = oracleEntries(week['saved']);
      final computed = occurrencesBetween(
        oracleEntries(week['parts']).map(oraclePart),
        oracleDay(week['from']),
        oracleDay(week['to']),
        taken: _takenBy(saved.map(oracleTask)),
      );

      expect([
        for (final json in saved)
          if (json['removed'] != true) oracleTask(json),
        ...computed,
      ], oracleEntries(week['result']).map(oracleTask));
    });
  }

  test('comes by day and, on the same day, in the order of the parts', () {
    final occurrences = occurrencesBetween(
      [samplePart(routineId: 'r2'), samplePart()],
      Day(2026, 12, 24),
      Day(2026, 12, 25),
      taken: const {},
    );

    expect(
      [for (final task in occurrences) task.id],
      ['r2@2026-12-24', 'r1@2026-12-24', 'r2@2026-12-25', 'r1@2026-12-25'],
    );
  });

  test('takes the day of the routine by it, whatever the task is called', () {
    final first = sampleTask().copyWith(routineId: () => 'r1');

    final occurrences = occurrencesBetween(
      [samplePart(), samplePart(routineId: 'r2')],
      first.day,
      first.day,
      taken: _takenBy([first]),
    );

    expect([for (final task in occurrences) task.routineId], ['r2']);
  });

  test('has five of the workdays in a week that turns the year', () {
    final occurrences = occurrencesBetween(
      [samplePart(weekdays: Weekdays.workdays)],
      Day(2026, 12, 28),
      Day(2027, 1, 3),
      taken: const {},
    );

    expect(occurrences, hasLength(5));
  });
}
