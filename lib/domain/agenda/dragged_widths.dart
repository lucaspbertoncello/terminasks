import 'dart:math';

// The least that a drag leaves to a day, in pixels.
const double _leastWidth = 64;

/// The widths of the days, in pixels, once the border after the day number
/// [border] is dragged [by] pixels to the right, or to the left when negative.
///
/// What one of its two days gains the other gives, down to 64 px, or to what it
/// already had when that was less.
List<double> draggedWidths(
  List<double> widths, {
  required int border,
  required double by,
}) {
  double spareOf(int day) => max(0, widths[day] - _leastWidth);
  final taken = by.clamp(-spareOf(border), spareOf(border + 1)).toDouble();
  return [
    ...widths.take(border),
    widths[border] + taken,
    widths[border + 1] - taken,
    ...widths.skip(border + 2),
  ];
}
