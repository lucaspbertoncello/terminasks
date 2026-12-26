import 'dart:ui';

import 'capture_pixels.dart';
import 'compare_colors.dart';

/// Whether some pixel 1 px around [at] has about the color [color].
bool isAround(ScreenPixels photo, Offset at, Color color) {
  return [
    for (var x = -1; x <= 1; x++)
      for (var y = -1; y <= 1; y++)
        photo.at(at.dx.round() + x, at.dy.round() + y),
  ].any((found) => isCloseColor(found, color, 3));
}
