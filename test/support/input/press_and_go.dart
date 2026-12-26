import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Presses the mouse at [from], moves it to [to], or leaves it there, and lets
/// it go. The next press is not the second of two.
Future<void> pressAndGo(
  WidgetTester tester,
  Offset from, {
  Offset? to,
  int buttons = kPrimaryButton,
}) async {
  final mouse = await tester.startGesture(
    from,
    kind: PointerDeviceKind.mouse,
    buttons: buttons,
  );
  if (to != null) {
    await mouse.moveTo(to);
  }
  await mouse.up();
  await tester.pump(kDoubleTapTimeout);
}

/// Does [act] with [key] held down.
Future<void> holdingKey(
  WidgetTester tester,
  LogicalKeyboardKey key,
  Future<void> Function() act,
) async {
  await tester.sendKeyDownEvent(key);
  await act();
  await tester.sendKeyUpEvent(key);
}
