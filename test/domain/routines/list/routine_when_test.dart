import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/list/listed_routines.dart';
import 'package:terminasks/domain/routines/list/routine_when.dart';

import '../../../support/oracle/oracle_routine_list.dart';
import '../../../support/routines/sample_part.dart';

final Day _today = Day(2026, 12, 24);

String _when({required Day since, Day? changesOn}) {
  final part = samplePart(sinceDay: since);
  return routineWhen((part: part, changesOn: changesOn), today: _today);
}

void main() {
  final shown = oracleRoutineList();
  for (final (:routineId, :line) in shown.rows) {
    test('says "$line" of $routineId, as today app', () {
      final routine = listedRoutines(
        shown.parts,
        today: shown.today,
      ).singleWhere((routine) => routine.part.routineId == routineId);

      expect(routineWhen(routine, today: shown.today), line);
    });
  }

  test('says nothing of the start of a part that starts today', () {
    expect(_when(since: _today), 'todo dia · 09:00–10:00');
  });

  test('tells the day a part to come starts, in two digits each', () {
    expect(
      _when(since: Day(2027, 1, 5)),
      'todo dia · 09:00–10:00 · começa 05/01',
    );
  });

  test('tells the start before the change', () {
    expect(
      _when(since: Day(2026, 12, 25), changesOn: Day(2027, 2, 3)),
      'todo dia · 09:00–10:00 · começa 25/12 · muda em 03/02',
    );
  });
}
