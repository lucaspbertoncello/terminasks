import 'package:flutter/rendering.dart';

/// Runs [paint] with all that it paints on [canvas] at [scale], from 0 to 1,
/// around the middle of [cell].
void paintScaled(
  Canvas canvas, {
  required Rect cell,
  required double scale,
  required VoidCallback paint,
}) {
  if (scale == 1) {
    paint();
    return;
  }
  final Offset(:dx, :dy) = cell.center;
  canvas
    ..save()
    ..translate(dx, dy)
    ..scale(scale)
    ..translate(-dx, -dy);
  paint();
  canvas.restore();
}
