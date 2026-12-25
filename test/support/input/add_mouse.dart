import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

/// A mouse that is over the corner of the screen, away from everything.
Future<TestGesture> addMouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(
    kind: PointerDeviceKind.mouse,
    pointer: 1,
  );
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}
