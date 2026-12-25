import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'written_text.dart';

/// Each stretch of the text of [part], with its color and its weight.
List<(String, Color?, FontWeight?)> writtenPieces(
  WidgetTester tester,
  Finder part,
) {
  return [
    for (final run in writtenRuns(tester.element(part)))
      (run.text, run.style.color, run.style.fontWeight),
  ];
}
