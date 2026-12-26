import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_measure.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/heatmap/heat_choice_provider.dart';

import '../../support/fakes/slow_tasks_repository.dart';
import '../../support/heatmap/measured_heatmap.dart';
import '../../support/heatmap/shown_heatmap.dart';
import '../../support/motion/reduce_motion.dart';
import '../../support/pixels/capture_pixels.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_heatmap.dart';
import '../../support/pump/pump_heatmap_tools.dart';
import '../../support/tasks/sample_task.dart';

const Duration _delay = Duration(milliseconds: 300);
const Duration _frame = Duration(milliseconds: 30);

final Day _lastYear = Day(2025, 12, 24);

Task _doneOn(Day day) {
  return sampleTask(id: day.code).copyWith(day: day, status: TaskStatus.done);
}

/// The heatmap of a task done on each of the last three years, whose next
/// readings take [_delay]. Everything in it is still.
Future<ProviderContainer> _pumpSlow(WidgetTester tester) async {
  final delay = ReadingDelay();
  reduceMotion(tester);
  final container = await pumpHeatmap(
    tester,
    tasks: [
      for (final year in [2024, 2025, 2026]) _doneOn(Day(year, 12, 2)),
    ],
    physicalSize: const Size(980, 640),
    overrides: [slowTasksRepository(delay)],
  );
  delay.time = _delay;
  return container;
}

/// Presses [part] with a finger, which leaves no trace on the screen.
Future<void> _press(WidgetTester tester, Finder part) async {
  await tester.tap(part);
  await tester.pump();
}

/// Every frame from now until another year is on the screen, all of which have
/// to be equal to [before].
Future<void> _expectStillUntilRead(
  WidgetTester tester,
  Uint8List before,
) async {
  final year = heatmapOnScreen(tester)?.year.year;
  var time = Duration.zero;
  while (heatmapOnScreen(tester)?.year.year == year) {
    expect(
      listEquals(await capturePng(tester), before),
      isTrue,
      reason: '$time',
    );
    expect(time, lessThan(_delay * 2));
    await tester.pump(_frame);
    time += _frame;
  }
  expect(time, greaterThanOrEqualTo(_delay - _frame));
}

void main() {
  testWidgets('until another year is read the screen is the one that was, and '
      'then it changes at once', (tester) async {
    await _pumpSlow(tester);
    final before = await capturePng(tester);

    await _press(tester, toolsPart('previousYear'));
    await _expectStillUntilRead(tester, before);

    expect(heatmapOnScreen(tester)?.openDay, _lastYear);
    expect(toolsOnScreen(tester).year, 2025);
    final arrived = await capturePng(tester);
    expect(listEquals(arrived, before), isFalse);
    await tester.pump(_delay);
    expect(listEquals(await capturePng(tester), arrived), isTrue);
  });

  testWidgets('what is chosen while another year is read changes nothing on '
      'the screen, and the year comes with it', (tester) async {
    final container = await _pumpSlow(tester);
    final before = await capturePng(tester);
    await _press(tester, toolsPart('previousYear'));

    await _press(tester, toolsPart('measure:hours'));
    expect(container.read(heatChoiceProvider).measure, HeatMeasure.hours);
    await _expectStillUntilRead(tester, before);

    expect(heatmapOnScreen(tester)?.choice.measure, HeatMeasure.hours);
    expect(toolsOnScreen(tester).choice.measure, HeatMeasure.hours);
  });

  testWidgets('two presses in a row go back two years', (tester) async {
    final container = await _pumpSlow(tester);

    await _press(tester, toolsPart('previousYear'));
    await _press(tester, toolsPart('previousYear'));

    expect(container.read(openDayProvider), Day(2024, 12, 24));
    expect(heatmapOnScreen(tester)?.openDay, measuredToday);
    await tester.pump(_delay);
    await waitForDatabase(tester);
    expect(heatmapOnScreen(tester)?.openDay, Day(2024, 12, 24));
  });

  testWidgets('a year that did not start is not waited for', (tester) async {
    await _pumpSlow(tester);

    await _press(tester, toolsPart('nextYear'));
    await waitForDatabase(tester);

    expect(heatmapOnScreen(tester)?.year.year, 2027);
  });

  for (final (name, place, day) in [
    (
      'the day between brackets opens it again',
      (WidgetTester tester) => cellInWindow(tester, measuredToday).center,
      measuredToday,
    ),
    (
      'the name of its month opens the first day of it',
      (WidgetTester tester) => tester.getCenter(heatmapMonth('2026-12')),
      Day(2026, 12, 1),
    ),
  ]) {
    testWidgets('while another year is read, a press on $name', (tester) async {
      final container = await _pumpSlow(tester);
      await _press(tester, toolsPart('previousYear'));
      expect(container.read(openDayProvider), _lastYear);

      await tester.tapAt(place(tester));
      await tester.pump();

      expect(container.read(openDayProvider), day);
      await tester.pump(_delay);
      await waitForDatabase(tester);
      expect(heatmapOnScreen(tester)?.openDay, day);
    });
  }

  testWidgets('when the day turns, the map of the day before stays until the '
      'new one is read', (tester) async {
    final container = await _pumpSlow(tester);
    final tomorrow = Day(2026, 12, 25);

    container.read(todayProvider.notifier).turnTo(tomorrow);
    container.read(openDayProvider.notifier).open(tomorrow);
    await tester.pump(_delay ~/ 2);
    expect(heatmapOnScreen(tester)?.today, measuredToday);
    expect(heatmapOnScreen(tester)?.openDay, measuredToday);

    await tester.pump(_delay);
    await waitForDatabase(tester);
    expect(heatmapOnScreen(tester)?.today, tomorrow);
    expect(heatmapOnScreen(tester)?.openDay, tomorrow);
  });
}
