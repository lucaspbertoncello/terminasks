import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// The days of the routines that [saved] already take, as the database tells
/// them.
Set<RoutineDay> daysTakenBy(Iterable<Task> saved) {
  return {
    for (final Task(:routineId, :day) in saved)
      if (routineId != null) (routineId: routineId, day: day),
  };
}
