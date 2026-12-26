import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/end_repetition.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';

import '../../../support/routines/sample_part.dart';
import '../../../support/tasks/sample_draft.dart';
import '../../../support/tasks/sample_task.dart';

final Day _today = Day(2026, 12, 24);

final Task _open = occurrenceOf(samplePart(), _today).copyWith(position: -2);

RoutineSave? _end(TaskDraft draft, {List<Task> dayTasks = const []}) {
  return endRepetition(
    _open,
    draft,
    parts: [samplePart()],
    dayTasks: dayTasks,
    newTaskId: 'novo',
    today: _today,
  );
}

void main() {
  test('refuses a draft with no title', () {
    expect(_end(sampleDraft(title: '  ')), isNull);
  });

  test('puts the new task on top, not counting the one that goes away', () {
    final other = sampleTask().copyWith(position: 3);

    final created = _end(
      sampleDraft(),
      dayTasks: [_open, other],
    )?.change.created;

    expect(created?.id, 'novo');
    expect(created?.position, 2);
  });

  test('gives the new task the note of the draft', () {
    final draft = sampleDraft(note: (id: 'n1', isNew: false));

    expect(_end(draft)?.change.created?.noteId, 'n1');
  });

  test('puts the new task above the one of another routine', () {
    final other = occurrenceOf(samplePart(routineId: 'r2'), _today);

    final created = _end(sampleDraft(), dayTasks: [other])?.change.created;

    expect(created?.position, -1);
  });
}
