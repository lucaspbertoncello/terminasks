import 'package:flutter/foundation.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// What the focus that is on a task does when a week arrives.
enum FocusMove {
  /// Stays where it is.
  none,

  /// Goes to the task itself: what had it, as the box, leaves the screen.
  toTask,

  /// Goes away with the task.
  letGo,
}

/// The day of an item of the agenda and the form it has there.
typedef _Place = ({Day day, bool isInHours, bool isLate, bool isPlate});

/// The ids of the tasks that were open in [before], on screen, and are done in
/// the week that arrives, [after]. None when it is another week.
Set<String> completedIn(AgendaWeek after, {required AgendaWeek before}) {
  if (after.days.first.day != before.days.first.day) {
    return const {};
  }
  final wereOpen = {
    for (final task in _tasksOf(before))
      if (task.status != TaskStatus.done) task.id,
  };
  return {
    for (final task in _tasksOf(after))
      if (task.status == TaskStatus.done && wereOpen.contains(task.id)) task.id,
  };
}

/// What becomes of the focus that is on the task [id], or on its box, when
/// [after] takes the place of [before].
///
/// An item that changes its day or its form is another one: the box that had
/// the focus is gone, and Flutter would give it to who had it earlier.
FocusMove focusOn(
  String id, {
  required AgendaWeek before,
  required AgendaWeek after,
}) {
  if (!after.has(id)) {
    return FocusMove.letGo;
  }
  return setEquals(_placesOf(id, before), _placesOf(id, after))
      ? FocusMove.none
      : FocusMove.toTask;
}

Iterable<Task> _tasksOf(AgendaWeek week) sync* {
  for (final day in week.days) {
    yield* day.blocks.map((block) => block.task);
    yield* day.anyTime.map((chip) => chip.task);
    yield* day.late;
  }
}

Set<_Place> _placesOf(String id, AgendaWeek week) {
  return {
    for (final day in week.days) ...[
      for (final block in day.blocks)
        if (block.task.id == id)
          (
            day: day.day,
            isInHours: true,
            isLate: false,
            isPlate: block.outcome != null,
          ),
      for (final chip in day.anyTime)
        if (chip.task.id == id)
          (
            day: day.day,
            isInHours: false,
            isLate: false,
            isPlate: chip.outcome != null,
          ),
      if (day.late.any((task) => task.id == id))
        (day: day.day, isInHours: false, isLate: true, isPlate: false),
    ],
  };
}
