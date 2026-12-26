import 'package:terminasks/domain/agenda/day_span.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

/// The block of [task] on its way by the hand of the person, by its foot when it
/// [isStretching]: the hours [from] where it was taken, and the [day] and the
/// [times] where it would be left. It changes only when these two do.
typedef AgendaDrag = ({
  Task task,
  DaySpan from,
  Day day,
  TaskTimes times,
  bool isStretching,
});
