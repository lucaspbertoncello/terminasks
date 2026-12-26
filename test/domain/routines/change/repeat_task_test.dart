import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/repeat_task.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

import '../../../support/tasks/sample_draft.dart';
import '../../../support/tasks/sample_task.dart';

final Day _today = Day(2026, 12, 24);

RoutineSave? _repeat(Task task, TaskDraft draft, {Weekdays? weekdays}) {
  return repeatTask(
    task,
    draft,
    weekdays ?? Weekdays.everyDay,
    routineId: 'r1',
    partId: 'p1',
    today: _today,
  );
}

void main() {
  test('refuses a draft with no title', () {
    expect(_repeat(sampleTask(), sampleDraft(title: '  ')), isNull);
  });

  test('gives the routine and its part each their id', () {
    final change = _repeat(sampleTask(), sampleDraft())?.change;

    expect(change?.routineId, 'r1');
    expect(change?.parts.single.routineId, 'r1');
    expect(change?.parts.single.id, 'p1');
    expect(change?.updated.single.routineId, 'r1');
  });

  for (final (name, weekdays) in [
    ('falls', Weekdays.everyDay),
    // The task is on a Thursday.
    ('does not fall', Weekdays([1])),
  ]) {
    test('gives the note of the draft to the part and to the task when the '
        'routine $name on its day', () {
      final task = sampleTask().copyWith(noteId: () => 'n1');
      final draft = sampleDraft(note: (id: 'n2', isNew: false));

      final change = _repeat(task, draft, weekdays: weekdays)?.change;

      expect(change?.parts.single.content.noteId, 'n2');
      expect(change?.updated.single.noteId, 'n2');
    });
  }

  test('starts on the day of the task, whatever day the draft has', () {
    final draft = sampleDraft(day: Day(2026, 12, 26));

    final change = _repeat(sampleTask(), draft)?.change;

    expect(change?.parts.single.sinceDay, _today);
    expect(change?.updated.single.day, _today);
    expect(change?.updated.single.dueDay, _today);
  });

  test('gives hours to a task that had none, when the draft has them', () {
    final task = sampleTask().copyWith(
      startTime: () => TaskTimes.anyTime.start,
      endTime: TaskTimes.anyTime.end,
      hasNoTime: true,
    );

    final first = _repeat(task, sampleDraft())?.change.updated.single;

    expect(first?.hasNoTime, isFalse);
    expect(first?.startTime, ClockTime(11, 0));
    expect(first?.endTime, ClockTime(11, 30));
  });

  test('takes the hours of a task that had them, when the draft has none', () {
    final draft = sampleDraft(times: TaskTimes.anyTime);

    final first = _repeat(sampleTask(), draft)?.change.updated.single;

    expect(first?.hasNoTime, isTrue);
    expect(first?.startTime, ClockTime(8, 0));
    expect(first?.endTime, ClockTime(23, 59));
  });

  test('takes the delay from a task under way, which goes on under way', () {
    final late = Day(2026, 12, 22);
    final task = sampleTask().copyWith(
      status: TaskStatus.doing,
      dueDay: late,
      lateFromDay: () => late,
    );

    final first = _repeat(task, sampleDraft(day: late))?.change.updated.single;

    expect(first?.status, TaskStatus.doing);
    expect(first?.day, _today);
    expect(first?.dueDay, _today);
    expect(first?.lateFromDay, isNull);
  });

  test('leaves a late task late when the routine does not fall on its day', () {
    final task = sampleTask().copyWith(
      status: TaskStatus.late,
      dueDay: Day(2026, 12, 22),
      lateFromDay: () => Day(2026, 12, 22),
    );
    final draft = sampleDraft(day: task.dueDay);

    // The task is on a Thursday.
    final change = _repeat(task, draft, weekdays: Weekdays([1]))?.change;

    expect(
      change?.updated.single,
      task.copyWith(
        title: draft.title,
        description: draft.description,
        priority: draft.priority,
        categoryId: () => draft.categoryId,
      ),
    );
  });
}
