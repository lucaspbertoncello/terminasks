import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/shared/names/compare_names.dart';

/// A routine in the list: the part in force today or, before it starts, the
/// first to come; and the day of its next change.
typedef ListedRoutine = ({RoutinePart part, Day? changesOn});

/// The routines of [parts] that did not end before [today]: the timed ones
/// first, by the start and then by the title, and after them those of any time.
List<ListedRoutine> listedRoutines(
  Iterable<RoutinePart> parts, {
  required Day today,
}) {
  final standing = <String, List<RoutinePart>>{};
  for (final part in parts) {
    if (!part.endsBefore(today)) {
      (standing[part.routineId] ??= []).add(part);
    }
  }
  return standing.values.map(_listed).toList()..sort(_inListOrder);
}

// The parts of one routine never cross: the earliest of those that did not end
// is the one in force or, before it starts, the first to come.
ListedRoutine _listed(List<RoutinePart> parts) {
  parts.sort((a, b) => a.sinceDay.compareTo(b.sinceDay));
  return (part: parts.first, changesOn: parts.elementAtOrNull(1)?.sinceDay);
}

int _inListOrder(ListedRoutine a, ListedRoutine b) {
  final (first, second) = (a.part.content, b.part.content);
  if (first.hasNoTime != second.hasNoTime) {
    return first.hasNoTime ? 1 : -1;
  }
  final byStart = first.startTime.compareTo(second.startTime);
  return byStart != 0 ? byStart : compareNames(first.title, second.title);
}
