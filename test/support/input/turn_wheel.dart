import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

/// Turns the wheel of a mouse that is at [place] by [delta], and waits for what
/// it scrolls to stop.
Future<void> turnWheel(WidgetTester tester, Offset place, Offset delta) async {
  final wheel = TestPointer(1, PointerDeviceKind.mouse)..hover(place);
  await tester.sendEventToBinding(wheel.scroll(delta));
  await tester.pumpAndSettle();
}
