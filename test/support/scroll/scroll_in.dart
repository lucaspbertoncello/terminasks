import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Where the outermost area that scrolls in [box] is.
ScrollPosition scrollIn(WidgetTester tester, Finder box) {
  final area = find.descendant(of: box, matching: find.byType(Scrollable));
  return tester.state<ScrollableState>(area.first).position;
}
