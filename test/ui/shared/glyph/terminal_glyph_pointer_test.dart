import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';

import '../../../support/pump/pump_glyph.dart';

/// The ink of the columns from [first] to [last] of [ink].
double _inkFrom(GlyphInk ink, int first, int last) {
  return ink.entries
      .where((pixel) => pixel.key.$1 >= first && pixel.key.$1 <= last)
      .fold(0, (sum, pixel) => sum + pixel.value);
}

void main() {
  // Their tips go 2.33 px past the middle of a box of 16, as in the photo of
  // today's app: from 5.67 to 9.67, and from 6.33 to 10.33.
  for (final (shape, bounds) in const [
    (TerminalGlyphShape.previous, Rect.fromLTWH(5, 4, 5, 8)),
    (TerminalGlyphShape.next, Rect.fromLTWH(6, 4, 5, 8)),
  ]) {
    testWidgets('${shape.name} is a full triangle of 4 x 8', (tester) async {
      await pumpGlyph(tester, shape);

      expect(tester.getSize(shownGlyph), const Size.square(16));
      final ink = await glyphInk(tester);
      expect(boundsOf(ink), bounds);
      // Half of the 4 x 8 that are around it.
      expect(_inkFrom(ink, 0, 15), closeTo(16, 0.5));
      // It is full.
      expect(ink[(shape == TerminalGlyphShape.next ? 7 : 8, 7)], 1);
    });
  }

  testWidgets('previous points to the left, and next is its mirror', (
    tester,
  ) async {
    await pumpGlyph(tester, TerminalGlyphShape.previous);
    final previous = await glyphInk(tester);
    await pumpGlyph(tester, TerminalGlyphShape.next);
    final next = await glyphInk(tester);

    // The base, with most of the ink, is opposite to where it points.
    expect(_inkFrom(previous, 8, 15), greaterThan(_inkFrom(previous, 0, 7)));
    expect(_inkFrom(next, 0, 7), greaterThan(_inkFrom(next, 8, 15)));
    expect(next, hasLength(previous.length));
    for (final MapEntry(key: (x, y), value: part) in previous.entries) {
      expect(next[(15 - x, y)], closeTo(part, 0.02), reason: '($x, $y)');
    }
  });
}
