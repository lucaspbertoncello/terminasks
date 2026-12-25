import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

/// Slides two fingers down a trackpad for 60 px, with the pointer at [place].
Future<void> scrollWithTwoFingers(WidgetTester tester, Offset place) async {
  final fingers = await tester.createGesture(kind: PointerDeviceKind.trackpad);
  await fingers.panZoomStart(place);
  await fingers.panZoomUpdate(place, pan: const Offset(0, 60));
  await fingers.panZoomEnd();
}

/// Expects the screen reader to find nothing on the screen to act on.
void expectNothingForScreenReader() {
  expect(
    find.semantics.byPredicate((node) => node.getSemanticsData().actions != 0),
    findsNothing,
  );
}
