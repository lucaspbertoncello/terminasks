import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// A routine on one day: what takes that day of it.
typedef RoutineDay = ({String routineId, Day day});

// The last `@` splits the two, whatever the id of the routine has.
final RegExp _occurrenceId = RegExp(r'^(.+)@([^@]+)$');

/// The id of the task of a routine on a day, as `r1@2026-12-24`.
String occurrenceId(RoutineDay day) => '${day.routineId}@${day.day.code}';

/// The routine and the day in [id], or null when it is the id of an ordinary
/// task.
RoutineDay? routineDayOf(String id) {
  final match = _occurrenceId.firstMatch(id);
  final routineId = match?.group(1);
  final day = Day.tryParse(match?.group(2) ?? '');
  if (routineId == null || day == null) {
    return null;
  }
  return (routineId: routineId, day: day);
}

/// The task that [part] gives on [day], as it is before anyone touches it.
Task occurrenceOf(RoutinePart part, Day day) {
  final content = part.content;
  return Task(
    id: occurrenceId((routineId: part.routineId, day: day)),
    title: content.title,
    description: content.description,
    day: day,
    dueDay: day,
    startTime: content.startTime,
    endTime: content.endTime,
    hasNoTime: content.hasNoTime,
    status: TaskStatus.todo,
    priority: content.priority,
    position: 0,
    categoryId: content.categoryId,
    noteId: content.noteId,
    lateFromDay: null,
    doneOnDay: null,
    routineId: part.routineId,
  );
}

/// The occurrences of [parts] from [first] to [last], both counting, that
/// [taken] does not have: by day and, on the same day, in the order of [parts].
///
/// The parts of one routine never cross: two of them on the same day would give
/// two tasks with the same id.
List<Task> occurrencesBetween(
  Iterable<RoutinePart> parts,
  Day first,
  Day last, {
  required Set<RoutineDay> taken,
}) {
  return [
    for (var offset = 0; offset <= first.daysUntil(last); offset++)
      for (final part in parts)
        if (_isFree(part, first.addDays(offset), taken))
          occurrenceOf(part, first.addDays(offset)),
  ];
}

bool _isFree(RoutinePart part, Day day, Set<RoutineDay> taken) {
  return part.fallsOn(day) &&
      !taken.contains((routineId: part.routineId, day: day));
}
