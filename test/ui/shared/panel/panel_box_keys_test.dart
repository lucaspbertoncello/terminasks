import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/press_with_control.dart';
import '../../../support/input/press_with_shift.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_panel_box.dart';
import '../../../support/pump/pump_scroll_keys.dart';

// 86% of 400, and what is left of it inside the border.
const double _seen = 342;
const double _page = _seen * 0.875;

/// Where the content is after [key], from 500 px down.
Future<double> _after(WidgetTester tester, LogicalKeyboardKey key) async {
  panelBoxScroll(tester).jumpTo(500);
  await pressAndRest(tester, key);
  return panelBoxScroll(tester).pixels;
}

void main() {
  testWidgets('with nothing in it to take the focus, its keys scroll it as in '
      'a browser', (tester) async {
    final left = await pumpPanelBox(tester);
    expect(panelBoxScroll(tester).viewportDimension, _seen);
    final end = panelBoxScroll(tester).maxScrollExtent;

    for (final (key, place) in [
      (LogicalKeyboardKey.arrowDown, 540.0),
      (LogicalKeyboardKey.arrowUp, 460.0),
      (LogicalKeyboardKey.pageDown, 500 + _page),
      (LogicalKeyboardKey.pageUp, 500 - _page),
      (LogicalKeyboardKey.space, 500 + _page),
      (LogicalKeyboardKey.home, 0.0),
      (LogicalKeyboardKey.end, end),
    ]) {
      expect(
        await _after(tester, key),
        moreOrLessEquals(place, epsilon: 0.51),
        reason: key.keyLabel,
      );
    }
    expect(left, isEmpty);

    panelBoxScroll(tester).jumpTo(500);
    await pressWithShift(tester, LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(
      panelBoxScroll(tester).pixels,
      moreOrLessEquals(500 - _page, epsilon: 0.51),
    );
  }, variant: onWindows);

  testWidgets('its other keys go on to who is around it', (tester) async {
    final left = await pumpPanelBox(tester);

    await pressAndRest(tester, LogicalKeyboardKey.escape);
    await pressAndRest(tester, LogicalKeyboardKey.keyQ);

    expect(left, [LogicalKeyboardKey.escape, LogicalKeyboardKey.keyQ]);
    expect(panelBoxScroll(tester).pixels, 0);
  }, variant: onWindows);

  testWidgets('with Ctrl, only Home and End scroll', (tester) async {
    final button = testFocus();
    await pumpPanelBox(tester, first: panelBoxButton(() {}, focusNode: button));
    button.requestFocus();
    await tester.pump();

    for (final key in [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.pageDown,
      LogicalKeyboardKey.space,
    ]) {
      panelBoxScroll(tester).jumpTo(500);
      await pressWithControl(tester, key);
      await tester.pumpAndSettle();
      expect(panelBoxScroll(tester).pixels, 500, reason: key.keyLabel);
    }

    await pressWithControl(tester, LogicalKeyboardKey.end);
    await tester.pumpAndSettle();
    expect(
      panelBoxScroll(tester).pixels,
      panelBoxScroll(tester).maxScrollExtent,
    );
    await pressWithControl(tester, LogicalKeyboardKey.home);
    await tester.pumpAndSettle();
    expect(panelBoxScroll(tester).pixels, 0);
  }, variant: onWindows);
}
