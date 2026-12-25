import 'package:flutter/widgets.dart';

import 'capture_pixels.dart';

/// The first and the last column painted of a stretch of the screen, counted
/// from its left side.
typedef InkColumns = ({int first, int last});

/// Where the ink of each of [areas] is: the columns with any color other than
/// [ground]. Null for an area in which nothing is painted.
List<InkColumns?> inkColumns(
  ScreenPixels photo,
  List<Rect> areas, {
  required Color ground,
}) {
  final found = List<InkColumns?>.filled(areas.length, null);
  for (var x = 0; x < photo.width; x++) {
    final column = photo.column(x);
    for (final (index, area) in areas.indexed) {
      if (x < area.left || x >= area.right) {
        continue;
      }
      final rows = column.sublist(area.top.round(), area.bottom.round());
      if (rows.any((color) => color != ground)) {
        final at = x - area.left.round();
        found[index] = (first: found[index]?.first ?? at, last: at);
      }
    }
  }
  return found;
}
