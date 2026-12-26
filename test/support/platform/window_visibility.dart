import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Hides the window, as when the person minimizes it, until [showWindow] or the
/// end of the test. No frame is drawn meanwhile.
void hideWindow(WidgetTester tester) {
  _go(tester, const [AppLifecycleState.inactive, AppLifecycleState.hidden]);
  addTearDown(() => showWindow(tester));
}

/// Brings the window back: the next frame is the first one that is seen.
void showWindow(WidgetTester tester) {
  _go(tester, const [AppLifecycleState.inactive, AppLifecycleState.resumed]);
}

/// Another window takes the focus, until the end of the test. This one is still
/// seen.
Future<void> loseWindow(WidgetTester tester) async {
  _go(tester, const [AppLifecycleState.inactive]);
  addTearDown(() => showWindow(tester));
  await tester.pump();
}

void _go(WidgetTester tester, List<AppLifecycleState> states) {
  if (tester.binding.lifecycleState != states.last) {
    states.forEach(tester.binding.handleAppLifecycleStateChanged);
  }
}
