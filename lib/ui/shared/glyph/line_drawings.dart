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

/// The check, drawn by hand, of what was done on a day that is over.
LineDrawing doneDrawing() {
  final path = Path()
    ..moveTo(2.9, 8.7)
    ..relativeCubicTo(1.1, 0.8, 2.1, 2, 2.8, 3.4)
    ..relativeCubicTo(0.4, -1, 0.9, -2, 1.6, -3.1)
    ..relativeCubicTo(1.3, -2, 3.1, -3.9, 5.6, -5.6);
  return (box: 16, line: 1.6, paths: [path]);
}

/// The clock, drawn by hand, of what is still owed after its day.
LineDrawing lateDrawing() {
  final face = Path()
    ..moveTo(8.2, 2.3)
    ..relativeCubicTo(3.4, 0.1, 5.7, 2.6, 5.6, 5.9)
    ..relativeCubicTo(-0.1, 3.2, -2.7, 5.6, -5.9, 5.5)
    ..relativeCubicTo(-3.2, -0.1, -5.6, -2.7, -5.5, -5.9)
    ..relativeCubicTo(0.1, -3, 2.6, -5.5, 5.8, -5.5)
    ..close();
  final hands = Path()
    ..moveTo(8, 5.1)
    ..relativeCubicTo(0, 1.1, 0.1, 2.1, 0, 3.2)
    ..relativeCubicTo(0.8, 0.5, 1.5, 0.9, 2.3, 1.5);
  return (box: 16, line: 1.6, paths: [face, hands]);
}

/// The dash, drawn by hand, of what was skipped.
LineDrawing skippedDrawing() {
  final path = Path()
    ..moveTo(3.6, 8.4)
    ..relativeCubicTo(1.5, -0.3, 3, -0.5, 4.5, -0.4)
    ..relativeCubicTo(1.5, 0.1, 2.9, 0.2, 4.3, 0);
  return (box: 16, line: 1.6, paths: [path]);
}
