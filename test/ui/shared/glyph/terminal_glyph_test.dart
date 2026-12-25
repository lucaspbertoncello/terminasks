import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/glyph/glyph_painter.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';

import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/pump_themed.dart';

const Color _ground = Color(0xFF000000);
const Color _white = Color(0xFFFFFFFF);

/// Where the ink of each glyph is, in physical pixels, by the scale of the
/// screen: 5 x 4 in the middle and 8 x 10 on the left, both rounded.
const List<({double pixelRatio, Rect expand, Rect check})> _inkAt = [
  (
    pixelRatio: 1.25,
    expand: Rect.fromLTWH(2, 10, 6, 5),
    check: Rect.fromLTWH(0, 5, 10, 13),
  ),
  (
    pixelRatio: 1.5,
    expand: Rect.fromLTWH(2, 12, 8, 6),
    check: Rect.fromLTWH(0, 5, 12, 15),
  ),
  (
    pixelRatio: 1.75,
    expand: Rect.fromLTWH(2, 14, 9, 7),
    check: Rect.fromLTWH(0, 7, 14, 18),
  ),
  (
    pixelRatio: 2,
    expand: Rect.fromLTWH(2, 16, 10, 8),
    check: Rect.fromLTWH(0, 8, 16, 20),
  ),
];

final Finder _glyph = find.byType(TerminalGlyph);

void main() {
  testWidgets('expand is a full triangle of 5 x 4 that points down', (
    tester,
  ) async {
    await _pump(tester, TerminalGlyphShape.expand);

    // Today it has 7.16 px, of another font.
    expect(tester.getSize(_glyph), const Size(7, 20));
    final ink = await _inkOf(tester);
    expect(_bounds(ink), const Rect.fromLTWH(1, 8, 5, 4));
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

  testWidgets('check is a line of 1.2 px in 8 x 10, on the left', (
    tester,
  ) async {
    await _pump(tester, TerminalGlyphShape.check);

    // Today it has 9.73 x 17.55, of another font.
    expect(tester.getSize(_glyph), const Size(10, 18));
    final ink = await _inkOf(tester);
    expect(_bounds(ink), const Rect.fromLTWH(0, 4, 8, 10));
    // Its three ends: the short arm, the bottom and the long arm.
    expect(ink.keys, containsAll(const [(0, 9), (2, 13), (7, 4)]));
    // Nothing between the arms, nor under them.
    expect(ink.keys, isNot(contains((2, 8))));
    expect(ink.keys, isNot(contains((7, 13))));
    // The two arms have some 14 px of length: this is how thick they are.
    final area = ink.values.fold<double>(0, (sum, part) => sum + part);
    expect(area, inInclusiveRange(14, 19));
  });

  for (final (:pixelRatio, :expand, :check) in _inkAt) {
    for (final (shape, expected) in [
      (TerminalGlyphShape.expand, expand),
      (TerminalGlyphShape.check, check),
    ]) {
      testWidgets('${shape.name} fills whole pixels inside its box at '
          '$pixelRatio', (tester) async {
        await _pump(tester, shape, pixelRatio: pixelRatio);

        final box = tester.getRect(_glyph);
        expectWholePixels([box], pixelRatio);
        final room = Offset.zero & box.size * pixelRatio;
        final ink = await _inkOf(tester);
        expect(room.expandToInclude(_bounds(ink)), rectMoreOrLessEquals(room));
        // Beyond a round end the engine may leave a trace that no one sees.
        ink.removeWhere((_, part) => part <= 1 / 255);
        expect(_bounds(ink), expected);
      });
    }

    testWidgets('the two sides of expand are the same at $pixelRatio', (
      tester,
    ) async {
      await _pump(tester, TerminalGlyphShape.expand, pixelRatio: pixelRatio);

      final ink = await _inkOf(tester);
      // A side that ends inside a pixel is paler than the other one.
      final lastX = (expand.left + expand.right).toInt() - 1;
      for (final MapEntry(key: (x, y), value: part) in ink.entries) {
        expect(
          ink[(lastX - x, y)] ?? 0,
          moreOrLessEquals(part, epsilon: 0.02),
          reason: 'mirror of ($x, $y)',
        );
      }
    });
  }

  testWidgets('another color or another shape draws it again', (tester) async {
    await _pump(tester, TerminalGlyphShape.expand);
    expect((await capturePixels(tester)).column(3), contains(_white));

    const green = Color(0xFF00FF00);
    await _pump(tester, TerminalGlyphShape.expand, color: green);
    final pixels = await capturePixels(tester);
    expect(pixels.column(3), contains(green));
    expect(pixels.column(3), isNot(contains(_white)));

    final triangle = await _inkOf(tester);
    await _pump(tester, TerminalGlyphShape.check, color: green);
    expect((await _inkOf(tester)).keys, isNot(triangle.keys));
  });
}

/// Shows [shape] in the corner of a black screen, with room around it.
Future<void> _pump(
  WidgetTester tester,
  TerminalGlyphShape shape, {
  Color color = _white,
  double pixelRatio = 1,
}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: RepaintBoundary(
        key: capturedKey,
        child: ColoredBox(
          color: _ground,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Align(
              alignment: Alignment.topLeft,
              child: TerminalGlyph(shape, color: color),
            ),
          ),
        ),
      ),
    ),
    pixelRatio: pixelRatio,
  );
}

/// The physical pixels that have ink, and how much of each one it covers.
Future<Map<(int, int), double>> _inkOf(WidgetTester tester) async {
  final pixels = await capturePixels(tester);
  return {
    for (var x = 0; x < pixels.width; x++)
      for (final (y, color) in pixels.column(x).indexed)
        if (color.g > 0) (x, y): color.g,
  };
}

/// The smallest rectangle around every pixel of [ink].
Rect _bounds(Map<(int, int), double> ink) {
  return ink.keys
      .map((at) => Rect.fromLTWH(at.$1.toDouble(), at.$2.toDouble(), 1, 1))
      .reduce((all, pixel) => all.expandToInclude(pixel));
}
