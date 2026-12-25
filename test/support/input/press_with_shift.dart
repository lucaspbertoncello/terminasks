import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Presses and releases [key] with Shift held down.
Future<void> pressWithShift(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
}
