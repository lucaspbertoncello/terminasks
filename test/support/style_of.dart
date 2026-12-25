import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// The style with which [text] is painted, after everything around it had its
/// say.
TextStyle? styleOf(WidgetTester tester, String text) {
  return tester.renderObject<RenderParagraph>(find.text(text)).text.style;
}
