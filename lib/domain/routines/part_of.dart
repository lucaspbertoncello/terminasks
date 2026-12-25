import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/routine_part.dart';

/// The part of the routine [routineId] that covers [day], or else the one that
/// starts last; null when the routine has none in [parts].
RoutinePart? partOf(Iterable<RoutinePart> parts, String routineId, Day day) {
  RoutinePart? latest;
  for (final part in parts) {
    if (part.routineId != routineId) {
      continue;
    }
    if (part.covers(day)) {
      return part;
    }
    if (latest == null || part.sinceDay.isAfter(latest.sinceDay)) {
      latest = part;
    }
  }
  return latest;
}
