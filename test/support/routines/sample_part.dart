import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/routine_content.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';

/// A part of a routine from 09:00 to 10:00, every day since 01/12/2026 and with
/// no end: each test changes what it is about.
RoutinePart samplePart({
  String id = 'p1',
  String routineId = 'r1',
  Day? sinceDay,
  Day? untilDay,
  Weekdays? weekdays,
  String title = 'Regar as plantas',
  ClockTime? startTime,
  ClockTime? endTime,
  bool hasNoTime = false,
  String? noteId,
}) {
  return RoutinePart(
    id: id,
    routineId: routineId,
    sinceDay: sinceDay ?? Day(2026, 12, 1),
    untilDay: untilDay,
    content: RoutineContent(
      title: title,
      description: 'As da varanda.',
      categoryId: 'c1',
      noteId: noteId,
      priority: TaskPriority.high,
      startTime: startTime ?? ClockTime(9, 0),
      endTime: endTime ?? ClockTime(10, 0),
      hasNoTime: hasNoTime,
      weekdays: weekdays ?? Weekdays.everyDay,
    ),
  );
}
