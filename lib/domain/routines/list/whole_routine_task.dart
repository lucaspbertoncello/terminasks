import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/cut_parts.dart';
import 'package:terminasks/domain/routines/list/listed_routines.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// The routine [routineId], as the list shows it, on the day from which a
/// change of the whole of it counts: [today] or, before it starts, its first
/// day. Null when none of its [parts] is left.
///
/// It is what the part asks for, even when the routine does not fall on that
/// day, and whatever became of the task that the day had.
Task? wholeRoutineTask(
  Iterable<RoutinePart> parts,
  String routineId, {
  required Day today,
}) {
  final own = parts.where((part) => part.routineId == routineId);
  final part = listedRoutines(own, today: today).firstOrNull?.part;
  if (part == null) {
    return null;
  }
  return occurrenceOf(part, routineCut(part.sinceDay, today: today));
}
