import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_outcome.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/tasks/sample_task.dart';

void main() {
  test('each outcome has its word on screen', () {
    expect(
      [for (final outcome in AgendaOutcome.values) outcome.label],
      ['feita', 'pulada', 'em atraso'],
    );
  });

  test('a done task of a routine was done, not skipped', () {
    final task = sampleTask().copyWith(
      status: TaskStatus.done,
      routineId: () => 'r1',
    );

    expect(outcomeOfPast(task), AgendaOutcome.done);
  });

  test('an open one was skipped with a routine and is late without it', () {
    final ofRoutine = sampleTask().copyWith(routineId: () => 'r1');

    expect(outcomeOfPast(ofRoutine), AgendaOutcome.skipped);
    expect(outcomeOfPast(sampleTask()), AgendaOutcome.late);
  });
}
