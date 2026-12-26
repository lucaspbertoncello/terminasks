import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/reschedule_task.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// The new task that [draft] asks for, or null when it has no title.
///
/// For a day that is gone, it is born late on the board of [today]. Its
/// position is 0: `placeOnTop` gives it a place in the column.
Task? createTask(TaskDraft draft, {required String id, required Day today}) {
  if (draft.title.isEmpty) {
    return null;
  }
  final task = Task(
    id: id,
    title: draft.title,
    description: draft.description,
    day: draft.day,
    dueDay: draft.day,
    startTime: draft.times.start,
    endTime: draft.times.end,
    hasNoTime: draft.times.hasNoTime,
    status: TaskStatus.todo,
    priority: draft.priority,
    position: 0,
    categoryId: draft.categoryId,
    noteId: draft.note?.id,
    lateFromDay: null,
    doneOnDay: null,
    routineId: null,
  );
  return rescheduleTask(task, day: draft.day, times: draft.times, today: today);
}
