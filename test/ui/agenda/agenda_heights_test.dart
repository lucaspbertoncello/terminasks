import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/agenda/build_agenda_week.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/agenda/agenda_heights.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../support/look/agenda_state.dart';
import '../../support/tasks/sample_task.dart';
import '../../support/tasks/untimed.dart';

final Day _thursday = Day(2026, 12, 24);

TerminalMetrics _metrics(double pixelRatio) => TerminalMetrics(
  pixelRatio: pixelRatio,
  typography: TerminalTypography(font: AppFont.geist),
);

AgendaWeek _weekOf(List<Task> tasks) =>
    agendaWeek(tasks, openDay: _thursday, today: _thursday);

Task _from(ClockTime start, ClockTime end, {String id = 't1', Day? day}) =>
    sampleTask(id: id)
        .copyWith(day: day, dueDay: day, startTime: () => start, endTime: end);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a strip is as high as its fullest day or as its name', () {
    expect(stripHeight(3, labelLines: 2), 103);
    expect(stripHeight(3, labelLines: 1), 103);
    expect(stripHeight(2, labelLines: 1), 72);
    expect(stripHeight(1, labelLines: 1), 41);
    expect(stripHeight(1, labelLines: 2), 50);
  });

  test('the hours start below the header and the strips', () {
    double top(String state) =>
        hoursTop(agendaWeekOf(agendaState(state)), _metrics(1));

    expect(top('agenda'), 247);
    expect(top('agendaPastWeek'), 113);
    expect(top('agendaEmpty'), 41);
  });

  test('the strip of any time with a single item is as high as its name, in '
      'two lines', () {
    final week = _weekOf([untimed(sampleTask())]);

    expect(anyTimeHeight(week, _metrics(1)), 50);
  });

  group('the days end', () {
    double height(List<Task> tasks, int hourHeight, {double ratio = 1}) =>
        daysHeight(_weekOf(tasks), (
          firstHour: 6,
          hourHeight: hourHeight,
        ), _metrics(ratio));

    final last = _from(ClockTime(23, 45), ClockTime(23, 59));

    test('with the hours when no block goes past them', () {
      for (final hourHeight in [32, 44, 96]) {
        final tasks = [_from(ClockTime(21, 0), ClockTime(23, 59))];

        expect(height(const [], hourHeight), 18 * hourHeight);
        expect(height(tasks, hourHeight), 18 * hourHeight);
      }
    });

    test('at the foot of the lowest block when it goes past the hours', () {
      final instant = _from(ClockTime(23, 59), ClockTime(23, 59));

      // Both are drawn from 23:44, a quarter of an hour before their end.
      for (final block in [last, instant]) {
        expect(height([block], 44), 800);
        expect(height([block], 32), 587);
      }
      // It only goes past the shortest hours.
      final before = _from(ClockTime(23, 30), ClockTime(23, 45));
      expect(height([before], 44), 792);
      expect(height([before], 32), 580);
    });

    test('at the same place whatever day the lowest block is on', () {
      final morning = _from(ClockTime(9, 0), ClockTime(10, 0), id: 't2');
      for (final day in [21, 23, 27]) {
        final low = _from(
          ClockTime(23, 45),
          ClockTime(23, 59),
          day: Day(2026, 12, day),
        );

        expect(height([low, morning], 44), 800);
      }
    });

    test('on a whole pixel', () {
      final end = height([last], 44, ratio: 1.25) * 1.25;

      expect(end, closeTo(end.roundToDouble(), 1e-6));
    });
  });
}
