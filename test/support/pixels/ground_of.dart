import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The color painted behind [part]: its own when it is a box, or else that of
/// the first box inside it.
Color? groundOf(WidgetTester tester, Finder part) {
  return _decorationOf(tester, part).color;
}

/// The color of the border of the same box of which [groundOf] tells the
/// ground.
Color? borderOf(WidgetTester tester, Finder part) {
  return (_decorationOf(tester, part).border as Border?)?.top.color;
}

/// The shadows that the same box casts.
List<BoxShadow>? shadowsOf(WidgetTester tester, Finder part) {
  return _decorationOf(tester, part).boxShadow;
}

BoxDecoration _decorationOf(WidgetTester tester, Finder part) {
  final box = tester.widget<DecoratedBox>(
    find
        .descendant(
          of: part,
          matching: find.byType(DecoratedBox),
          matchRoot: true,
        )
        .first,
  );
  return box.decoration as BoxDecoration;
}
