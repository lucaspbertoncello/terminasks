import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';

import '../../../support/routines/sample_part.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  test('is of the routine that gave the open task', () {
    final open = sampleTask().copyWith(routineId: () => 'r1');

    expect(RoutineChange.ofOpen(open, parts: const []).routineId, 'r1');
  });

  test('refuses an ordinary task, which has no routine to change', () {
    expect(
      () => RoutineChange.ofOpen(sampleTask(), parts: const []),
      throwsArgumentError,
    );
  });

  test('keeps the lists it was given, whatever happens to them later', () {
    final parts = [samplePart()];
    final updated = [sampleTask()];
    final change = RoutineChange(
      routineId: 'r1',
      parts: parts,
      updated: updated,
    );

    parts.clear();
    updated.clear();

    expect(change.parts, [samplePart()]);
    expect(change.updated, [sampleTask()]);
    expect(change.parts.clear, throwsUnsupportedError);
    expect(change.updated.clear, throwsUnsupportedError);
  });
}
