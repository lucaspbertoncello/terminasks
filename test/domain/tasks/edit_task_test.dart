import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/edit_task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

import '../../support/tasks/draft_of.dart';
import '../../support/tasks/sample_draft.dart';
import '../../support/tasks/sample_task.dart';

final Day _yesterday = Day(2026, 12, 23);
final Day _today = Day(2026, 12, 24);
final Day _tomorrow = Day(2026, 12, 25);

void main() {
  // Late since yesterday and under way: rescheduling it would take its delay.
  final underWay = sampleTask().copyWith(
    dueDay: _yesterday,
    status: TaskStatus.doing,
    lateFromDay: () => _yesterday,
    position: 4,
  );

  test('changes the texts, with no space at their ends', () {
    final edited = editTask(
      underWay,
      draftOf(underWay, title: ' Podar a cerca ', description: ' A alta. '),
      today: _today,
    );

    expect(
      edited,
      underWay.copyWith(title: 'Podar a cerca', description: 'A alta.'),
    );
  });

  test('changes the priority and the category, and takes the category off', () {
    final draft = TaskDraft(
      title: underWay.title,
      description: underWay.description,
      day: underWay.dueDay,
      times: TaskTimes(underWay.startTime, underWay.endTime),
      priority: TaskPriority.extreme,
      categoryId: null,
      note: null,
    );

    expect(
      editTask(underWay.copyWith(categoryId: () => 'c1'), draft, today: _today),
      underWay.copyWith(priority: TaskPriority.extreme),
    );
  });

  for (final (name, before, note, after) in [
    ('gives a note to the task', null, (id: 'n1', isNew: true), 'n1'),
    ('changes the note', 'n1', (id: 'n2', isNew: false), 'n2'),
    ('takes the note off', 'n1', null, null),
  ]) {
    test(name, () {
      final task = underWay.copyWith(noteId: () => before);

      final edited = editTask(task, sampleDraft(note: note), today: _today);

      expect(edited?.noteId, after);
    });
  }

  for (final title in ['', '   ']) {
    test('refuses the title "$title"', () {
      final draft = draftOf(underWay, title: title);

      expect(editTask(underWay, draft, today: _today), isNull);
    });
  }

  for (final (change, times) in [
    ('start', TaskTimes(ClockTime(9, 30), ClockTime(10, 0))),
    ('end', TaskTimes(ClockTime(9, 0), ClockTime(11, 0))),
    ('start, now empty', TaskTimes(null, ClockTime(10, 0))),
    ('mark of no time', TaskTimes.anyTime),
  ]) {
    test('reschedules when it changes the $change', () {
      final edited = editTask(
        underWay,
        draftOf(underWay, times: times),
        today: _today,
      );

      expect(
        edited,
        underWay.copyWith(
          startTime: () => times.start,
          endTime: times.end,
          hasNoTime: times.hasNoTime,
          status: TaskStatus.late,
        ),
      );
    });
  }

  test('reschedules when it changes the day', () {
    final edited = editTask(
      underWay,
      draftOf(underWay, day: _tomorrow),
      today: _today,
    );

    expect(
      edited,
      underWay.copyWith(
        day: _tomorrow,
        dueDay: _tomorrow,
        lateFromDay: () => null,
      ),
    );
  });

  test('reschedules when the mark of no time goes away', () {
    final anyTime = underWay.copyWith(
      startTime: () => TaskTimes.anyTime.start,
      endTime: TaskTimes.anyTime.end,
      hasNoTime: true,
    );
    final times = TaskTimes(ClockTime(9, 0), ClockTime(10, 0));

    expect(
      editTask(anyTime, draftOf(anyTime, times: times), today: _today),
      underWay.copyWith(status: TaskStatus.late),
    );
  });

  test('ignores the hours when the task had no time and still has none', () {
    final anyTime = underWay.copyWith(
      startTime: () => null,
      endTime: ClockTime(18, 0),
      hasNoTime: true,
    );

    expect(
      editTask(
        anyTime,
        draftOf(anyTime, times: TaskTimes.anyTime),
        today: _today,
      ),
      anyTime,
    );
  });

  test('a day in the past takes the task to the late ones of today', () {
    final task = sampleTask().copyWith(position: 4);

    expect(
      editTask(task, draftOf(task, day: _yesterday), today: _today),
      task.copyWith(
        dueDay: _yesterday,
        status: TaskStatus.late,
        lateFromDay: () => _yesterday,
      ),
    );
  });

  test('a day in the past changes only the deadline of a done task', () {
    final task = sampleTask().copyWith(
      status: TaskStatus.done,
      doneOnDay: () => _today,
    );

    expect(
      editTask(task, draftOf(task, day: _yesterday), today: _today),
      task.copyWith(dueDay: _yesterday),
    );
  });
}
