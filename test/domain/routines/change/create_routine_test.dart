import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/create_routine.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';

import '../../../support/tasks/sample_draft.dart';

RoutineSave? _create(TaskDraft draft) {
  return createRoutine(
    draft,
    Weekdays.everyDay,
    routineId: 'r1',
    partId: 'p1',
    today: Day(2026, 12, 24),
  );
}

void main() {
  test('refuses a draft with no title', () {
    expect(_create(sampleDraft(title: '  ')), isNull);
  });

  test('gives the routine and its part each their id, and no task', () {
    final change = _create(sampleDraft())?.change;

    expect(change?.routineId, 'r1');
    expect(change?.parts.single.routineId, 'r1');
    expect(change?.parts.single.id, 'p1');
    expect(change?.updated, isEmpty);
    expect(change?.created, isNull);
    expect(change?.dropsOpenSince, isNull);
  });

  test('gives the part the note of the draft', () {
    final draft = sampleDraft(note: (id: 'n1', isNew: true));

    expect(_create(draft)?.change.parts.single.content.noteId, 'n1');
  });
}
