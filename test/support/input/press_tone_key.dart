import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Presses and releases `c`. Returns whether the app took the key.
Future<bool> pressToneKey(WidgetTester tester) {
  return tester.sendKeyEvent(LogicalKeyboardKey.keyC, character: 'c');
}
