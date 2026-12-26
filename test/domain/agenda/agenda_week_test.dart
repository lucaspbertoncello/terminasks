import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_outcome.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/agenda/build_agenda_week.dart';
import 'package:terminasks/domain/agenda/lane_share.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/tasks/sample_task.dart';
import '../../support/tasks/untimed.dart';

final Day _monday = Day(2026, 12, 21);
final Day _today = Day(2026, 12, 24);
final Day _friday = Day(2026, 12, 25);

Task _lateFromMonday(String id) => sampleTask(id: id).copyWith(
  status: TaskStatus.late,
  lateFromDay: () => _monday,
  dueDay: _monday,
  startTime: () => ClockTime(9, 0),
);

AgendaWeek _week(List<Task> tasks) =>
    agendaWeek(tasks, openDay: _today, today: _today);

void main() {
  final tasks = [
    sampleTask(id: 'a'),
    sampleTask(id: 'b'),
    untimed(sampleTask(id: 'c')),
    _lateFromMonday('d'),
  ];

  test('a week tells what has a block and what it has', () {
    final week = _week(tasks);

    expect(week.hasAnyTime, isTrue);
    expect(week.hasLate, isTrue);
    expect(week.blockOf('a'), tasks[0]);
    expect(week.blockOf('c'), isNull);
    expect(week.has('c'), isTrue);
    expect(week.blockOf('d'), tasks[3]);
    expect(week.has('none'), isFalse);
    expect(week.blockOf('none'), isNull);
  });

  test('the block that may be dragged comes with its day', () {
    final week = _week(tasks);

    final found = week.draggableBlock('a');

    expect(found?.day, _today);
    expect(found?.block, week.days[3].blocks.first);
  });

  test('a plate, a done task, one of a strip and one that is not there are not '
      'dragged', () {
    final done = sampleTask(id: 'e').copyWith(status: TaskStatus.done);
    final week = _week([...tasks, done]);

    expect(week.days.first.blocks.single.outcome, AgendaOutcome.late);
    expect(week.draggableBlock('d'), isNull);
    expect(week.blockOf('e'), done);
    expect(week.draggableBlock('e'), isNull);
    expect(week.draggableBlock('c'), isNull);
    expect(week.draggableBlock('none'), isNull);
  });

  test('a late one without a block is still had', () {
    final untimedLate = _lateFromMonday('e').copyWith(hasNoTime: true);

    final week = _week([untimedLate]);

    expect(week.blockOf('e'), isNull);
    expect(week.has('e'), isTrue);
  });

  test('a week gives the tasks it shows, in the hours or in a strip', () {
    final week = _week(tasks);

    for (final task in tasks) {
      expect(week.taskOf(task.id), task);
    }
    expect(week.taskOf('none'), isNull);
  });

  test('the moving block leaves its day and takes the whole other one', () {
    final week = _week(tasks);

    final moved = week.moving('a', day: _friday, span: (start: 180, end: 240));

    expect([for (final block in moved.days[3].blocks) block.task.id], ['b']);
    expect(moved.days[4].blocks.single, (
      task: tasks[0],
      span: (start: 180, end: 240),
      share: wholeDay,
      outcome: null,
      isMoving: true,
    ));
  });

  test('moving does not change the lanes, the first hour nor the strips', () {
    final week = _week(tasks);

    final moved = week.moving('a', day: _friday, span: (start: 180, end: 240));

    expect(moved.firstHour, week.firstHour);
    expect(moved.days[3].blocks.single, week.days[3].blocks[1]);
    expect(moved.days[3].anyTime, week.days[3].anyTime);
    expect(moved.days[3].late, week.days[3].late);
    expect(week.days[3].blocks, hasLength(2));
  });

  test('a block may move inside its own day', () {
    final moved = _week(tasks)
        .moving('a', day: _today, span: (start: 600, end: 660));

    final blocks = moved.days[3].blocks;
    expect([for (final block in blocks) block.task.id], ['b', 'a']);
    expect(blocks.last.span, (start: 600, end: 660));
  });

  test('moving what has no block changes nothing', () {
    final week = _week(tasks);

    expect(week.moving('c', day: _friday, span: (start: 0, end: 60)), week);
  });

  test('the lists of a week cannot be changed', () {
    final week = _week(tasks);

    expect(week.days.clear, throwsUnsupportedError);
    expect(week.days[3].blocks.clear, throwsUnsupportedError);
    expect(week.days[3].anyTime.clear, throwsUnsupportedError);
    expect(week.days[3].late.clear, throwsUnsupportedError);
  });
}
