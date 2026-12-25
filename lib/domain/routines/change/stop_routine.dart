import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/cut_parts.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/routines/notice/routine_notices.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// The end of the routine of [open], from its day on and never before [today].
///
/// [parts] are all the ones of that routine. What was done stays.
RoutineSave stopRoutine(
  Task open, {
  required List<RoutinePart> parts,
  required Day today,
}) {
  final cut = routineCut(open.day, today: today);
  return (
    change: RoutineChange.ofOpen(
      open,
      parts: stoppedParts(parts, cut: cut),
      dropsOpenSince: cut,
    ),
    notice: routineStoppedText,
  );
}
