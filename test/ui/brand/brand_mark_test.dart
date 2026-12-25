import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/brand/brand_mark.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/pixels/capture_pixels.dart';
import '../../support/pump/pump_themed.dart';

/// The top left corner of each cell of the `t`, in the frame of the drawing.
const List<Offset> _cells = [
  Offset(10, 0),
  Offset(10, 10),
  Offset(0, 20),
  Offset(10, 20),
  Offset(20, 20),
  Offset(30, 20),
  Offset(10, 30),
  Offset(10, 40),
  Offset(10, 50),
  Offset(40, 50),
  Offset(20, 60),
  Offset(30, 60),
];

void main() {
  for (final tone in Tone.values) {
    testWidgets('it is twelve cells and a cursor, in ${tone.code}', (
      tester,
    ) async {
      final colors = clayPalette(tone);
      await _pumpMark(tester, tone: tone);

      final drawing = paints..scale(x: 20 / 68);
      for (final cell in _cells) {
        drawing.rrect(
          rrect: RRect.fromRectAndRadius(
            cell & const Size(8, 8),
            const Radius.circular(1),
          ),
          color: colors.accent,
        );
      }
      drawing.rrect(
        rrect: RRect.fromLTRBR(58, 0, 78, 68, const Radius.circular(1)),
        color: colors.fg,
      );
      expect(find.byType(BrandMark), drawing);
      expect(
        find.byType(BrandMark),
        paintsExactlyCountTimes(#drawRRect, _cells.length + 1),
      );
    });
  }

  testWidgets('a new tone draws it again', (tester) async {
    for (final tone in Tone.values) {
      final colors = clayPalette(tone);
      await _pumpMark(tester, tone: tone);

      // What is on the screen, and not what a new drawing would be.
      final pixels = await capturePixels(tester);
      expect(pixels.column(4), contains(colors.accent), reason: tone.code);
      expect(pixels.column(20).toSet(), {colors.fg}, reason: tone.code);
    }
  });

  testWidgets('its frame is 23 x 20, in whole pixels of the screen', (
    tester,
  ) async {
    await _pumpMark(tester);
    expect(tester.getSize(find.byType(BrandMark)), const Size(23, 20));

    await _pumpMark(tester, pixelRatio: 1.25);
    final size = tester.getSize(find.byType(BrandMark)) * 1.25;
    expect(size.width, moreOrLessEquals(29));
    expect(size.height, moreOrLessEquals(25));
  });
}

Future<void> _pumpMark(
  WidgetTester tester, {
  Tone tone = Tone.dark,
  double pixelRatio = 1,
}) {
  return pumpThemed(
    tester,
    const Center(
      child: RepaintBoundary(key: capturedKey, child: BrandMark()),
    ),
    tone: tone,
    pixelRatio: pixelRatio,
  );
}
