import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/cut_parts.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/routines/notice/routine_notices.dart';
import 'package:terminasks/domain/routines/routine_content.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// The new routine that starts from [task], an ordinary one, with what [draft]
/// says and on [weekdays]; null when the draft has no title.
///
/// It starts on the day of the task and never before [today]: the day of the
/// draft does not count. When the routine falls on the day of the task, the
/// task becomes the first of it; otherwise it goes on as an ordinary one, on
/// its day and with its hours.
RoutineSave? repeatTask(
  Task task,
  TaskDraft draft,
  Weekdays weekdays, {
  required String routineId,
  required String partId,
  required Day today,
}) {
  if (draft.title.isEmpty) {
    return null;
  }
  final part = RoutinePart(
    id: partId,
    routineId: routineId,
    sinceDay: routineCut(task.day, today: today),
    untilDay: null,
    content: RoutineContent.of(draft, weekdays),
  );
  final isFirst = part.fallsOn(task.day);
  final edited = task.copyWith(
    title: draft.title,
    description: draft.description,
    priority: draft.priority,
    categoryId: () => draft.categoryId,
  );
  return (
    change: RoutineChange(
      routineId: routineId,
      parts: [part],
      updated: [if (isFirst) _firstOf(part, edited) else edited],
    ),
    notice: isFirst
        ? becameRoutineNotice(weekdays)
        : routineCreatedApartNotice(weekdays),
  );
}

// It keeps its id, its place in the column and what was done of it. The hours
// are the ones of the routine, which always has a start.
Task _firstOf(RoutinePart part, Task task) {
  final content = part.content;
  return task.copyWith(
    dueDay: task.day,
    startTime: () => content.startTime,
    endTime: content.endTime,
    hasNoTime: content.hasNoTime,
    status: task.status == TaskStatus.late ? TaskStatus.todo : task.status,
    lateFromDay: () => null,
    routineId: () => part.routineId,
  );
}
