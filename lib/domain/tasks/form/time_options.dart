import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/tasks/form/block_length.dart';

const int _quarter = 15;
const int _lastQuarter = Duration.minutesPerDay - _quarter;
const int _usualMinute = 9 * Duration.minutesPerHour;

/// The times a task may start at in the list: every quarter of the day.
List<ClockTime> startOptions() {
  return _quarters(from: 0, before: Duration.minutesPerDay);
}

/// The times a task may end at in the list: every 15 minutes after [start], or
/// from 00:00 without it, and then 23:59.
List<ClockTime> endOptions({required ClockTime? start}) {
  final from = start == null ? 0 : start.minuteOfDay + _quarter;
  return [
    ..._quarters(from: from, before: latestEndMinute),
    ClockTime.ofMinute(latestEndMinute),
  ];
}

/// The quarter after [time] when [isLater], or the one before it, without
/// leaving the day. A null [time] counts as 09:00.
ClockTime steppedTime(ClockTime? time, {required bool isLater}) {
  final minute = time?.minuteOfDay ?? _usualMinute;
  final quarter = isLater
      ? minute ~/ _quarter + 1
      : (minute / _quarter).ceil() - 1;
  return ClockTime.ofMinute((quarter * _quarter).clamp(0, _lastQuarter));
}

List<ClockTime> _quarters({required int from, required int before}) {
  return [
    for (var minute = from; minute < before; minute += _quarter)
      ClockTime.ofMinute(minute),
  ];
}
