import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

/// What the form gives when [task] is opened and only what is told changes.
TaskDraft draftOf(
  Task task, {
  String? title,
  String? description,
  Day? day,
  TaskTimes? times,
}) {
  final noteId = task.noteId;
  return TaskDraft(
    title: title ?? task.title,
    description: description ?? task.description,
    day: day ?? task.dueDay,
    times: times ?? TaskTimes(task.startTime, task.endTime),
    priority: task.priority,
    categoryId: task.categoryId,
    note: noteId == null ? null : (id: noteId, isNew: false),
  );
}
