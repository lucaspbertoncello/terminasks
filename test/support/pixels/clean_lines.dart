import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'capture_pixels.dart';
import 'compare_colors.dart';

/// What is on each side of a border, and its own color.
typedef BorderColors = ({Color outside, Color border, Color inside});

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

/// The same above and below [box], in the column [x]. Each channel of a color
/// may be [slack] of its 255 away.
void expectCleanEnds(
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
  List<Color> expected, {
  required String reason,
  int slack = 0,
}) {
  expect(found, hasLength(expected.length), reason: reason);
  for (final (index, color) in found.indexed) {
    expect(
      isCloseColor(color, expected[index], slack),
      isTrue,
      reason: '$reason: ${colorCode(color)}, not ${colorCode(expected[index])}',
    );
  }
}
