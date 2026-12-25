import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/list/listed_routines.dart';
import 'package:terminasks/domain/routines/routine_part.dart';

import '../../../support/oracle/oracle_routine_list.dart';
import '../../../support/routines/sample_part.dart';

final Day _today = Day(2026, 12, 24);
final Day _yesterday = Day(2026, 12, 23);
final Day _tomorrow = Day(2026, 12, 25);

// The id of the listed part of each routine and the day of its next change.
List<(String, Day?)> _listed(List<RoutinePart> parts) => [
  for (final (:part, :changesOn) in listedRoutines(parts, today: _today))
    (part.id, changesOn),
];

List<String> _order(List<RoutinePart> parts) => [
  for (final (:part, changesOn: _) in listedRoutines(parts, today: _today))
    part.routineId,
];

void main() {
  test('lists the routines of today app, in its order', () {
    final shown = oracleRoutineList();

    final listed = listedRoutines(shown.parts, today: shown.today);

    expect(
      [for (final routine in listed) routine.part.routineId],
      [for (final row in shown.rows) row.routineId],
    );
    expect(shown.rows, hasLength(7));
  });

  test('gives nothing when there is no part', () {
    expect(_listed(const []), isEmpty);
  });

  test('keeps a routine whose only part ends today', () {
    expect(_listed([samplePart(untilDay: _today)]), [('p1', null)]);
  });

  test('leaves out a routine that ended yesterday', () {
    expect(_listed([samplePart(untilDay: _yesterday)]), isEmpty);
  });

  test('shows the part in force and the day of its next change', () {
    final parts = [
      samplePart(id: 'p3', sinceDay: Day(2027, 1, 4)),
      samplePart(id: 'p2', sinceDay: _tomorrow, untilDay: Day(2027, 1, 3)),
      samplePart(untilDay: _today),
    ];

    expect(_listed(parts), [('p1', _tomorrow)]);
  });

  test('shows the first part to come and the day of the one after it', () {
    final parts = [
      samplePart(id: 'p2', sinceDay: Day(2027, 1, 4)),
      samplePart(sinceDay: _tomorrow, untilDay: Day(2027, 1, 3)),
    ];

    expect(_listed(parts), [('p1', Day(2027, 1, 4))]);
  });

  test('leaves aside the part that is over', () {
    final parts = [
      samplePart(untilDay: _yesterday),
      samplePart(id: 'p2', sinceDay: _today),
    ];

    expect(_listed(parts), [('p2', null)]);
  });

  test('puts the timed ones before those of any time', () {
    final parts = [
      samplePart(
        routineId: 'any',
        startTime: ClockTime(8, 0),
        endTime: ClockTime(23, 59),
        hasNoTime: true,
      ),
      samplePart(
        routineId: 'night',
        startTime: ClockTime(23, 0),
        endTime: ClockTime(23, 30),
      ),
    ];

    expect(_order(parts), ['night', 'any']);
    expect(_order(parts.reversed.toList()), ['night', 'any']);
  });

  test('orders by the start before the title', () {
    final parts = [
      samplePart(routineId: 'late', title: 'Arrumar a cama'),
      samplePart(
        routineId: 'early',
        title: 'Varrer a sala',
        startTime: ClockTime(7, 0),
      ),
    ];

    expect(_order(parts), ['early', 'late']);
  });

  // By their codes, 'Zumba' would come before 'água' and 10 before 2.
  for (final (first, second) in [
    ('água', 'Zumba'),
    ('Treino 2', 'Treino 10'),
  ]) {
    test('puts $first before $second when they start together', () {
      final parts = [
        samplePart(routineId: 'second', title: second),
        samplePart(routineId: 'first', title: first),
      ];

      expect(_order(parts), ['first', 'second']);
    });
  }
}
