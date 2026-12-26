import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/chosen_note.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

/// What the form gives for 24/12/2026, from 11:00 to 11:30: each test changes
/// what it is about.
TaskDraft sampleDraft({
  String title = 'Regar tudo',
  Day? day,
  TaskTimes? times,
  String categoryId = 'c2',
  ChosenNote? note,
}) {
  return TaskDraft(
    title: title,
    description: 'Com o regador novo.',
    day: day ?? Day(2026, 12, 24),
    times: times ?? TaskTimes(ClockTime(11, 0), ClockTime(11, 30)),
    priority: TaskPriority.high,
    categoryId: categoryId,
    note: note,
  );
}
