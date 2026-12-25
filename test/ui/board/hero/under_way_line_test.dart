import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/hero/under_way_line.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/pump_themed.dart';

final _colors = clayPalette(Tone.dark);

void main() {
  for (final pixelRatio in [1.0, 2.0]) {
    testWidgets('the corner has its two sides and no other ink, at '
        '$pixelRatio', (tester) async {
      await pumpThemed(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: capturedKey,
            child: ColoredBox(color: _colors.bg, child: const UnderWayLine(0)),
          ),
        ),
        pixelRatio: pixelRatio,
      );
      final pixels = await capturePixels(tester);
      final scale = pixelRatio.toInt();
      // 12 x 9, at 3 px from the left and 2 from the top.
      final (left, top) = (3 * scale, 2 * scale);
      final (width, height) = (12 * scale, 9 * scale);

      for (var x = 0; x < width; x++) {
        final column = pixels.column(left + x);
        for (var y = 0; y < height; y++) {
          // A line of 1 px takes one physical pixel for each of the scale.
          final isSide = x < scale || y >= height - scale;
          expect(
            column[top + y],
            isSide ? _colors.fg3 : _colors.bg,
            reason: '($x, $y)',
          );
        }
      }
    });

    testWidgets('the text is 8 px from the corner, at $pixelRatio', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        const Align(alignment: Alignment.topLeft, child: UnderWayLine(0)),
        pixelRatio: pixelRatio,
      );
      // The box of the corner: the first of its two, one for each side.
      final corner = find
          .descendant(
            of: find.byType(UnderWayLine),
            matching: find.byType(DecoratedBox),
          )
          .first;

      final text = tester.getRect(find.text('0 em progresso'));

      expect(text.left - tester.getRect(corner).right, 8);
    });
  }
}
