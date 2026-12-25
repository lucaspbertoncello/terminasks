import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/cut_parts.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/routines/notice/routine_notices.dart';
import 'package:terminasks/domain/routines/routine_content.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';

/// The new routine that [draft] asks for on [weekdays], from its day on and
/// never before [today]; null when it has no title.
RoutineSave? createRoutine(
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
    sinceDay: routineCut(draft.day, today: today),
    untilDay: null,
    content: RoutineContent.of(draft, weekdays),
  );
  return (
    change: RoutineChange(routineId: routineId, parts: [part]),
    notice: routineCreatedNotice(part, today: today),
  );
}
