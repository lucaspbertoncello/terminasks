import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';

import '../../../support/pump/pump_glyph.dart';

void main() {
  testWidgets('folder is the drawing of today, in a box of 16 x 16', (
    tester,
  ) async {
    await pumpGlyph(tester, TerminalGlyphShape.folder);

    expect(tester.getSize(shownGlyph), const Size(16, 16));
    final ink = await glyphInk(tester);
    final seen = {...ink}..removeWhere((_, part) => part < 0.1);
    expect(boundsOf(seen), const Rect.fromLTWH(1, 2, 14, 12));
    // The sides, the foot, the top and the tab above its left half.
    for (final at in const [(2, 8), (13, 9), (8, 12), (10, 4), (4, 3)]) {
      expect(ink[at], greaterThan(0.85), reason: '$at');
    }
    for (final at in const [(8, 9), (11, 2), (5, 6)]) {
      expect(ink[at] ?? 0, lessThan(0.05), reason: '$at');
    }
  });

  testWidgets('note is the sheet of today with its corner folded', (
    tester,
  ) async {
    await pumpGlyph(tester, TerminalGlyphShape.note);

    expect(tester.getSize(shownGlyph), const Size(16, 16));
    final ink = await glyphInk(tester);
    final seen = {...ink}..removeWhere((_, part) => part < 0.1);
    expect(boundsOf(seen), const Rect.fromLTWH(2, 1, 11, 14));
    // The sides, the top, the foot, the fold and the two lines of the text.
    for (final at in const [
      (3, 8),
      (6, 2),
      (8, 13),
      (9, 3),
      (10, 5),
      (7, 8),
      (7, 10),
    ]) {
      expect(ink[at], greaterThan(0.85), reason: '$at');
    }
    // Outside the folded corner, and between the lines of the text.
    for (final at in const [(12, 2), (6, 5), (10, 10), (7, 12)]) {
      expect(ink[at] ?? 0, lessThan(0.05), reason: '$at');
    }
  });
}
