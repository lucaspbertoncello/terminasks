import 'dart:math';

import 'package:flutter/widgets.dart';

/// The block of a scrollbar: how much of the bar it takes, and where.
final class ScrollbarThumb {
  /// The block for what [position] shows, on a bar as long as what is seen.
  factory ScrollbarThumb.of(ScrollMetrics position) {
    final ScrollMetrics(
      :pixels,
      minScrollExtent: first,
      maxScrollExtent: last,
      viewportDimension: bar,
    ) = position;
    final way = last - first;
    final share = way + bar > 0 ? bar / (way + bar) : 1.0;
    final length = min(bar, max(_least, bar * share));
    final free = bar - length;
    final scrolled = way > 0 ? (pixels - first) / way : 0.0;
    return ScrollbarThumb._(
      start: free * scrolled.clamp(0.0, 1.0),
      length: length,
      contentPerPixel: free > 0 ? way / free : 0,
    );
  }

  const ScrollbarThumb._({
    required this.start,
    required this.length,
    required this._contentPerPixel,
  });

  static const double _least = 28;

  /// Where it starts, from the start of the bar.
  final double start;

  /// How much of the bar it takes, with the gap at its ends.
  final double length;

  final double _contentPerPixel;

  /// Whether the point [at] of the bar is on it.
  bool holds(double at) => at >= start && at < start + length;

  /// How far the content goes when the block goes [distance].
  double contentAlong(double distance) => distance * _contentPerPixel;
}
