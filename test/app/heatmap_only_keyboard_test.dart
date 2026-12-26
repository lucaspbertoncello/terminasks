import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_measure.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/heatmap/heat_choice_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../support/database/category_scene.dart' show health, house;
import '../support/heatmap/heatmap_keys.dart';
import '../support/input/has_focus.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_filter_bar.dart';
import '../support/pump/pump_heatmap.dart';
import '../support/tasks/sample_task.dart';

/// Expects j to still go to the next day, which takes the focus to the days.
Future<void> _expectWalking(WidgetTester tester) async {
  final next = openDayOf(tester).addDays(1);
  await pressInApp(tester, writes('j'));
  expect(openDayOf(tester), next);
  expect(heatmapOnScreen(tester)?.openDay, next);
  expect(isOnMap(tester), isTrue);
}

void main() {
  testWidgets('with the keyboard alone: to the map, to another year and back, '
      'another measure, two categories and the board', (tester) async {
    // The day on which the walk ends.
    final day = Day(2026, 12, 28);
    final container = await pumpDay(
      tester,
      tasks: [sampleTask().copyWith(day: day, dueDay: day)],
      categories: [house, health],
    );

    await pressInApp(tester, writes('V'));
    expect(container.read(viewProvider), AppView.heatmap);
    await _expectWalking(tester);

    await pressInApp(tester, presses(LogicalKeyboardKey.arrowRight));
    expect(openDayOf(tester), Day(2027, 1, 1));
    expect(heatmapOnScreen(tester)?.year.year, 2027);
    await pressInApp(tester, presses(LogicalKeyboardKey.arrowLeft));
    expect(heatmapOnScreen(tester)?.year.year, 2026);
    await _expectWalking(tester);

    await tabToButton(tester, 'horas');
    await pressInApp(tester, presses(LogicalKeyboardKey.enter));
    expect(container.read(heatChoiceProvider).measure, HeatMeasure.hours);
    await _expectWalking(tester);

    await tabToButton(tester, 'filtrar por categoria: todas');
    await pressInApp(tester, presses(LogicalKeyboardKey.enter));
    for (final option in [1, 2]) {
      await pressInApp(tester, presses(LogicalKeyboardKey.arrowDown));
      expect(hasFocus(tester, filterOption(option)), isTrue);
      await pressInApp(tester, presses(LogicalKeyboardKey.enter));
    }
    expect(
      container.read(heatChoiceProvider).filter.chosen(FilterFacet.category),
      {house.id, health.id},
    );
    await pressInApp(tester, presses(LogicalKeyboardKey.escape));
    expect(filterList, findsNothing);
    await _expectWalking(tester);

    await pressInApp(tester, presses(LogicalKeyboardKey.enter));
    expect(container.read(viewProvider), AppView.board);
    expect(openDayOf(tester), day);
    await pressInApp(tester, writes('j'));
    expect(container.read(selectedTaskProvider), 't1');
    expect(hasFocus(tester, cardPart('t1')), isTrue);
  }, variant: onWindows);
}
