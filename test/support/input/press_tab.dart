import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Moves the focus with Tab, until the ring is drawn.
Future<void> pressTab(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pump();
}
