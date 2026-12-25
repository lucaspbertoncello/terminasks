import 'package:flutter_test/flutter_test.dart';

import 'add_mouse.dart';

/// Stops a mouse at the point [at] until the tooltip of what is there shows.
Future<void> showTooltip(WidgetTester tester, Offset at) async {
  final mouse = await addMouse(tester);
  await mouse.moveTo(at);
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump();
}
