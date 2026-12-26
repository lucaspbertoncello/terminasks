import 'package:flutter_test/flutter_test.dart';

import '../input/has_focus.dart';

// The ring and what is between it and what it goes around.
const double _ring = 3;

/// Expects [part] to have the focus, and to be seen whole in the [box] of its
/// panel, with the ring around it.
void expectFocusInSight(
  WidgetTester tester,
  Finder part, {
  required Finder box,
}) {
  expect(hasFocus(tester, part), isTrue, reason: '$part');
  final inside = tester.getRect(box).deflate(1);
  final seen = tester.getRect(part).inflate(_ring);
  expect(inside.expandToInclude(seen), inside, reason: '$part');
}
