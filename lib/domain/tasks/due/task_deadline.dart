import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// The moment [task] has to be done by, in local time.
DateTime deadlineOf(Task task) => _localMoment(task.dueDay, task.endTime);

/// The moment [task] starts, in local time, or null when it has only a
/// deadline.
DateTime? startOf(Task task) {
  final startTime = task.startTime;
  return startTime == null ? null : _localMoment(task.dueDay, startTime);
}

/// How many minutes there are from [now] to [moment], negative when it is gone.
///
/// The [moment] has no seconds, and the ones of [now] do not count: at 14:36:59
/// there are 24 minutes to 15:00, as at 14:36:00.
int minutesUntil(DateTime moment, {required DateTime now}) {
  final left = moment.difference(now);
  return (left.inMicroseconds / Duration.microsecondsPerMinute).ceil();
}

DateTime _localMoment(Day day, ClockTime time) {
  return DateTime(day.year, day.month, day.dayOfMonth, 0, time.minuteOfDay);
}
