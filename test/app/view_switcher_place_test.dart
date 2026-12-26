import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';

import '../support/input/add_mouse.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_tab.dart';
import '../support/input/press_with_shift.dart';
import '../support/look/look_differences.dart';
import '../support/look/today_look.dart';
import '../support/look/today_scene.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_board.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_filter_bar.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_view_switcher.dart';
import '../support/tasks/sample_task.dart';

final Finder _shift = filterButton(FilterFacet.shift);

/// The app in the smallest window, with two categories chosen: the line of the
/// filters does not fit before the switcher.
Future<ProviderContainer> _pumpSmallest(WidgetTester tester) {
  return pumpDay(
    tester,
    tasks: [sampleTask()],
    categories: todayScene().categories,
    physicalSize: const Size(980, 640),
    filter: BoardFilter.empty
        .toggled(FilterFacet.category, 'cli')
        .toggled(FilterFacet.category, 'tra'),
  );
}

void main() {
  for (final tone in Tone.values) {
    testWidgets('with the mouse over agenda, the switcher is the one of today, '
        'in ${tone.code}', (tester) async {
      await pumpBoard(tester, 'board', tone: tone);
      final mouse = await addMouse(tester);

      await mouse.moveTo(tester.getCenter(viewOption(AppView.agenda)));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      final differences = await lookDifferences(
        tester,
        TodayLook.read('hover'),
        tone: tone,
        covers: (path) => path.startsWith('views'),
      );
      expect(differences, isEmpty);
    }, variant: onWindows);
  }

  testWidgets('in the smallest window, a click on what is seen of turno opens '
      'its list and shows the whole button', (tester) async {
    final container = await _pumpSmallest(tester);
    // The line ends 20 px before the switcher.
    final end = tester.getRect(find.byKey(const ValueKey('views'))).left - 20;
    expect(end, 677);
    final button = tester.getRect(_shift);
    expect(button.left, lessThan(end - 8));
    expect(button.right, greaterThan(end));

    await tester.tapAt(
      Offset(button.left + 6, button.center.dy),
      kind: PointerDeviceKind.mouse,
    );
    await settleLayer(tester);

    expect(container.read(openFacetProvider)?.facet, FilterFacet.shift);
    expect(filterList, findsOneWidget);
    expect(tester.getRect(_shift).right, lessThanOrEqualTo(end - 4));
  }, variant: onWindows);

  testWidgets('in the smallest window, Tab goes through the filters, the '
      'search, resetar and the views, and Shift+Tab back', (tester) async {
    await _pumpSmallest(tester);
    final stops = [
      for (final facet in FilterFacet.values) filterButton(facet),
      filterPart('search'),
      filterPart('clearFilters'),
      viewOption(AppView.board),
      viewOption(AppView.agenda),
      viewOption(AppView.heatmap),
    ];
    for (final stop in stops) {
      expect(stop, findsOneWidget);
    }
    // The bar at the top and the date come before.
    for (var tabs = 0; tabs < 30 && !hasFocus(tester, stops.first); tabs++) {
      await pressTab(tester);
    }
    expect(hasFocus(tester, stops.first), isTrue);

    for (final (index, stop) in stops.indexed.skip(1)) {
      await pressTab(tester);
      expect(hasFocus(tester, stop), isTrue, reason: 'Tab to $index');
    }
    for (final (index, stop) in stops.indexed.toList().reversed.skip(1)) {
      await pressWithShift(tester, LogicalKeyboardKey.tab);
      await tester.pump();
      expect(hasFocus(tester, stop), isTrue, reason: 'Shift+Tab to $index');
    }
  }, variant: onWindows);
}
