import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/routines/list/routine_list_panel.dart';
import 'package:terminasks/ui/help/help_lines.dart';

import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/input/press_tab.dart';
import '../support/input/press_with_shift.dart';
import '../support/look/command_scene.dart';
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

const Size _smallest = Size(980, 640);

/// Whether all of the line [index] of the help is in its box.
bool _isLineSeen(WidgetTester tester, int index) {
  final box = tester.getRect(helpBox);
  final line = tester.getRect(helpPart('line:$index'));
  return line.top >= box.top && line.bottom <= box.bottom;
}

/// Expects the arrows, Page Up, Page Down, Home and End to scroll [box], which
/// starts at its top and has more than two arrows to scroll.
Future<void> _expectScrolledByKeys(WidgetTester tester, Finder box) async {
  final scroll = scrollIn(tester, box);
  final end = scroll.maxScrollExtent;
  expect(scroll.pixels, 0);
  expect(end, greaterThan(80));
  Future<double> after(LogicalKeyboardKey key) async {
    await pressAndRest(tester, key);
    return scroll.pixels;
  }

  expect(await after(LogicalKeyboardKey.arrowDown), 40);
  expect(await after(LogicalKeyboardKey.arrowDown), 80);
  expect(await after(LogicalKeyboardKey.arrowUp), 40);
  expect(await after(LogicalKeyboardKey.home), 0);
  expect(await after(LogicalKeyboardKey.pageDown), greaterThan(40));
  expect(await after(LogicalKeyboardKey.pageUp), lessThan(40));
  expect(await after(LogicalKeyboardKey.end), end);
  expect(await after(LogicalKeyboardKey.home), 0);
}

Future<void> _openHelp(WidgetTester tester) async {
  await pumpDay(tester, physicalSize: _smallest);
  await pressCharacter(tester, '?');
  await settleLayer(tester);
  expect(helpBox, findsOneWidget);
}

void main() {
  testWidgets('in the smallest window the help goes from its first line to the '
      'last one, and back, by the keys alone', (tester) async {
    await _openHelp(tester);
    final last = helpLines.length - 1;
    expect(_isLineSeen(tester, 0), isTrue);
    expect(_isLineSeen(tester, last), isFalse);

    // Each line is seen on the way.
    final seen = <int>{};
    final scroll = scrollIn(tester, helpBox);
    for (var press = 0; press < 50; press++) {
      seen.addAll([
        for (var line = 0; line <= last; line++)
          if (_isLineSeen(tester, line)) line,
      ]);
      if (scroll.pixels == scroll.maxScrollExtent) {
        break;
      }
      await pressAndRest(tester, LogicalKeyboardKey.arrowDown);
    }
    expect(seen, hasLength(helpLines.length));

    await pressAndRest(tester, LogicalKeyboardKey.home);
    expect(_isLineSeen(tester, 0), isTrue);
    await pressAndRest(tester, LogicalKeyboardKey.space);
    expect(_isLineSeen(tester, last), isTrue);
  }, variant: onWindows);

  for (final (name, press) in <(String, Future<bool> Function(WidgetTester))>[
    ('?', (tester) => pressCharacter(tester, '?')),
    ('q', (tester) => pressCharacter(tester, 'q')),
    ('Esc', (tester) => tester.sendKeyEvent(LogicalKeyboardKey.escape)),
  ]) {
    testWidgets('$name still closes the help after it scrolled', (
      tester,
    ) async {
      await _openHelp(tester);
      await pressAndRest(tester, LogicalKeyboardKey.end);
      expect(scrollIn(tester, helpBox).pixels, greaterThan(0));

      await press(tester);
      await settleLayer(tester);

      expect(helpBox, findsNothing);
    }, variant: onWindows);
  }

  testWidgets('the list of the routines scrolls from its box, where it opens, '
      'and from its buttons, which still answer Space', (tester) async {
    await pumpLongRoutineList(tester, physicalSize: _smallest);
    final scroll = scrollIn(tester, routineBox);
    final panel = tester.widget<RoutineListPanel>(
      find.byType(RoutineListPanel),
    );
    final edit = routinePart(panel.routines.first.part.routineId, 'edit');

    await _expectScrolledByKeys(tester, routineBox);
    await pressAndRest(tester, LogicalKeyboardKey.space);
    expect(scroll.pixels, greaterThan(40));
    await pressWithShift(tester, LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(scroll.pixels, lessThan(40));
    await pressAndRest(tester, LogicalKeyboardKey.home);

    await pressTab(tester);
    await tester.pumpAndSettle();
    expect(hasFocus(tester, edit), isTrue);
    await _expectScrolledByKeys(tester, routineBox);
    expect(hasFocus(tester, edit), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await settleLayer(tester);
    expect(routineBox, findsNothing);
    expect(formBox, findsOneWidget);
  }, variant: onWindows);

  testWidgets('the panel of the categories scrolls from a button, and not from '
      'a name nor from a color', (tester) async {
    final scene = commandScene();
    await pumpCategoriesLayer(
      tester,
      categories: [...scene.categories, ...scene.many],
      physicalSize: _smallest,
    );
    final scroll = scrollIn(tester, categoriesBox);

    await pressAndRest(tester, LogicalKeyboardKey.pageDown);
    expect(scroll.pixels, 0, reason: 'a name');

    await pressTab(tester);
    await pressAndRest(tester, LogicalKeyboardKey.arrowDown);
    expect(scroll.pixels, 0, reason: 'a color');

    await pressTab(tester);
    await _expectScrolledByKeys(tester, categoriesBox);
  }, variant: onWindows);
}
