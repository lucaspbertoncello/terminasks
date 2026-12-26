import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/agenda/day_span.dart';
import 'package:terminasks/domain/agenda/lane_share.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// How the hours are drawn: the first one of the grid and the pixels of each.
typedef AgendaScale = ({int firstHour, int hourHeight});

/// The width of the column of the hours, left of the days.
const double agendaHoursWidth = 92;

// Of a block inside its day, in pixels: below its hour, at each side, the least
// it is high and how much less than its time it is high.
const double _blockTop = 1;
const double _blockSide = 2;
const double _leastBlock = 22;
const double _blockShort = 3;

// Where the agenda opens, in minutes: this long before now, or at this hour.
const int _beforeNow = 150;
const int _openingMinute = 8 * 60 - 30;

/// The edges of the seven days in a row of the agenda, on whole pixels: eight,
/// from the end of the column of the hours to the [width] of the whole row. Each
/// day takes as much of it as its weight in [weights].
List<double> dayEdges({
  required double width,
  required List<double> weights,
  required TerminalMetrics metrics,
}) {
  final start = metrics.snap(agendaHoursWidth);
  final total = weights.fold(0.0, (sum, weight) => sum + weight);
  var taken = 0.0;
  return [
    start,
    for (final weight in weights.take(weights.length - 1))
      start + metrics.snap((width - start) * (taken += weight) / total),
    width,
  ];
}

/// How far below the start of the hours [minute] of the day is.
double minuteTop(double minute, AgendaScale scale) {
  return (minute - scale.firstHour * Duration.minutesPerHour) /
      Duration.minutesPerHour *
      scale.hourHeight;
}

/// How far below the start of the hours the foot of a block of [span] is, on a
/// whole pixel. A short block goes past its time, and past the end of the day.
double blockFoot(DaySpan span, AgendaScale scale, TerminalMetrics metrics) {
  final top = minuteTop(span.start.toDouble(), scale);
  final lasts = (span.end - span.start) / Duration.minutesPerHour;
  final height = max(lasts * scale.hourHeight, _leastBlock);
  return metrics.snap(top + _blockTop + height - _blockShort);
}

/// Where a block is inside its day, which is [dayWidth] wide with the line on
/// its left. Every side is on a whole pixel.
Rect blockFrame(
  DaySpan span,
  LaneShare share, {
  required AgendaScale scale,
  required double dayWidth,
  required TerminalMetrics metrics,
}) {
  final top = minuteTop(span.start.toDouble(), scale);
  final width = dayWidth - metrics.hairline;
  final left = share.lane / share.laneCount * width;
  final right = (share.lane + share.laneSpan) / share.laneCount * width;
  return Rect.fromLTRB(
    metrics.snap(left + _blockSide),
    metrics.snap(top + _blockTop),
    metrics.snap(right - _blockSide),
    blockFoot(span, scale, metrics),
  ).translate(metrics.hairline, 0);
}

/// The day and the minute under a point of what scrolls, whose days have
/// [edges]. The day is null outside the seven.
({Day? day, double minute}) agendaPointAt(
  Offset inContent, {
  required AgendaWeek week,
  required AgendaScale scale,
  required List<double> edges,
  required double hoursTop,
}) {
  // The line between two days is the one on the left of the second.
  final index = edges.lastIndexWhere((edge) => edge <= inContent.dx);
  final isInADay = index >= 0 && index < week.days.length;
  final hours = (inContent.dy - hoursTop) / scale.hourHeight;
  return (
    day: isInADay ? week.days[index].day : null,
    minute: (scale.firstHour + hours) * Duration.minutesPerHour,
  );
}

/// Where the agenda opens: at the start with a strip, and otherwise two hours
/// and a half before [now], or at 07:30 in a week without [today].
///
/// It is not cut at the end of what scrolls, nor put on a whole pixel.
double openingOffset(
  AgendaWeek week, {
  required AgendaScale scale,
  required DateTime now,
  required Day today,
}) {
  if (week.hasAnyTime || week.hasLate) {
    return 0;
  }
  final minute = week.days.any((day) => day.day == today)
      ? ClockTime(now.hour, now.minute).minuteOfDay - _beforeNow
      : _openingMinute;
  return max(0, minuteTop(minute.toDouble(), scale));
}
