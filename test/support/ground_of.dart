import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The color painted behind [part]: that of the first box inside it.
Color? groundOf(WidgetTester tester, Finder part) {
  final box = tester.widget<DecoratedBox>(
    find.descendant(of: part, matching: find.byType(DecoratedBox)).first,
  );
  return (box.decoration as BoxDecoration).color;
}
