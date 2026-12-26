import 'dart:math';

import 'package:flutter/painting.dart';

/// A stretch of a text on one line of the screen: the number of the line, from
/// 0, and from where to where it goes in it.
typedef LineStretch = ({int row, double left, double right});

/// The lines in which [boxes] are, as the engine gives them for a stretch of a
/// text, on lines as high as [line] and in a room of [width].
Iterable<LineStretch> lineStretches(
  List<TextBox> boxes, {
  required double line,
  required double width,
}) {
  final sides = <int, ({double left, double right})>{};
  for (final box in boxes) {
    final row = (box.top + box.bottom) ~/ 2 ~/ line;
    final before = sides[row];
    // The spaces where a line breaks may go beyond the room.
    final right = min(box.right, width);
    sides[row] = (
      left: min(before?.left ?? box.left, box.left),
      right: max(before?.right ?? right, right),
    );
  }
  return [
    for (final MapEntry(key: row, value: (:left, :right)) in sides.entries)
      if (right > left) (row: row, left: left, right: right),
  ];
}
