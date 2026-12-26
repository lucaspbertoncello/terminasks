import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/agenda/day_span.dart';
import 'package:terminasks/domain/agenda/lane_share.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// How the hours are drawn: the first one of the grid and the pixels of each.
typedef AgendaScale = ({int firstHour, int hourHeight});

/// The width of the column of the hours, left of the days.
const double agendaHoursWidth = 92;

/// The height of the header of the days, without the line below it.
const double agendaHeaderHeight = 40;

/// The height of a chip of a strip.
const double agendaChipHeight = 28;

/// The room between two chips of a strip.
const double agendaChipGap = 3;

/// The room above the first chip of a strip and below the last one.
const double agendaStripPadding = 6;

/// The room above the name of a strip.
const double agendaStripLabelTop = 9;

/// How many lines the name of the strip of any time takes.
const int anyTimeLabelLines = 2;

/// How many lines the name of the strip of late tasks takes.
const int lateLabelLines = 1;

const double _stripLine = 1;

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
  final lasts = (span.end - span.start) / Duration.minutesPerHour;
  final height = max(lasts * scale.hourHeight, _leastBlock);
  final width = dayWidth - metrics.hairline;
  final left = share.lane / share.laneCount * width;
  final right = (share.lane + share.laneSpan) / share.laneCount * width;
  return Rect.fromLTRB(
    metrics.snap(left + _blockSide),
    metrics.snap(top + _blockTop),
    metrics.snap(right - _blockSide),
    metrics.snap(top + _blockTop + height - _blockShort),
  ).translate(metrics.hairline, 0);
}

/// The height of a strip whose fullest day has [mostChips], with its line
/// below, and whose name takes [labelLines].
double stripHeight(int mostChips, {required int labelLines}) {
  final chips =
      2 * agendaStripPadding +
      mostChips * agendaChipHeight +
      (mostChips - 1) * agendaChipGap;
  final label = agendaStripLabelTop + labelLines * TerminalTypography.smallLine;
  return max(chips, label) + _stripLine;
}

/// The height of the header, with its line.
double headerHeight(TerminalMetrics metrics) {
  return metrics.snap(agendaHeaderHeight) + metrics.hairline;
}

/// The height of the strip of any time of [week], 0 when it has none.
double anyTimeHeight(AgendaWeek week, TerminalMetrics metrics) {
  final most = week.days.map((day) => day.anyTime.length).reduce(max);
  return _heightOf(most, labelLines: anyTimeLabelLines, metrics: metrics);
}

/// The height of the strip of late tasks of [week], 0 when it has none.
double lateHeight(AgendaWeek week, TerminalMetrics metrics) {
  final most = week.days.map((day) => day.late.length).reduce(max);
  return _heightOf(most, labelLines: lateLabelLines, metrics: metrics);
}

// A strip without chips is not there.
double _heightOf(
  int mostChips, {
  required int labelLines,
  required TerminalMetrics metrics,
}) {
  return mostChips == 0
      ? 0
      : metrics.snap(stripHeight(mostChips, labelLines: labelLines));
}

/// Where the hours start in what scrolls: below the header and the strips.
double hoursTop(AgendaWeek week, TerminalMetrics metrics) {
  return headerHeight(metrics) +
      anyTimeHeight(week, metrics) +
      lateHeight(week, metrics);
}

/// The height of the hours, from the first one to the end of the day.
double hoursHeight(AgendaScale scale, TerminalMetrics metrics) {
  return metrics.snap(minuteTop(Duration.minutesPerDay.toDouble(), scale));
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
