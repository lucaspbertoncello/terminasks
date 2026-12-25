import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/reschedule_task.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

/// [task] on [day], at [times], as it is left when its block is dropped there.
///
/// It keeps its hours: here 08:00 to 23:59 is a block, not 'qualquer momento'.
/// The rest is as in [rescheduleTask].
Task placeInAgenda(
  Task task, {
  required Day day,
  required TaskTimes times,
  required Day today,
}) {
  return rescheduleTask(
    task,
    day: day,
    times: times,
    today: today,
  ).copyWith(hasNoTime: false);
}
