import 'package:flutter/painting.dart';

/// How far a font goes above and below the row its letters stand on, at size 1,
/// as the engine reads it from the file.
typedef FontMeasures = ({double ascent, double descent});

// Large enough for what the engine rounds not to count.
const double _measuredSize = 1000;

/// Measures the font of [style], whatever its size and the height of its line.
///
/// Each system reads it a hair larger or smaller, and what falls in the middle
/// of two pixels would go up in one and down in another: they agree up to a
/// thousandth of the size.
FontMeasures fontMeasures(TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(
      text: '0',
      style: style.copyWith(fontSize: _measuredSize, height: kTextHeightNone),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final [line] = painter.computeLineMetrics();
  painter.dispose();
  return (
    ascent: line.ascent.round() / _measuredSize,
    descent: line.descent.round() / _measuredSize,
  );
}
