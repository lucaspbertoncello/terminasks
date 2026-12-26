import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';

import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/pump_glyph.dart';

const Color _green = Color(0xFF00FF00);

void main() {
  testWidgets('expand is a full triangle of 5 x 4 that points down', (
    tester,
  ) async {
    await pumpGlyph(tester, TerminalGlyphShape.expand);

    // Today it has 7.16 px, of another font.
    expect(tester.getSize(shownGlyph), const Size(7, 20));
    final ink = await glyphInk(tester);
    expect(boundsOf(ink), const Rect.fromLTWH(1, 8, 5, 4));
    expect(ink.keys, containsAll(const [(1, 8), (5, 8), (3, 11)]));
    // It is full: the middle has no hole.
    expect([
      for (final x in [2, 3, 4]) ink[(x, 8)],
    ], everyElement(1));
    expect(ink[(3, 9)], 1);
    // It gets narrower on the way down.
    expect(ink.keys, isNot(contains((1, 11))));
    expect(ink.keys, isNot(contains((5, 11))));
  });

  testWidgets('expandBody is the one of 6 x 5 of the text of the app, whose '
      'letter stands low in its line', (tester) async {
    await pumpGlyph(tester, TerminalGlyphShape.expandBody);

    // Today it has 8.26 px, of another font.
    expect(tester.getSize(shownGlyph), const Size(8, 24));
    final ink = await glyphInk(tester);
    // The middle of the line would have it from 9.5.
    expect(boundsOf(ink), const Rect.fromLTWH(1, 11, 6, 5));
    expect([
      for (final x in [2, 3, 4, 5]) ink[(x, 11)],
    ], everyElement(1));
    expect(ink.keys, isNot(contains((1, 15))));
    expect(ink.keys, isNot(contains((6, 15))));
  });

  testWidgets('check is a line of 1.3 px, as in the photo of today', (
    tester,
  ) async {
    await pumpGlyph(tester, TerminalGlyphShape.check);

    // Today it has 9.73 x 17.55, of another font.
    expect(tester.getSize(shownGlyph), const Size(10, 18));
    final ink = await glyphInk(tester);
    // No ink in the first three rows nor in the last five.
    expect(boundsOf(ink), const Rect.fromLTWH(0, 3, 10, 10));
    // Its three ends: the short arm, the bottom and the long arm.
    for (final end in const [(1, 9), (3, 12), (8, 3)]) {
      expect(ink[end], greaterThan(0.3), reason: '$end');
    }
    // Nothing between the arms, nor under them.
    expect(ink.keys, isNot(contains((3, 8))));
    expect(ink.keys, isNot(contains((8, 12))));
    // The two arms have some 14 px of length: this is how thick they are.
    final area = ink.values.fold<double>(0, (sum, part) => sum + part);
    expect(area, inInclusiveRange(17, 21));
  });

  testWidgets('forward is an arrow of 7 x 5 with a line of 1 px', (
    tester,
  ) async {
    await pumpGlyph(tester, TerminalGlyphShape.forward);

    // Today it has 7.16 px, of another font.
    expect(tester.getSize(shownGlyph), const Size(7, 20));
    final ink = await glyphInk(tester);
    expect(boundsOf(ink), const Rect.fromLTWH(0, 8, 7, 5));
    // The line, whole, in the middle row.
    expect([for (var x = 0; x < 7; x++) ink[(x, 10)]], everyElement(1));
    // The head: two short arms, each one some 1.4 px wide in every row, which
    // open to the left and are the same above and below.
    for (final (row, mirror, center) in [(8, 12, 4.0), (9, 11, 5.0)]) {
      final above = _rowOf(ink, row);
      expect(above.width, closeTo(1.41, 0.05), reason: 'row $row');
      expect(above.center, closeTo(center, 0.1), reason: 'row $row');
      expect(_rowOf(ink, mirror).width, closeTo(above.width, 0.02));
      expect(_rowOf(ink, mirror).center, closeTo(above.center, 0.02));
    }
  });

  testWidgets('close is a cross of two lines in a box of 16 x 16', (
    tester,
  ) async {
    await pumpGlyph(tester, TerminalGlyphShape.close);

    expect(tester.getSize(shownGlyph), const Size(16, 16));
    final ink = await glyphInk(tester);
    // The lines go from 4.33 to 11.67, and their ends are round.
    expect(boundsOf(ink), const Rect.fromLTWH(3, 3, 10, 10));
    // The same to the left and to the right, above and below, but for how the
    // edge of each pixel is smoothed.
    for (final MapEntry(key: (x, y), value: part) in ink.entries) {
      expect(ink[(15 - x, y)], closeTo(part, 0.1), reason: 'x of $x,$y');
      expect(ink[(x, 15 - y)], closeTo(part, 0.1), reason: 'y of $x,$y');
    }
    // Nothing between the arms.
    expect(ink.keys, isNot(contains((8, 4))));
    expect(ink.keys, isNot(contains((4, 8))));
    expect(ink[(7, 7)], greaterThan(0.9));
  });

  testWidgets('loop is the arrow that turns of today, in a box of 14 x 14', (
    tester,
  ) async {
    await pumpGlyph(tester, TerminalGlyphShape.loop);

    expect(tester.getSize(shownGlyph), const Size(14, 14));
    final ink = await glyphInk(tester);
    // Its left side goes a hair into another pixel.
    final seen = {...ink}..removeWhere((_, part) => part < 0.1);
    expect(boundsOf(seen), const Rect.fromLTWH(2, 1, 11, 11));
    // As in the photo: full in the middle of the line and in the head of the
    // arrow, empty in the middle and where the turn stays open.
    for (final at in const [
      (7, 2),
      (2, 6),
      (3, 9),
      (4, 10),
      (10, 4),
      (11, 4),
    ]) {
      expect(ink[at], greaterThan(0.85), reason: '$at');
    }
    for (final at in const [(6, 6), (6, 8), (10, 7), (12, 9)]) {
      expect(ink[at] ?? 0, lessThan(0.05), reason: '$at');
    }
    // All of its ink in the photo, which tells how thick the line is.
    final area = ink.values.fold<double>(0, (sum, part) => sum + part);
    expect(area, closeTo(43.4, 1.5));
  });

  testWidgets('without a color of its own, it takes the one of the text '
      'around it', (tester) async {
    await pumpGlyph(
      tester,
      TerminalGlyphShape.forward,
      color: null,
      around: _green,
    );

    expect((await capturePixels(tester)).at(3, 10), _green);
  });

  testWidgets('another color or another shape draws it again', (tester) async {
    await pumpGlyph(tester, TerminalGlyphShape.expand);
    expect((await capturePixels(tester)).column(3), contains(glyphWhite));

    await pumpGlyph(tester, TerminalGlyphShape.expand, color: _green);
    final pixels = await capturePixels(tester);
    expect(pixels.column(3), contains(_green));
    expect(pixels.column(3), isNot(contains(glyphWhite)));

    final triangle = await glyphInk(tester);
    await pumpGlyph(tester, TerminalGlyphShape.check, color: _green);
    expect((await glyphInk(tester)).keys, isNot(triangle.keys));
  });
}

/// How wide the ink of a row is, and where its middle is.
({double width, double center}) _rowOf(GlyphInk ink, int row) {
  var (width, moment) = (0.0, 0.0);
  for (final MapEntry(key: (x, y), value: part) in ink.entries) {
    if (y == row) {
      width += part;
      moment += part * (x + 0.5);
    }
  }
  return (width: width, center: moment / width);
}
