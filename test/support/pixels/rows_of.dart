import 'dart:ui';

/// The rows of [column] that have exactly [color].
List<int> rowsOf(Color color, List<Color> column) {
  return [
    for (final (row, found) in column.indexed)
      if (found == color) row,
  ];
}
