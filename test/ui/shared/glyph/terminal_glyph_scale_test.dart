import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';

import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pump/pump_glyph.dart';

/// Where the ink of each glyph is, in physical pixels, by the scale of the
/// screen: 5 x 4 in the middle, 6 x 5 from the row 11, 7 x 5 on the left, all
/// rounded, and the check at the same parts of its box as at 1. The arrow is as
/// high above its line as below it.
const List<
  ({double pixelRatio, Rect expand, Rect expandBody, Rect check, Rect forward})
>
_inkAt = [
  (
    pixelRatio: 1.25,
    expand: Rect.fromLTWH(2, 10, 6, 5),
    expandBody: Rect.fromLTWH(1, 14, 8, 6),
    check: Rect.fromLTWH(0, 3, 12, 13),
    forward: Rect.fromLTWH(0, 9, 9, 7),
  ),
  (
    pixelRatio: 1.5,
    expand: Rect.fromLTWH(2, 12, 8, 6),
    expandBody: Rect.fromLTWH(2, 17, 9, 8),
    check: Rect.fromLTWH(0, 4, 15, 15),
    forward: Rect.fromLTWH(0, 12, 11, 7),
  ),
  (
    pixelRatio: 1.75,
    expand: Rect.fromLTWH(2, 14, 9, 7),
    expandBody: Rect.fromLTWH(2, 19, 11, 9),
    check: Rect.fromLTWH(1, 5, 16, 18),
    forward: Rect.fromLTWH(0, 13, 12, 9),
  ),
  (
    pixelRatio: 2,
    expand: Rect.fromLTWH(2, 16, 10, 8),
    expandBody: Rect.fromLTWH(3, 22, 12, 10),
    check: Rect.fromLTWH(1, 5, 18, 20),
    forward: Rect.fromLTWH(0, 15, 14, 10),
  ),
];

void main() {
  for (final (:pixelRatio, :expand, :expandBody, :check, :forward) in _inkAt) {
    for (final (shape, expected) in [
      (TerminalGlyphShape.expand, expand),
      (TerminalGlyphShape.expandBody, expandBody),
      (TerminalGlyphShape.check, check),
      (TerminalGlyphShape.forward, forward),
    ]) {
      testWidgets('${shape.name} fills whole pixels inside its box at '
          '$pixelRatio', (tester) async {
        await pumpGlyph(tester, shape, pixelRatio: pixelRatio);

        final box = tester.getRect(shownGlyph);
        expectWholePixels([box], pixelRatio);
        final room = Offset.zero & box.size * pixelRatio;
        final ink = await glyphInk(tester);
        expect(room.expandToInclude(boundsOf(ink)), rectMoreOrLessEquals(room));
        // Beyond a round end the engine may leave a trace that no one sees.
        ink.removeWhere((_, part) => part <= 1 / 255);
        expect(boundsOf(ink), expected);
      });
    }

    for (final (shape, room) in [
      (TerminalGlyphShape.expand, expand),
      (TerminalGlyphShape.expandBody, expandBody),
    ]) {
      testWidgets('the two sides of ${shape.name} are the same at '
          '$pixelRatio', (tester) async {
        await pumpGlyph(tester, shape, pixelRatio: pixelRatio);

        final ink = await glyphInk(tester);
        // A side that ends inside a pixel is paler than the other one.
        final lastX = (room.left + room.right).toInt() - 1;
        for (final MapEntry(key: (x, y), value: part) in ink.entries) {
          expect(
            ink[(lastX - x, y)] ?? 0,
            moreOrLessEquals(part, epsilon: 0.02),
            reason: 'mirror of ($x, $y)',
          );
        }
      });
    }
  }
}
