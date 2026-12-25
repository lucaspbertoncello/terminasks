import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/cut_parts.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/routines/notice/routine_notices.dart';
import 'package:terminasks/domain/routines/routine_content.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/edit_task.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';

/// The routine of [open] with what [draft] says and on [weekdays], from the day
/// of [open] on and never before [today]; null when the draft has no title.
///
/// [parts] are all the ones of that routine. The open day takes the change too,
/// unless it is gone; the others that were saved keep what they have.
RoutineSave? editRoutine(
  Task open,
  TaskDraft draft,
  Weekdays weekdays, {
  required List<RoutinePart> parts,
  required String newPartId,
  required Day today,
}) {
  final edited = editTask(open, draft, today: today);
  if (edited == null) {
    return null;
  }
  final isGone = open.day.isBefore(today);
  return (
    change: RoutineChange.ofOpen(
      open,
      parts: editedParts(
        parts,
        cut: routineCut(open.day, today: today),
        content: RoutineContent.of(draft, weekdays),
        newPartId: newPartId,
      ),
      updated: [if (!isGone) edited],
    ),
    notice: isGone ? savedOnAllFromTodayText : savedOnAllText,
  );
}
