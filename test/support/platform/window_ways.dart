import 'package:flutter_test/flutter_test.dart';

import 'focus_window.dart';
import 'window_visibility.dart';

/// A way of the system to tell that the person went to another program, and that
/// they are back.
typedef WindowWay = ({
  String name,
  Future<void> Function(WidgetTester tester) leave,
  Future<void> Function(WidgetTester tester) comeBack,
});

/// The ways of the three systems. Linux only tells of the window; the others
/// also tell of the keyboard, apart from it and in any order.
final List<WindowWay> windowWays = [
  (name: 'only the window', leave: loseWindow, comeBack: _show),
  (
    name: 'the window before the keyboard',
    leave: (tester) async {
      await loseWindow(tester);
      await focusWindow(tester, isFocused: false);
    },
    comeBack: (tester) async {
      await _show(tester);
      await focusWindow(tester, isFocused: true);
    },
  ),
  (
    name: 'the keyboard before the window',
    leave: (tester) async {
      await focusWindow(tester, isFocused: false);
      await loseWindow(tester);
    },
    comeBack: (tester) async {
      await focusWindow(tester, isFocused: true);
      await _show(tester);
    },
  ),
  (
    name: 'a window that was minimized',
    leave: _minimize,
    comeBack: (tester) async {
      await _show(tester);
      await focusWindow(tester, isFocused: true);
    },
  ),
  (
    name: 'the keyboard before a window that was minimized',
    leave: _minimize,
    comeBack: (tester) async {
      await focusWindow(tester, isFocused: true);
      await _show(tester);
    },
  ),
];

Future<void> _minimize(WidgetTester tester) async {
  await focusWindow(tester, isFocused: false);
  hideWindow(tester);
}

Future<void> _show(WidgetTester tester) {
  showWindow(tester);
  return tester.pump();
}
