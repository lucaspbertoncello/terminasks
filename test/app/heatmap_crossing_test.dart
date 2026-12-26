import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../support/database/heatmap_container.dart';
import '../support/fakes/slow_tasks_repository.dart';
import '../support/fakes/watched_tasks_repository.dart';
import '../support/heatmap/heatmap_keys.dart';
import '../support/heatmap/shown_heatmap.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_heatmap.dart';
import '../support/pump/pump_layers.dart';
import '../support/tasks/sample_task.dart';

const LogicalKeyboardKey _right = LogicalKeyboardKey.arrowRight;

const Duration _delay = Duration(milliseconds: 100);

// Between two repeats of a key that is held.
const Duration _repeat = Duration(milliseconds: 33);

final Day _lastSunday = Day(2025, 12, 28);

/// The day of [year] on which a task was done.
Day _doneIn(int year) => Day(year, 6, 10);

final List<Task> _tasks = [
  for (final year in [2025, 2026])
    sampleTask(id: '$year')
        .copyWith(day: _doneIn(year), status: TaskStatus.done),
];

/// Shows the app on the map of 2025, whose next readings take [_delay], with
/// [_lastSunday] open and the focus on it.
Future<ProviderContainer> _pumpSlow(WidgetTester tester) async {
  final delay = ReadingDelay();
  final container = await pumpDay(
    tester,
    overrides: [
      opensOnHeatmap,
      watchedTasksRepository(
        answer: () async* {
          await Future<void>.delayed(delay.time);
          yield _tasks;
        },
      ),
    ],
  );
  await openOnMap(tester, _lastSunday);
  await settleLayer(tester);
  await clickOnDay(tester, _lastSunday);
  expect(isOnMap(tester), isTrue);
  delay.time = _delay;
  return container;
}

/// Expects a whole map on the screen, with the tip on its open day, and gives
/// its year.
int _expectWholeMap(WidgetTester tester, {required String reason}) {
  final heatmap = heatmapOnScreen(tester);
  if (heatmap == null) {
    fail('There is no map: $reason');
  }
  final year = heatmap.year.year;
  expect(toolsOnScreen(tester).year, year, reason: reason);
  expect(shownCells(tester).cells.year.year, year, reason: reason);
  // Nothing is done in a year that did not start.
  expect(
    heatmap.levelOf(_doneIn(year)),
    year == 2027 ? 0 : isPositive,
    reason: reason,
  );
  expect(textOfTip(tester), heatmap.textOf(heatmap.openDay), reason: reason);
  return year;
}

void main() {
  testWidgets('the arrow that leaves the year opens the day at once, and the '
      'map and its tip stay as they were until the other year is '
      'read', (tester) async {
    await _pumpSlow(tester);
    final before = heatmapOnScreen(tester);
    final there = Day(2026, 1, 4);
    const frame = Duration(milliseconds: 10);

    await tester.sendKeyEvent(_right);
    expect(openDayOf(tester), there);
    var time = Duration.zero;
    await tester.pump();
    while (_expectWholeMap(tester, reason: '$time') == 2025) {
      expect(heatmapOnScreen(tester), same(before), reason: '$time');
      expect(time, lessThan(_delay * 2));
      await tester.pump(frame);
      time += frame;
    }

    expect(time, greaterThanOrEqualTo(_delay - frame));
    expect(heatmapOnScreen(tester)?.openDay, there);
    expect(isOnMap(tester), isTrue);
  }, variant: onWindows);

  testWidgets('the arrow held down over two ends of a year never waits, and no '
      'frame is without a map', (tester) async {
    final container = await _pumpSlow(tester);
    final years = <int>[];
    final readsBefore = container.readsOf(2026);

    await tester.sendKeyDownEvent(_right);
    for (var step = 1; step <= 60; step++) {
      if (step > 1) {
        await tester.sendKeyRepeatEvent(_right);
      }
      expect(openDayOf(tester), _lastSunday.addDays(7 * step));
      await tester.pump(_repeat);
      final year = _expectWholeMap(tester, reason: 'step $step');
      years.add(year);
      if (openDayOf(tester).year == 2027) {
        expect(year, 2027, reason: 'step $step');
      }
    }
    await tester.sendKeyUpEvent(_right);

    expect(openDayOf(tester), Day(2027, 2, 21));
    expect(heatmapOnScreen(tester)?.openDay, Day(2027, 2, 21));
    expect(years.toSet(), {2025, 2026, 2027});
    expect(container.readsOf(2026), readsBefore + 1);
    expect(container.readsOf(2027), 0);
    // The last weeks are still being read, for the days above.
    await settleLayer(tester);
  }, variant: onWindows);
}
