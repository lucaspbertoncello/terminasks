import 'dart:math';

import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

/// The least a block lasts, and what a drag moves it by, in minutes.
const int agendaStepMinutes = 15;

/// From when to when, in minutes of the day.
typedef DaySpan = ({int start, int end});

/// The minutes that the block of [task] takes.
DaySpan spanOf(Task task) => _span(task.startTime, task.endTime);

/// The minutes of the block of [times]; without a start, the hour before the
/// end.
DaySpan spanOfTimes(TaskTimes times) => _span(times.start, times.end);

// At least one step long, and inside the day.
DaySpan _span(ClockTime? start, ClockTime end) {
  final last = max(end.minuteOfDay, agendaStepMinutes);
  final first = start?.minuteOfDay ?? last - Duration.minutesPerHour;
  return (start: first.clamp(0, last - agendaStepMinutes), end: last);
}
