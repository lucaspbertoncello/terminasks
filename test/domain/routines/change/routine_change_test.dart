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

  group('points at a note', () {
    final task = sampleTask().copyWith(noteId: () => 'n1');

    for (final (name, change, pointsAt) in [
      (
        'when a part does',
        RoutineChange(
          routineId: 'r1',
          parts: [
            samplePart(),
            samplePart(id: 'p2', noteId: 'n1'),
          ],
        ),
        true,
      ),
      (
        'when a rewritten task does',
        RoutineChange(
          routineId: 'r1',
          parts: const [],
          updated: [sampleTask(), task],
        ),
        true,
      ),
      (
        'when the task that is born does',
        RoutineChange(routineId: 'r1', parts: const [], created: task),
        true,
      ),
      (
        'and not when nothing in it does',
        RoutineChange(
          routineId: 'r1',
          parts: [samplePart(noteId: 'n2')],
          updated: [sampleTask()],
          created: sampleTask(),
        ),
        false,
      ),
    ]) {
      test(name, () => expect(change.pointsAt('n1'), pointsAt));
    }
  });
}
