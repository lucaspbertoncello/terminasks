import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

/// Slides two fingers down a trackpad for 60 px, or by [pan], with the pointer
/// at [place].
Future<void> scrollWithTwoFingers(
  WidgetTester tester,
  Offset place, {
  Offset pan = const Offset(0, 60),
}) async {
  final fingers = await tester.createGesture(kind: PointerDeviceKind.trackpad);
  await fingers.panZoomStart(place);
  await fingers.panZoomUpdate(place, pan: pan);
  await fingers.panZoomEnd();
}
