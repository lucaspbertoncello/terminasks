import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';

import '../../heatmap/shown_heatmap.dart';
import '../../pump/pump_filter_bar.dart';
import '../../pump/pump_heatmap.dart';
import '../../pump/pump_heatmap_detail.dart';
import '../../pump/pump_heatmap_tools.dart';
import '../../pump/pump_view_switcher.dart';
import '../moment_acts.dart';
import '../test_moments.dart';

/// The moments of the group `heatmap` in an order in which each one begins where
/// the one before it ended: the board first, then the map with nothing chosen.
final MomentSteps heatmapStepsInARow = {
  'heatmapByKey': MomentStep(press('v'), before: press('v')),
  ..._keysOfTheOtherViews,
  ..._tools,
  ..._categories,
  ..._days,
  'heatmapNew': MomentStep(press('n')),
  'heatmapLeave': MomentStep(press('v'), before: _escape),
  'heatmapButton': MomentStep(click(viewOption(AppView.heatmap))),
  'heatmapOpenBoard': MomentStep(click(detailPart('openBoard'))),
  'heatmapEnter': MomentStep(
    pressKey(LogicalKeyboardKey.enter),
    before: press('V'),
  ),
  'heatmapEdit': MomentStep(press('e'), before: press('V')),
};

/// What is of a card, of the filters or of the hours, while nothing has the
/// focus.
final MomentSteps _keysOfTheOtherViews = {
  'heatmapToggle': MomentStep(press('x')),
  'heatmapSpace': MomentStep(pressKey(LogicalKeyboardKey.space)),
  'heatmapDelete': MomentStep(press('d')),
  'heatmapShift': MomentStep(pressShifted(LogicalKeyboardKey.arrowRight)),
  'heatmapMoveLetter': MomentStep(press('L')),
  'heatmapFirst': MomentStep(press('g')),
  'heatmapLast': MomentStep(press('G')),
  'heatmapSearch': MomentStep(press('/')),
  'heatmapFilter': MomentStep(press('f')),
  'heatmapClearFilters': MomentStep(press('F')),
  'heatmapTaller': MomentStep(press('+')),
  'heatmapSizeBack': MomentStep(press('0')),
};

final MomentSteps _tools = {
  'heatmapMeasure': MomentStep(click(toolsPart('measure:hours'))),
  'heatmapSameMeasure': MomentStep(click(toolsPart('measure:hours'))),
  'heatmapStretch': MomentStep(click(toolsPart('unit:week'))),
  'heatmapSameStretch': MomentStep(click(toolsPart('unit:week'))),
};

/// Each one leaves the list closed, and the last one every category counting.
final MomentSteps _categories = {
  'heatmapListOpen': MomentStep(_pressCategories),
  'heatmapListArrow': MomentStep(pressKey(LogicalKeyboardKey.arrowDown)),
  'heatmapListEscape': MomentStep(_escape),
  'heatmapListClose': MomentStep(_pressCategories, before: _pressCategories),
  'heatmapListAway': const MomentStep(_clickAway, before: _openList),
  'heatmapCategory': MomentStep(click(filterOption(2)), before: _openList),
  'heatmapCategoryOff': MomentStep(click(filterOption(2))),
  'heatmapAllCategories': MomentStep(
    click(filterOption(0)),
    before: click(filterOption(2)),
  ),
};

/// Those that go from day to day, from 24/12/2026.
final MomentSteps _days = {
  'heatmapSameDay': MomentStep(
    _clickOn(Day(2026, 12, 24)),
    before: _pressCategories,
  ),
  'heatmapSameMonth': MomentStep(click(heatmapMonth('2026-12'))),
  'heatmapFutureDay': MomentStep(_clickOn(Day(2026, 12, 28))),
  'heatmapDay': MomentStep(_clickOn(Day(2026, 5, 13))),
  'heatmapDoubleClick': MomentStep(_clickTwiceOn(Day(2026, 5, 20))),
  'heatmapMonth': MomentStep(click(heatmapMonth('2026-08'))),
  'heatmapNextDay': MomentStep(pressKey(LogicalKeyboardKey.arrowDown)),
  'heatmapNextWeek': MomentStep(press('l')),
  'heatmapWeekKey': MomentStep(press('}')),
  'heatmapToday': MomentStep(press('t')),
  'heatmapPastYearEnd': MomentStep(
    pressKey(LogicalKeyboardKey.arrowUp),
    before: _open(Day(2026, 1, 1)),
  ),
  'heatmapAcrossTheYear': MomentStep(pressKey(LogicalKeyboardKey.arrowLeft)),
  'heatmapYear': MomentStep(
    click(toolsPart('previousYear')),
    before: press('t'),
  ),
};

final MomentAct _escape = pressKey(LogicalKeyboardKey.escape);

final MomentAct _pressCategories = click(toolsPart('categories'));

Future<void> _openList(WidgetTester tester) => _pressCategories(tester);

MomentAct _open(Day day) {
  return (tester) async {
    tester.container().read(openDayProvider.notifier).open(day);
  };
}

MomentAct _clickOn(Day day) =>
    (tester) => clickOnDay(tester, day);

/// Both clicks before the map answers.
MomentAct _clickTwiceOn(Day day) {
  return (tester) async {
    final place = cellInWindow(tester, day).center;
    await tester.tapAt(place, kind: PointerDeviceKind.mouse);
    await tester.tapAt(place, kind: PointerDeviceKind.mouse);
  };
}

/// Clicks where the summary has nothing, below what it tells.
Future<void> _clickAway(WidgetTester tester) {
  final corner = tester.getBottomLeft(heatmapBox);
  return tester.tapAt(
    corner + const Offset(8, -8),
    kind: PointerDeviceKind.mouse,
  );
}
