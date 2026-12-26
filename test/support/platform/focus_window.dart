import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

/// Tells the app that its window has the keyboard, or has lost it.
Future<void> focusWindow(WidgetTester tester, {required bool isFocused}) {
  tester.binding.handleViewFocusChanged(
    ViewFocusEvent(
      viewId: tester.view.viewId,
      state: isFocused ? ViewFocusState.focused : ViewFocusState.unfocused,
      direction: ViewFocusDirection.undefined,
    ),
  );
  return tester.pump();
}
