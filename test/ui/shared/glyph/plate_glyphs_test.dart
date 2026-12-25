import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';

import '../../../support/pump/pump_glyph.dart';

/// Points of each drawing of a past day, in the pixels of its box of 15: the
/// ones that the line covers and the ones that it leaves alone.
const Map<TerminalGlyphShape, ({List<(int, int)> ink, List<(int, int)> empty})>
_drawings = {
  TerminalGlyphShape.doneMark: (
    ink: [(3, 8), (5, 11), (8, 7), (11, 4)],
    empty: [(3, 4), (7, 12), (12, 9)],
  ),
  TerminalGlyphShape.lateClock: (
    ink: [(7, 2), (13, 7), (7, 12), (2, 7), (7, 6), (8, 8)],
    empty: [(4, 7), (10, 6), (1, 1)],
  ),
  TerminalGlyphShape.skippedDash: (
    ink: [(4, 7), (7, 7), (11, 7)],
    empty: [(7, 4), (7, 10), (1, 7), (13, 7)],
  ),
};

void main() {
  for (final MapEntry(key: shape, value: (:ink, :empty)) in _drawings.entries) {
    testWidgets('${shape.name} is drawn in a box of 15 x 15', (tester) async {
      await pumpGlyph(tester, shape);

      expect(tester.getSize(shownGlyph), const Size(15, 15));
      final found = await glyphInk(tester);
      for (final at in ink) {
        expect(found[at] ?? 0, greaterThan(0.3), reason: 'ink at $at');
      }
      for (final at in empty) {
        expect(found[at] ?? 0, lessThan(0.05), reason: 'empty at $at');
      }
    });
  }
}
