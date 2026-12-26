import 'package:flutter_test/flutter_test.dart';

import 'add_mouse.dart';

/// Clicks on [part] with a mouse that stays there, over what is born in its
/// place.
Future<void> clickAndStay(WidgetTester tester, Finder part) async {
  final mouse = await addMouse(tester);
  final place = tester.getCenter(part);
  await mouse.moveTo(place);
  await mouse.down(place);
  await mouse.up();
  await tester.pumpAndSettle();
}
