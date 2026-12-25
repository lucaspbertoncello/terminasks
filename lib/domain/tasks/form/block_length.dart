import 'dart:math';

import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/length_text.dart';

/// How long a block is, in minutes, when nothing says otherwise.
const int usualBlockMinutes = 60;

/// The minute of the day at 23:59, the latest a task may end.
const int latestEndMinute = Duration.minutesPerDay - 1;

/// How long the block from [start] to [end] is, as `1h15`.
String blockLength(ClockTime start, ClockTime end) {
  return lengthText(end.minuteOfDay - start.minuteOfDay);
}

/// How many minutes there are from [start] to [end], or [usualBlockMinutes]
/// when the two do not make a block.
int blockMinutes(ClockTime? start, ClockTime? end) {
  if (start == null || end == null || !start.isBefore(end)) {
    return usualBlockMinutes;
  }
  return end.minuteOfDay - start.minuteOfDay;
}

/// The end of a block of [minutes] from [start], at most 23:59.
ClockTime carriedEnd(ClockTime start, {required int minutes}) {
  return ClockTime.ofMinute(min(start.minuteOfDay + minutes, latestEndMinute));
}
