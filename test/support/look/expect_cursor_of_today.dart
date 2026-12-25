import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../cursor/drawn_cursor.dart';
import '../pixels/capture_pixels.dart';
import 'today_look.dart';

/// Expects the cursor of the board to be where it is in [look], within 1 px,
/// and to have the colors of today's app in [tone].
///
/// `lookDifferences` does not see it: the cursor is painted in a box as large
/// as the board.
Future<void> expectCursorOfToday(
  WidgetTester tester,
  TodayLook look, {
  required Tone tone,
}) async {
  final part = look.parts['cursor']!;
  final photo = await capturePixels(tester);
  for (final (:side, :at, :dark, :light) in part.probes) {
    expect(
      photo.at(at.dx.toInt(), at.dy.toInt()),
      tone == Tone.dark ? dark : light,
      reason: '$side at $at',
    );
  }
  final border = drawnCursor(tester)!.border;
  expect(border, rectMoreOrLessEquals(part.rect, epsilon: 1));
}
