import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Whether the focus is on [control] itself, not on something that holds it.
bool hasFocus(WidgetTester tester, Finder control) {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) {
    return false;
  }
  final element = tester.element(control);
  var isInside = false;
  focused.visitAncestorElements((ancestor) {
    isInside = ancestor == element;
    return !isInside;
  });
  return isInside;
}
