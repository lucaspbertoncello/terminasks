import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/heatmap/measured_heatmap.dart';
import '../../../support/heatmap/shown_heatmap.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/pump_heatmap_map.dart';

// A Wednesday, with a day of the same month on each side of it.
final Day _open = Day(2026, 5, 13);

void main() {
  for (final (pixelRatio, side, over) in [(1.0, 5, 3), (1.25, 6, 4)]) {
    testWidgets('the brackets have one line of one pixel at $pixelRatio, over '
        'what is around', (tester) async {
      Future<ScreenPixels> photoOf(Day openDay) async {
        await pumpHeatmapMap(
          tester,
          measuredHeatmap(openDay: openDay),
          width: 1246,
          pixelRatio: pixelRatio,
        );
        return capturePixels(tester);
      }

      // The same month, with the brackets away from there.
      final without = await photoOf(Day(2026, 5, 27));
      final photo = await photoOf(_open);

      final cell = physicalCellOf(tester, _open, pixelRatio: pixelRatio);
      final (:left, :top, :right, :bottom) = cell;
      final (first, last) = (left - side, right + side - 1);
      final (high, low) = (top - over, bottom + over - 1);
      for (var y = high - 2; y <= low + 2; y++) {
        for (var x = first - 2; x <= last + 2; x++) {
          final isBeside = x >= first && x <= last && (x < left || x >= right);
          final isTall = y >= high && y <= low;
          final isLine =
              isBeside &&
              isTall &&
              (x == first || x == last || y == high || y == low);
          expect(
            photo.at(x, y),
            isLine ? clayPalette(Tone.dark).fg : without.at(x, y),
            reason: '($x, $y) around $cell',
          );
        }
      }
    });
  }
}
