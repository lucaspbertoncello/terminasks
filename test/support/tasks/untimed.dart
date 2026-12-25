import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// [task] with no time of its own, as it is saved: for the whole day.
Task untimed(Task task) => task.copyWith(
  startTime: () => ClockTime(8, 0),
  endTime: ClockTime(23, 59),
  hasNoTime: true,
);
