import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'capture_pixels.dart';
import 'compare_colors.dart';

/// What is on each side of a border, and its own color: colors, or what says of
/// one whether it is right.
typedef BorderColors = ({Object outside, Object border, Object inside});

/// Expects the border of [box] to be one pixel at its left side, in the row [y]
/// of a screen with [pixelRatio] physical pixels in each logical one, with no
/// color between those of [colors].
void expectCleanLeft(
  ScreenPixels pixels,
  Rect box, {
  required int y,
  required double pixelRatio,
  required BorderColors colors,
}) {
  final left = (box.left * pixelRatio).round();
  _expectPixels(
    [for (var x = left - 1; x <= left + 1; x++) pixels.at(x, y)],
    [colors.outside, colors.border, colors.inside],
    reason: 'left of $box',
  );
}

/// The same at the left and at the right of [box].
void expectCleanSides(
  ScreenPixels pixels,
  Rect box, {
  required int y,
  required double pixelRatio,
  required BorderColors colors,
}) {
  expectCleanLeft(pixels, box, y: y, pixelRatio: pixelRatio, colors: colors);
  final right = (box.right * pixelRatio).round();
  _expectPixels(
    [for (var x = right - 2; x <= right; x++) pixels.at(x, y)],
    [colors.inside, colors.border, colors.outside],
    reason: 'right of $box',
  );
}

/// Expects the border of [box] to be one clean pixel at its four sides, in the
/// middle of each one. Each channel of a color may be [slack] of its 255 away
/// above and below it.
void expectCleanBorder(
  ScreenPixels pixels,
  Rect box, {
  required double pixelRatio,
  required BorderColors colors,
  int slack = 0,
}) {
  final Offset(:dx, :dy) = box.center * pixelRatio;
  expectCleanSides(
    pixels,
    box,
    y: dy.round(),
    pixelRatio: pixelRatio,
    colors: colors,
  );
  _expectCleanEnds(
    pixels,
    box,
    x: dx.round(),
    pixelRatio: pixelRatio,
    colors: colors,
    slack: slack,
  );
}

/// Expects the border of [box] to be one pixel above and below it, in the column
/// [x].
void _expectCleanEnds(
  ScreenPixels pixels,
  Rect box, {
  required int x,
  required double pixelRatio,
  required BorderColors colors,
  int slack = 0,
}) {
  final top = (box.top * pixelRatio).round();
  final bottom = (box.bottom * pixelRatio).round();
  final (:outside, :border, :inside) = colors;
  _expectPixels(
    [for (var y = top - 1; y <= top + 1; y++) pixels.at(x, y)],
    [outside, border, inside],
    slack: slack,
    reason: 'top of $box',
  );
  _expectPixels(
    [for (var y = bottom - 2; y <= bottom; y++) pixels.at(x, y)],
    [inside, border, outside],
    slack: slack,
    reason: 'bottom of $box',
  );
}

void _expectPixels(
  List<Color> found,
  List<Object> expected, {
  required String reason,
  int slack = 0,
}) {
  expect(found, hasLength(expected.length), reason: reason);
  for (final (index, color) in found.indexed) {
    expect(color, switch (expected[index]) {
      final Color right => predicate<Color>(
        (color) => isCloseColor(color, right, slack),
        'is ${colorCode(right)}',
      ),
      final rule => rule,
    }, reason: '$reason, pixel $index');
  }
}
