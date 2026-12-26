import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/routines/list/routine_list_panel.dart';

import '../support/input/focus_ring.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/input/press_tab.dart';
import '../support/input/press_with_shift.dart';
import '../support/look/command_scene.dart';
import '../support/look/expect_focus_in_sight.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_categories_layer.dart';
import '../support/pump/pump_categories_panel.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_help.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_long_list.dart';
import '../support/pump/pump_routine_list.dart';
import '../support/pump/pump_scroll_keys.dart';
import '../support/scroll/scroll_in.dart';

// The smallest window of the app.
const Size _smallest = Size(980, 640);

/// Goes with Tab through [stops], which the focus reaches one after the other
/// from the one before the first, and back with Shift and Tab, and expects each
/// one to be seen whole in [box].
Future<void> _expectStopsInSight(
  WidgetTester tester,
  List<Finder> stops, {
  required Finder box,
}) async {
  for (final stop in stops.skip(1)) {
    await pressTab(tester);
    await tester.pumpAndSettle();
    expectFocusInSight(tester, stop, box: box);
  }
  for (final stop in stops.reversed.skip(1)) {
    await pressWithShift(tester, LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expectFocusInSight(tester, stop, box: box);
  }
}

void main() {
  testWidgets('in the smallest window, every stop of the categories is seen '
      'whole', (tester) async {
    final scene = commandScene();
    final categories = [...scene.categories, ...scene.many];
    await pumpCategoriesLayer(
      tester,
      categories: categories,
      physicalSize: _smallest,
    );
    final stops = [
      for (final category in categories) ...[
        rowPart(category.id, 'name'),
        rowPart(category.id, 'color:${category.color.index}'),
        rowPart(category.id, 'delete'),
      ],
      panelPart('field'),
      panelPart('create'),
    ];
    expect(hasFocus(tester, stops.first), isTrue);
    expect(scrollIn(tester, categoriesBox).maxScrollExtent, greaterThan(0));

    await _expectStopsInSight(tester, stops, box: categoriesBox);
  }, variant: onWindows);

  testWidgets('in the smallest window, every stop of the fixed tasks is seen '
      'whole', (tester) async {
    await pumpLongRoutineList(tester, physicalSize: _smallest);
    final panel = tester.widget<RoutineListPanel>(
      find.byType(RoutineListPanel),
    );
    final stops = [
      for (final routine in panel.routines)
        for (final button in ['edit', 'stop'])
          routinePart(routine.part.routineId, button),
      listPart('new'),
    ];
    expect(scrollIn(tester, routineBox).maxScrollExtent, greaterThan(0));
    await pressTab(tester);
    await tester.pumpAndSettle();
    expectFocusInSight(tester, stops.first, box: routineBox);

    await _expectStopsInSight(tester, stops, box: routineBox);
  }, variant: onWindows);

  testWidgets('the help has nothing that Tab reaches, and Tab leaves it where '
      'it is', (tester) async {
    await pumpDay(tester, physicalSize: _smallest);
    await pressCharacter(tester, '?');
    await settleLayer(tester);
    final scroll = scrollIn(tester, helpPart());
    // Away from the top, where a Tab that took it back would show.
    await pressAndRest(tester, LogicalKeyboardKey.end);
    final end = scroll.pixels;
    expect(end, greaterThan(0));

    await pressTab(tester);
    await tester.pumpAndSettle();
    expect(scroll.pixels, end);
    await pressWithShift(tester, LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();

    expect(focusRing, findsNothing);
    expect(scroll.pixels, end);
  }, variant: onWindows);
}
