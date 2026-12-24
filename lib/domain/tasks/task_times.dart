import 'dart:math';

import 'package:terminasks/domain/calendar/clock_time.dart';

const int _minutesOfBlock = 60;
final ClockTime _lastTime = ClockTime(23, 59);
final ClockTime _usualEnd = ClockTime(18, 0);

/// The hours of a task, always with an end that comes after the start.
final class TaskTimes {
  /// The hours that the form gives, corrected.
  ///
  /// An [end] that is missing, or that does not come after [start], becomes one
  /// hour after it, up to 23:59; with no [start] either, it becomes 18:00. A
  /// start at 23:59 is dropped: no end of the same day comes after it.
  factory TaskTimes(ClockTime? start, ClockTime? end) {
    if (start == null) {
      return TaskTimes._(null, end ?? _usualEnd);
    }
    final isBlock = end != null && start.isBefore(end);
    final fixedEnd = isBlock ? end : _blockEnd(start);
    return TaskTimes._(start.isBefore(fixedEnd) ? start : null, fixedEnd);
  }

  const TaskTimes._(this.start, this.end);

  /// The hours of a task that may be done at any time: 08:00 to 23:59.
  static final TaskTimes anyTime = TaskTimes._(ClockTime(8, 0), _lastTime);

  /// When the task starts, or null when it has only a deadline.
  final ClockTime? start;

  /// The time of the deadline.
  final ClockTime end;

  /// Whether these are the hours of [anyTime].
  bool get hasNoTime => this == anyTime;

  static ClockTime _blockEnd(ClockTime start) {
    final minute = start.minuteOfDay + _minutesOfBlock;
    return ClockTime.ofMinute(min(minute, _lastTime.minuteOfDay));
  }

  @override
  bool operator ==(Object other) =>
      other is TaskTimes && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'TaskTimes($start, $end)';
}
