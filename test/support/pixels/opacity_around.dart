import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// How much of [shown] is seen, from 0 to 1, by the nearest [Opacity] around
/// it.
double opacityAround(WidgetTester tester, Finder shown) {
  final opacity = find.ancestor(of: shown, matching: find.byType(Opacity));
  return tester.widget<Opacity>(opacity.first).opacity;
}
