import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// How much of [shown] is seen, from 0 to 1, through every movement that fades
/// it.
double seenThroughFades(WidgetTester tester, Finder shown) {
  return tester
      .widgetList<FadeTransition>(
        find.ancestor(of: shown, matching: find.byType(FadeTransition)),
      )
      .fold(1, (seen, fade) => seen * fade.opacity.value);
}
