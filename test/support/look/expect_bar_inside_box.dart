import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../pixels/capture_pixels.dart';
import '../pixels/compare_colors.dart';
import 'look_part.dart';

/// Expects the scrollbar [bar] to stand 11 px wide inside the border of [box],
/// with the colors of [probes], those of today's app, in [tone].
///
/// `lookDifferences` leaves the bar out: today's was measured with the border
/// of the box, and ours stays inside it.
Future<void> expectBarInsideBox(
  WidgetTester tester, {
  required Finder box,
  required Finder bar,
  required List<LookProbe> probes,
  required Tone tone,
}) async {
  final outer = tester.getRect(box);
  expect(
    tester.getRect(bar),
    Rect.fromLTRB(
      outer.right - 12,
      outer.top + 1,
      outer.right - 1,
      outer.bottom - 1,
    ),
  );
  final photo = await capturePixels(tester);
  for (final (:side, :at, :dark, :light) in probes) {
    final color = photo.at(at.dx.round(), at.dy.round());
    expect(
      isCloseColor(color, (tone == Tone.dark ? dark : light)!, 3),
      isTrue,
      reason: '$side at $at is ${colorCode(color)}',
    );
  }
}
