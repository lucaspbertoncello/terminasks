import 'package:flutter/widgets.dart';

/// A drawing made of lines with round ends, as the icons of today's app: the
/// side of its box, how thick the lines are in that box and where they go.
///
/// Each path is painted by itself: where two of them cross, the edges of the
/// lines are smoothed the same way at both sides.
typedef LineDrawing = ({double box, double line, List<Path> paths});

/// The cross of what closes.
///
/// Today's icon says no thickness: it is that of the other icons, 1.6 px, in
/// the 16 px where it is drawn.
LineDrawing crossDrawing() {
  return (
    box: 24,
    line: 2.4,
    paths: [
      Path()
        ..moveTo(6.5, 6.5)
        ..lineTo(17.5, 17.5),
      Path()
        ..moveTo(17.5, 6.5)
        ..lineTo(6.5, 17.5),
    ],
  );
}

/// The arrow that turns, of what repeats itself.
LineDrawing loopDrawing() {
  final path = Path()
    ..moveTo(12.7, 7.3)
    ..relativeCubicTo(-0.3, -2.6, -2.5, -4.5, -5.1, -4.4)
    ..cubicTo(4.9, 3, 2.9, 5.3, 3, 8)
    ..relativeCubicTo(0.1, 2.8, 2.4, 4.9, 5.1, 4.8)
    ..relativeCubicTo(1.7, 0, 3.2, -0.9, 4.1, -2.3)
    // The head of the arrow.
    ..moveTo(13.3, 3.5)
    ..relativeLineTo(-0.5, 3.8)
    ..relativeLineTo(-3.6, -0.7);
  return (box: 16, line: 1.6, paths: [path]);
}
