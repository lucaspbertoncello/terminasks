import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/list/whole_routine_task.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../../../support/routines/sample_part.dart';

final Day _today = Day(2026, 12, 24);
final Day _yesterday = Day(2026, 12, 23);
final Day _monday = Day(2026, 12, 28);

Task? _taskOf(List<RoutinePart> parts) {
  return wholeRoutineTask(parts, 'r1', today: _today);
}

void main() {
  test('is the one of today of the part in force, whatever the other parts '
      'say', () {
    final current = samplePart(untilDay: _today);
    final parts = [
      samplePart(id: 'p2', sinceDay: Day(2026, 12, 25), title: 'Podar'),
      samplePart(id: 'q1', routineId: 'r0', title: 'Varrer'),
      current,
    ];

    expect(_taskOf(parts), occurrenceOf(current, _today));
  });

  test('points at the note of the part in force', () {
    final parts = [
      samplePart(untilDay: _yesterday, noteId: 'n1'),
      samplePart(id: 'p2', sinceDay: _today, noteId: 'n2'),
    ];

    expect(_taskOf(parts)?.noteId, 'n2');
  });

  test('is still the one of today when the routine does not fall on it', () {
    final mondays = samplePart(weekdays: Weekdays([1]));

    expect(_taskOf([mondays]), occurrenceOf(mondays, _today));
  });

  test('is the one of the first day of a routine that is to start', () {
    final next = samplePart(sinceDay: _monday);
    final later = samplePart(id: 'p2', sinceDay: Day(2027, 1, 4));

    expect(_taskOf([later, next]), occurrenceOf(next, _monday));
  });

  test('is none when the routine is over or is not there', () {
    expect(_taskOf([samplePart(untilDay: _yesterday)]), isNull);
    expect(_taskOf([samplePart(routineId: 'r0')]), isNull);
  });
}
