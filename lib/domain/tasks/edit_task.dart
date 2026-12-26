import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/reschedule_task.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';

/// [task] with what [draft] says, or null when it has no title.
///
/// The day, the deadline and the status change only when the draft has another
/// deadline, so that a late task may have its title corrected and stay late.
Task? editTask(Task task, TaskDraft draft, {required Day today}) {
  if (draft.title.isEmpty) {
    return null;
  }
  final edited = withDetailsOf(draft, task);
  return _hasSameDeadline(task, draft)
      ? edited
      : rescheduleTask(
          edited,
          day: draft.day,
          times: draft.times,
          today: today,
        );
}

/// [task] with all that [draft] says but its deadline.
Task withDetailsOf(TaskDraft draft, Task task) {
  return task.copyWith(
    title: draft.title,
    description: draft.description,
    priority: draft.priority,
    categoryId: () => draft.categoryId,
    noteId: () => draft.note?.id,
  );
}

// The day of the draft is the one of the deadline: the board of a late task is
// the one of today. With no time, the hours mean nothing.
bool _hasSameDeadline(Task task, TaskDraft draft) {
  final times = draft.times;
  if (draft.day != task.dueDay || times.hasNoTime != task.hasNoTime) {
    return false;
  }
  return times.hasNoTime ||
      (times.start == task.startTime && times.end == task.endTime);
}
