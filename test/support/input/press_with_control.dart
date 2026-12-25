import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Presses [key] with Ctrl held down.
Future<void> pressWithControl(
  WidgetTester tester,
  LogicalKeyboardKey key,
) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pump();
}
