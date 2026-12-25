import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';

import '../pixels/capture_pixels.dart';
import 'pump_themed.dart';

/// The color in which [pumpGlyph] draws when it is not told another one.
const Color glyphWhite = Color(0xFFFFFFFF);

/// The physical pixels that have ink, and how much of each one it covers.
typedef GlyphInk = Map<(int, int), double>;

/// The glyph on the screen.
final Finder shownGlyph = find.byType(TerminalGlyph);

/// Shows [shape] in the corner of a black screen, with room around it.
Future<void> pumpGlyph(
  WidgetTester tester,
  TerminalGlyphShape shape, {
  Color? color = glyphWhite,
  Color around = glyphWhite,
  double pixelRatio = 1,
}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: RepaintBoundary(
        key: capturedKey,
        child: ColoredBox(
          color: const Color(0xFF000000),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Align(
              alignment: Alignment.topLeft,
              child: DefaultTextStyle(
                style: TextStyle(color: around),
                child: TerminalGlyph(shape, color: color),
              ),
            ),
          ),
        ),
      ),
    ),
    pixelRatio: pixelRatio,
  );
}

/// The ink of what [pumpGlyph] shows.
Future<GlyphInk> glyphInk(WidgetTester tester) async {
  final pixels = await capturePixels(tester);
  return {
    for (var x = 0; x < pixels.width; x++)
      for (final (y, color) in pixels.column(x).indexed)
        if (color.g > 0) (x, y): color.g,
  };
}

/// The smallest rectangle around every pixel of [ink].
Rect boundsOf(GlyphInk ink) {
  return ink.keys
      .map((at) => Rect.fromLTWH(at.$1.toDouble(), at.$2.toDouble(), 1, 1))
      .reduce((all, pixel) => all.expandToInclude(pixel));
}
