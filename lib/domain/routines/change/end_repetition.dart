import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/routines/change/stop_routine.dart';
import 'package:terminasks/domain/routines/notice/routine_notices.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/create_task.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_position.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// The end of the routine of [open], whose day keeps an ordinary task with what
/// [draft] says; null when the draft has no title.
///
/// [parts] are all the ones of that routine, and [dayTasks] the tasks of the
/// day of [open], which is also the one of [draft]: the form of a routine locks
/// it. No task is born for a day that is gone, nor when [open] was done.
RoutineSave? endRepetition(
  Task open,
  TaskDraft draft, {
  required List<RoutinePart> parts,
  required Iterable<Task> dayTasks,
  required String newTaskId,
  required Day today,
}) {
  final task = createTask(draft, id: newTaskId, today: today);
  if (task == null) {
    return null;
  }
  final stop = stopRoutine(open, parts: parts, today: today);
  if (open.day.isBefore(today) || open.status == TaskStatus.done) {
    return stop;
  }
  // The one of the routine goes away in the same save: it holds no place.
  final others = dayTasks.where((other) => other.routineId != open.routineId);
  return (
    change: RoutineChange(
      routineId: stop.change.routineId,
      parts: stop.change.parts,
      created: placeOnTop(task, others),
      dropsOpenSince: stop.change.dropsOpenSince,
    ),
    notice: repetitionEndedText,
  );
}
