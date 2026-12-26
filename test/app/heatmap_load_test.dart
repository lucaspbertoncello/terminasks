import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/heatmap/detail/heatmap_detail.dart';
import 'package:terminasks/ui/heatmap/heatmap_pane.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_tip.dart';
import 'package:terminasks/ui/heatmap/tools/heatmap_tools.dart';

import '../support/database/heatmap_container.dart';
import '../support/fakes/watched_tasks_repository.dart';
import '../support/heatmap/heatmap_keys.dart';
import '../support/heatmap/measured_heatmap.dart';
import '../support/heatmap/shown_heatmap.dart';
import '../support/input/add_mouse.dart';
import '../support/motion/watch_builds.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_heatmap.dart';
import '../support/tasks/sample_task.dart';

const int _taskCount = 5000;

final Day _firstDay = Day(2026, 1, 1);

/// As many tasks as [_taskCount], one after the other on the days from the
/// start of the year to today, and half of them done.
List<Task> _fullYear() {
  final dayCount = _firstDay.daysUntil(measuredToday) + 1;
  final days = [for (var at = 0; at < dayCount; at++) _firstDay.addDays(at)];
  return [
    for (var at = 0; at < _taskCount; at++)
      sampleTask(id: 't$at').copyWith(
        day: days[at % dayCount],
        dueDay: days[at % dayCount],
        status: at.isEven ? TaskStatus.done : TaskStatus.todo,
        doneOnDay: () => at.isEven ? days[at % dayCount] : null,
      ),
  ];
}

/// Shows the whole app with a full year, and goes from the board to the
/// heatmap.
Future<ProviderContainer> _pumpFullYear(WidgetTester tester) async {
  final container = await pumpDay(
    tester,
    tasks: _fullYear(),
    overrides: [watchedTasksRepository()],
  );
  expect(container.readsOf(2026), 0);
  await pressInApp(tester, writes('V'));
  final counts = heatmapOnScreen(tester)?.counts;
  expect(counts?.values.reduce((sum, count) => sum + count), _taskCount / 2);
  return container;
}

void main() {
  testWidgets('a year of 5000 tasks is read once, and 30 arrows in it do not '
      'read it again', (tester) async {
    final container = await _pumpFullYear(tester);
    expect(container.readsOf(2026), 1);

    for (var step = 0; step < 30; step++) {
      await pressInApp(tester, presses(LogicalKeyboardKey.arrowLeft));
    }

    final there = measuredToday.addDays(-7 * 30);
    expect(there.year, 2026);
    expect(heatmapOnScreen(tester)?.openDay, there);
    expect(container.readsOf(2026), 1);
    expect(container.letGoOf(2026), 0);
  }, variant: onWindows);

  testWidgets('the mouse over 50 days builds neither the bar nor the summary '
      'again', (tester) async {
    await _pumpFullYear(tester);
    final mouse = await addMouse(tester);
    final built = watchBuilds();

    for (var step = 0; step < 50; step++) {
      final day = _firstDay.addDays(step * 7);
      await mouse.moveTo(cellInWindow(tester, day).center);
      await tester.pump();
      expect(textOfTip(tester), heatmapOnScreen(tester)?.textOf(day));
    }

    expect(built, contains(HeatmapTip));
    expect(
      built.intersection({HeatmapPane, HeatmapTools, HeatmapDetail}),
      isEmpty,
    );
  }, variant: onWindows);
}
