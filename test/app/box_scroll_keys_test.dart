import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/help/help_lines.dart';

import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/input/press_tab.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_categories_layer.dart';
import '../support/pump/pump_categories_panel.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_help.dart';
import '../support/pump/pump_layers.dart';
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

  testWidgets('the list of the routines scrolls from its box and from its '
      'buttons, which still answer Space', (tester) async {
    // Lower than the app lets its window be: there, the list scrolls by less
    // than one arrow.
    await pumpRoutineListLayer(tester, physicalSize: const Size(980, 400));
    final scroll = scrollIn(tester, routineBox);

    await pressAndRest(tester, LogicalKeyboardKey.arrowDown);
    expect(scroll.pixels, 40);

    await pressAndRest(tester, LogicalKeyboardKey.home);
    await pressTab(tester);
    expect(hasFocus(tester, routinePart('walk', 'edit')), isTrue);
    await pressAndRest(tester, LogicalKeyboardKey.end);
    expect(scroll.pixels, scroll.maxScrollExtent);
    expect(hasFocus(tester, routinePart('walk', 'edit')), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await settleLayer(tester);
    expect(routineBox, findsNothing);
    expect(formBox, findsOneWidget);
  }, variant: onWindows);

  testWidgets('the panel of the categories scrolls from a button, and not from '
      'a name nor from a color', (tester) async {
    // Lower than the app lets its window be: there, all of the panel fits.
    await pumpCategoriesLayer(tester, physicalSize: const Size(980, 300));
    final scroll = scrollIn(tester, categoriesBox);

    await pressAndRest(tester, LogicalKeyboardKey.pageDown);
    expect(scroll.pixels, 0, reason: 'a name');

    await pressTab(tester);
    await pressAndRest(tester, LogicalKeyboardKey.arrowDown);
    expect(scroll.pixels, 0, reason: 'a color');

    await pressTab(tester);
    await pressAndRest(tester, LogicalKeyboardKey.arrowDown);
    expect(scroll.pixels, 40, reason: 'a button');
  }, variant: onWindows);
}
