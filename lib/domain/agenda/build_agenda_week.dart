import 'dart:math';

import 'package:terminasks/domain/agenda/agenda_block.dart';
import 'package:terminasks/domain/agenda/agenda_day.dart';
import 'package:terminasks/domain/agenda/agenda_outcome.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/agenda/day_span.dart';
import 'package:terminasks/domain/agenda/lane_share.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/due/compare_deadlines.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// The hour where the hours start, unless a block starts before it.
const int _usualFirstHour = 6;

/// The week of [openDay].
///
/// [tasks] are the ones of that week and the late ones of [today]; the same
/// one twice counts once.
AgendaWeek agendaWeek(
  Iterable<Task> tasks, {
  required Day openDay,
  required Day today,
}) {
  // By the id, which settles every tie: the list of the database has no order.
  final byId = {for (final task in tasks) task.id: task};
  final sorted = byId.values.toList()..sort((a, b) => a.id.compareTo(b.id));
  final monday = openDay.weekStart;
  final days = [
    for (var offset = 0; offset < DateTime.daysPerWeek; offset++)
      _dayOf(sorted, monday.addDays(offset), today),
  ];
  return AgendaWeek(days: days, firstHour: _firstHour(days));
}

AgendaDay _dayOf(List<Task> tasks, Day day, Day today) {
  final isOver = day.isBefore(today);
  final own = tasks.where((task) => task.day == day && !_isStillLate(task));
  final anyTime = own.where((task) => task.hasNoTime).toList()
    ..sort(_compareByPosition);
  final late = tasks
      .where((task) => task.day == day && _isStillLate(task))
      .toList();
  return AgendaDay(
    day: day,
    blocks: _blocksOf(tasks, day, isOver: isOver),
    anyTime: [
      for (final task in anyTime)
        (task: task, outcome: isOver ? _chipOutcome(task) : null),
    ],
    late: late..sort(compareDeadlines),
  );
}

// Its own ones with hours and, when the day is over, the late ones that left it.
List<AgendaBlock> _blocksOf(List<Task> tasks, Day day, {required bool isOver}) {
  final timed = tasks.where(
    (task) =>
        !task.hasNoTime &&
        (_isStillLate(task)
            ? isOver && task.lateFromDay == day
            : task.day == day),
  );
  final packed = packLanes([
    for (final task in timed) (item: task, span: spanOf(task)),
  ]);
  return [
    for (final (:item, :span, :share) in packed)
      (
        task: item,
        span: span,
        share: share,
        outcome: isOver ? outcomeOfPast(item) : null,
        isMoving: false,
      ),
  ];
}

bool _isStillLate(Task task) {
  return task.lateFromDay != null && task.status != TaskStatus.done;
}

// An open ordinary task without hours is not told as something that is over.
AgendaOutcome? _chipOutcome(Task task) {
  final isSettled = task.status == TaskStatus.done || task.isRoutine;
  return isSettled ? outcomeOfPast(task) : null;
}

int _compareByPosition(Task a, Task b) {
  final byPosition = a.position.compareTo(b.position);
  return byPosition != 0 ? byPosition : a.id.compareTo(b.id);
}

int _firstHour(List<AgendaDay> days) {
  return [
    for (final day in days)
      for (final block in day.blocks)
        block.span.start ~/ Duration.minutesPerHour,
  ].fold(_usualFirstHour, min);
}
