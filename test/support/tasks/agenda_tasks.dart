import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import 'sample_task.dart';

/// A task of [day], or of today, from the hour [start] to the hour [end].
Task timedTask(String id, {required int start, required int end, Day? day}) {
  final on = day ?? sampleTask().day;
  return sampleTask(id: id).copyWith(
    day: on,
    dueDay: on,
    startTime: () => ClockTime(start, 0),
    endTime: ClockTime(end, 0),
  );
}

/// A task of [day], or of today, to be done at any time.
Task anyTimeTask(String id, {Day? day}) {
  final on = day ?? sampleTask().day;
  return sampleTask(id: id).copyWith(day: on, dueDay: on, hasNoTime: true);
}

/// A task of today that is late since [from], from 09:00 to 10:00.
Task lateTask(String id, {required Day from}) {
  return sampleTask(id: id)
      .copyWith(dueDay: from, lateFromDay: () => from, status: TaskStatus.late);
}

/// Three tasks of any time and three late ones since a day of the week before:
/// the two strips of today, 206 px in all.
List<Task> twoStrips() {
  return [
    for (var index = 0; index < 3; index++) ...[
      anyTimeTask('any$index'),
      lateTask('late$index', from: Day(2026, 12, 17)),
    ],
  ];
}
