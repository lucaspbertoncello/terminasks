import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import 'sample_task.dart';

/// A task for the afternoon of the day on which today's app was measured, still
/// to come at that moment.
final Task openTask = sampleTask().copyWith(
  description: 'Só as da varanda.',
  startTime: () => ClockTime(16, 0),
  endTime: ClockTime(17, 0),
);

/// [openTask] for the morning, whose deadline is gone.
final Task overTask = openTask.copyWith(
  startTime: () => ClockTime(9, 0),
  endTime: ClockTime(10, 0),
);

/// [openTask] left open two days before.
final Task lateTask = openTask.copyWith(
  status: TaskStatus.late,
  dueDay: Day(2026, 12, 22),
  lateFromDay: () => Day(2026, 12, 22),
);

/// [openTask] as the day of a routine that went by without it.
final Task skippedTask = openTask.copyWith(
  day: Day(2026, 12, 23),
  dueDay: Day(2026, 12, 23),
  routineId: () => 'r1',
);

/// [openTask] once it was done.
final Task doneTask = openTask.copyWith(
  status: TaskStatus.done,
  doneOnDay: () => Day(2026, 12, 24),
);
