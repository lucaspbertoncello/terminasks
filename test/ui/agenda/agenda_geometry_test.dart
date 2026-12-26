import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/agenda/build_agenda_week.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/agenda/agenda_geometry.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../support/oracle/oracle_agenda.dart';
import '../../support/oracle/oracle_file.dart';

TerminalMetrics _metrics(double pixelRatio) => TerminalMetrics(
  pixelRatio: pixelRatio,
  typography: TerminalTypography(font: AppFont.geist),
);

/// The weights of a week whose Thursday is open.
const List<double> _thursday = [1, 1, 1, 1.7, 1, 1, 1];

typedef _Case = ({
  Map<String, Object?> entry,
  AgendaWeek week,
  AgendaScale scale,
});

List<_Case> _weeks() => [
  for (final entry in oracleAgenda('weeks'))
    () {
      final week = agendaWeek(
        oracleWeekTasks(entry),
        openDay: oracleDay(entry['openDay']),
        today: oracleDay(entry['today']),
      );
      final scale = (
        firstHour: week.firstHour,
        hourHeight: entry['hourHeight'] as int,
      );
      return (entry: entry, week: week, scale: scale);
    }(),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the line of now is where today has it, in the six weeks', () {
    for (final (:entry, :week, :scale) in _weeks()) {
      final now = DateTime.parse(entry['now'] as String);
      final minute = now.hour * 60 + now.minute;
      final days = oracleEntries(entry['days']);

      for (final (index, day) in week.days.indexed) {
        final isDrawn =
            day.day == oracleDay(entry['today']) &&
            minute >= week.firstHour * 60;
        final top = isDrawn ? minuteTop(minute.toDouble(), scale) : -1;

        expect(top, closeTo(days[index]['now'] as num, 0.05), reason: '$now');
      }
    }
  });

  test('a block starts 1 px below its hour and is as high as today', () {
    var blocks = 0;
    for (final (:entry, :week, :scale) in _weeks()) {
      final days = oracleEntries(entry['days']);
      for (final (index, day) in week.days.indexed) {
        final expected = oracleEntries(days[index]['blocks']);
        for (final (number, block) in day.blocks.indexed) {
          final frame = blockFrame(
            block.span,
            block.share,
            scale: scale,
            dayWidth: 393.64,
            metrics: _metrics(1),
          );
          final reason = block.task.id;

          expect(
            frame.top,
            closeTo(expected[number]['top'] as num, 0.5),
            reason: reason,
          );
          expect(
            frame.height,
            closeTo(expected[number]['height'] as num, 0.5),
            reason: reason,
          );
          blocks++;
        }
      }
    }
    expect(blocks, greaterThan(20));
  });

  test('a block leaves 2 px at each side of its lanes, after the line of the '
      'day, on whole pixels', () {
    Rect frame(int lane, int count, int span, {double ratio = 1}) => blockFrame(
      (start: 600, end: 660),
      (lane: lane, laneCount: count, laneSpan: span),
      scale: (firstHour: 6, hourHeight: 44),
      dayWidth: 301,
      metrics: _metrics(ratio),
    );

    expect(frame(0, 1, 1), const Rect.fromLTWH(3, 177, 296, 41));
    expect(frame(1, 3, 1), const Rect.fromLTWH(103, 177, 96, 41));
    expect(frame(1, 3, 2), const Rect.fromLTWH(103, 177, 196, 41));
    final scaled = frame(1, 3, 1, ratio: 1.25);
    for (final side in [scaled.left, scaled.top, scaled.right, scaled.bottom]) {
      expect(side * 1.25, closeTo((side * 1.25).roundToDouble(), 1e-6));
    }
  });

  test('the days share what the hours leave of the width, in whole pixels', () {
    expect(dayEdges(width: 1875, weights: _thursday, metrics: _metrics(1)), [
      92,
      324,
      555,
      787,
      1180,
      1412,
      1643,
      1875,
    ]);
    final edges = dayEdges(
      width: 1491.2,
      weights: _thursday,
      metrics: _metrics(1.25),
    );
    expect(edges.last, 1491.2);
    expect(edges, hasLength(8));
    for (final edge in edges) {
      expect(edge / 0.8, closeTo((edge / 0.8).roundToDouble(), 1e-6));
    }
  });

  test('a strip is as high as its fullest day or as its name', () {
    expect(stripHeight(3, labelLines: 2), 103);
    expect(stripHeight(3, labelLines: 1), 103);
    expect(stripHeight(2, labelLines: 1), 72);
    expect(stripHeight(1, labelLines: 1), 41);
    expect(stripHeight(1, labelLines: 2), 50);
  });
}
