import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

/// Clicks with the mouse where [part] is, whatever is there to hear it: a title
/// is only drawn, and the card behind it takes the click.
Future<void> clickOn(
  WidgetTester tester,
  Finder part, {
  int buttons = kPrimaryButton,
}) {
  return tester.tapAt(
    tester.getCenter(part),
    kind: PointerDeviceKind.mouse,
    buttons: buttons,
  );
}
