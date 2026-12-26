import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_today_mark.dart';

import '../support/heatmap/heatmap_keys.dart';
import '../support/heatmap/midnight_heatmap.dart';
import '../support/heatmap/shown_heatmap.dart';
import '../support/motion/day_scene.dart';
import '../support/motion/last_minute.dart';
import '../support/motion/reduce_motion.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_heatmap.dart';

/// The last minute of the year, and its day.
final DateTime _yearEnd = DateTime(2026, 12, 31, 23, 59);
final Day _yearLast = Day(2026, 12, 31);

void main() {
  testWidgets('the last midnight of the year brings the new year, on its first '
      'day', (tester) async {
    final first = Day(2027, 1, 1);
    final (container, clock) = await pumpBeforeMidnight(
      tester,
      start: _yearEnd,
    );
    expect(toolsOnScreen(tester).year, 2026);

    await turnTo(tester, clock, DateTime(2027));

    expect(container.openCode, first.code);
    expect(toolsOnScreen(tester).year, 2027);
    expect(heatmapMonth('2027-01'), findsOneWidget);
    expect(titleOfDetail(tester), 'janeiro de 2027');
    await expectOpenAndToday(
      tester,
      [first, first.addDays(1)],
      open: first,
      marked: first,
    );
    await letNoticesLeave(tester);
  }, variant: onWindows);

  testWidgets('with another day open, the last midnight of the year leaves the '
      'year that is over on the screen, with no today and no streak', (
    tester,
  ) async {
    final (container, clock) = await pumpBeforeMidnight(
      tester,
      start: _yearEnd,
    );
    await pressInApp(tester, presses(LogicalKeyboardKey.arrowUp));
    final open = _yearLast.addDays(-1);
    await expectOpenAndToday(
      tester,
      [open, _yearLast],
      open: open,
      marked: _yearLast,
    );

    await turnTo(tester, clock, DateTime(2027));

    expect(container.openCode, open.code);
    expect(toolsOnScreen(tester).year, 2026);
    expect(find.byType(HeatmapTodayMark), findsNothing);
    await expectOpenAndToday(
      tester,
      [open, _yearLast],
      open: open,
      marked: null,
    );
    expect(statOfDetail(tester, 5), startsWith('sequência 0 dias'));
    await letNoticesLeave(tester);
  }, variant: onWindows);

  // No task changes at midnight: only the clock tells the map about it.
  testWidgets('with nothing left open, the last midnight of the year still '
      'takes today and the streak out of the year that is over', (
    tester,
  ) async {
    final open = _yearLast.addDays(-1);
    reduceMotion(tester);
    final (container, clock) = await pumpLastMinute(
      tester,
      tasks: [
        ...tasksOn(open, TaskStatus.done, 1, 'before'),
        ...tasksOn(_yearLast, TaskStatus.done, 1, 'last'),
      ],
      start: _yearEnd,
      view: AppView.heatmap,
    );
    await pressInApp(tester, presses(LogicalKeyboardKey.arrowUp));
    await expectOpenAndToday(
      tester,
      [open, _yearLast],
      open: open,
      marked: _yearLast,
    );
    expect(statOfDetail(tester, 5), startsWith('sequência 2 dias'));

    await turnTo(tester, clock, DateTime(2027));

    expect(container.openCode, open.code);
    expect(toolsOnScreen(tester).year, 2026);
    await expectOpenAndToday(
      tester,
      [open, _yearLast],
      open: open,
      marked: null,
    );
    expect(find.byType(HeatmapTodayMark), findsNothing);
    expect(statOfDetail(tester, 5), startsWith('sequência 0 dias'));
    await letNoticesLeave(tester);
  }, variant: onWindows);
}
