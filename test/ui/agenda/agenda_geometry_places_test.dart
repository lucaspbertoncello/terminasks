import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/build_agenda_week.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/agenda/agenda_geometry.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../support/look/agenda_state.dart';
import '../../support/tasks/sample_task.dart';
import '../../support/tasks/untimed.dart';

const AgendaScale _scale = (firstHour: 6, hourHeight: 44);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final metrics = TerminalMetrics(
    pixelRatio: 1,
    typography: TerminalTypography(font: AppFont.geist),
  );

  test('the hours start below the header and the strips', () {
    double top(String state) =>
        hoursTop(agendaWeekOf(agendaState(state)), metrics);

    expect(top('agenda'), 247);
    expect(top('agendaPastWeek'), 113);
    expect(top('agendaEmpty'), 41);
  });

  test('the strip of any time with a single item is as high as its name, in '
      'two lines', () {
    final thursday = Day(2026, 12, 24);
    final week = agendaWeek(
      [untimed(sampleTask())],
      openDay: thursday,
      today: thursday,
    );

    expect(anyTimeHeight(week, metrics), 50);
  });

  test('with a strip it opens at the start', () {
    final state = agendaState('agendaPastWeek');

    final offset = openingOffset(
      agendaWeekOf(state),
      scale: _scale,
      now: state.scene.now,
      today: Day.of(state.scene.now),
    );

    expect(offset, 0);
  });

  test('without strips it opens two hours and a half before now, or at 07:30 '
      'in another week, and never before the start', () {
    final today = Day(2026, 12, 24);
    double opening(Day openDay, DateTime now) => openingOffset(
      agendaWeek(const [], openDay: openDay, today: today),
      scale: _scale,
      now: now,
      today: today,
    );

    expect(
      opening(today, DateTime(2026, 12, 24, 14, 36)),
      closeTo(268.4, 0.001),
    );
    expect(opening(Day(2026, 12, 31), DateTime(2026, 12, 24, 14, 36)), 66);
    expect(opening(today, DateTime(2026, 12, 24, 1)), 0);
  });

  group('the point of what scrolls', () {
    final week = agendaWeekOf(agendaState('agenda'));
    final edges = dayEdges(
      width: 1783,
      weights: const [1, 1, 1, 1.7, 1, 1, 1],
      metrics: metrics,
    );
    final top = hoursTop(week, metrics);

    ({Day? day, double minute}) at(double x, double y) => agendaPointAt(
      Offset(x, y),
      week: week,
      scale: _scale,
      edges: edges,
      hoursTop: top,
    );

    test('in the middle of each block is its day and a minute of it', () {
      var blocks = 0;
      for (final (index, day) in week.days.indexed) {
        for (final block in day.blocks) {
          final frame = blockFrame(
            block.span,
            block.share,
            scale: _scale,
            dayWidth: edges[index + 1] - edges[index] - 1,
            metrics: metrics,
          );
          final centre = frame.center;

          final point = at(92 + edges[index] + 1 + centre.dx, top + centre.dy);

          // A short block is drawn longer than it lasts.
          final end = block.span.end < block.span.start + 30
              ? block.span.start + 30
              : block.span.end;
          expect(point.day, day.day, reason: block.task.id);
          expect(point.minute, greaterThanOrEqualTo(block.span.start));
          expect(point.minute, lessThanOrEqualTo(end));
          blocks++;
        }
      }
      expect(blocks, greaterThan(20));
    });

    test('a minute is counted from the first hour of the grid', () {
      expect(at(100, top).minute, 360);
      expect(at(100, top + 66).minute, 450);
      expect(at(100, top - 44).minute, 300);
    });

    test('on the line between two days is the one on the right', () {
      expect(at(92 + edges[3], top).day, Day(2026, 12, 24));
      expect(at(92 + edges[3] - 0.5, top).day, Day(2026, 12, 23));
      expect(at(92, top).day, Day(2026, 12, 21));
    });

    test('over the hours and past Sunday there is no day', () {
      expect(at(50, top).day, isNull);
      expect(at(92 + edges.last, top).day, isNull);
      expect(at(92 + edges.last + 40, top).day, isNull);
    });
  });
}
