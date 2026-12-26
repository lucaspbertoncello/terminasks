import 'dart:math';

import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/agenda/day_span.dart';
import 'package:terminasks/ui/agenda/agenda_geometry.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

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

/// The height of the days of [week], from the first hour to where they end: with
/// the hours, or at the foot of the lowest block when it goes past them. The
/// block that is dragged counts too, over the hours [inHand].
double daysHeight(
  AgendaWeek week,
  AgendaScale scale,
  TerminalMetrics metrics, {
  DaySpan? inHand,
}) {
  return [
    hoursHeight(scale, metrics),
    if (inHand != null) blockFoot(inHand, scale, metrics),
    for (final day in week.days)
      for (final block in day.blocks) blockFoot(block.span, scale, metrics),
  ].reduce(max);
}
