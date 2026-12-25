import 'dart:math';

import 'package:terminasks/domain/agenda/day_span.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/tasks/form/block_length.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

/// The hours of [block] moved to start near [toMinute]: the length stays, and
/// the block does not leave the day.
TaskTimes movedTimes(DaySpan block, {required double toMinute}) {
  final length = (block.end - block.start).clamp(
    agendaStepMinutes,
    latestEndMinute,
  );
  final start = _snapped(toMinute).clamp(0, Duration.minutesPerDay - length);
  return _times(start, min(start + length, latestEndMinute));
}

/// The hours of [block] stretched to end near [toMinute]: the start stays.
///
/// It lasts at least one step, unless the day ends first.
TaskTimes stretchedTimes(DaySpan block, {required double toMinute}) {
  final shortest = block.start + agendaStepMinutes;
  final end = min(max(_snapped(toMinute), shortest), latestEndMinute);
  return _times(block.start, end);
}

int _snapped(double minute) {
  return (minute / agendaStepMinutes).round() * agendaStepMinutes;
}

TaskTimes _times(int start, int end) {
  return TaskTimes(ClockTime.ofMinute(start), ClockTime.ofMinute(end));
}
