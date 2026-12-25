import 'package:flutter_test/flutter_test.dart';

/// Expects the screen reader to find nothing on the screen to act on.
void expectNothingForScreenReader() {
  expect(
    find.semantics.byPredicate((node) => node.getSemanticsData().actions != 0),
    findsNothing,
  );
}
