import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_day.dart';
import 'package:terminasks/domain/heatmap/heat_summary.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';

HeatDay _day(int done, {int? total, Map<String, int>? byCategory}) {
  return HeatDay(
    total: total ?? done,
    done: done,
    minutes: done * 60,
    doneByCategory: byCategory ?? {'cli': done},
  );
}

Day _march(int day) => Day(2026, 3, day);

DaySpanOfYear _week() => (first: _march(2), last: _march(8));

// The example of BR2-100, with one done task after the stretch.
final Map<Day, HeatDay> _example = {
  _march(2): _day(2),
  _march(3): _day(0, total: 1, byCategory: const {}),
  _march(4): _day(1, byCategory: const {'sau': 1}),
  _march(9): _day(1),
};

void main() {
  test('a stretch adds up the days that are in it', () {
    final summary = HeatSummary.of(_example, _week());

    expect((summary.done, summary.total, summary.minutes), (3, 4, 180));
    expect((summary.days, summary.activeDays), (7, 2));
    expect(summary.percent, 75);
    expect(summary.best, (day: _march(2), done: 2));
    expect(summary.doneByCategory, {'cli': 2, 'sau': 1});
    expect(summary.doneByWeekday, [2, 0, 1, 0, 0, 0, 0]);
  });

  test('the first and the last day of the stretch count', () {
    final summary = HeatSummary.of({
      _march(2): _day(1),
      _march(8): _day(1),
    }, _week());

    expect(summary.done, 2);
    expect(summary.doneByWeekday, [1, 0, 0, 0, 0, 0, 1]);
  });

  test('the best day of a tie is the oldest one', () {
    final summary = HeatSummary.of({
      _march(5): _day(2),
      _march(3): _day(2),
    }, _week());

    expect(summary.best, (day: _march(3), done: 2));
  });

  test('a stretch with nothing done has no best day', () {
    final summary = HeatSummary.of({_march(3): _day(0, total: 2)}, _week());

    expect(summary.best, isNull);
    expect((summary.activeDays, summary.total, summary.percent), (0, 2, 0));
  });

  test('a stretch without a task is at 0 percent', () {
    final summary = HeatSummary.of(const {}, _week());

    expect((summary.done, summary.total, summary.percent), (0, 0, 0));
    expect(summary.days, 7);
    expect(summary.doneByCategory, isEmpty);
  });

  test('the percent goes to the nearest whole number', () {
    int percent(int done, int total) {
      final days = {_march(3): _day(done, total: total)};
      return HeatSummary.of(days, _week()).percent;
    }

    expect((percent(2, 3), percent(1, 3), percent(4, 17)), (67, 33, 24));
  });

  test('a week across two years counts its seven days', () {
    final summary = HeatSummary.of({
      Day(2026, 1, 2): _day(1),
    }, HeatUnit.week.stretchOf(Day(2026, 1, 1)));

    expect((summary.days, summary.activeDays), (7, 1));
  });

  test('the sums of a stretch cannot be changed', () {
    final summary = HeatSummary.of(_example, _week());

    expect(() => summary.doneByCategory['cli'] = 9, throwsUnsupportedError);
    expect(() => summary.doneByWeekday[0] = 9, throwsUnsupportedError);
  });
}
