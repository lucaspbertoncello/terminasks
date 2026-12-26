import 'package:flutter/widgets.dart';

/// How a popover appears.
final class PopoverEntrance {
  /// Creates the entrance that takes [time].
  const PopoverEntrance({
    required this.time,
    required this.way,
    required this.scale,
    this.from = Alignment.center,
  });

  /// How long it takes.
  final Duration time;

  /// From how many pixels above it comes.
  final double way;

  /// The scale it starts with, where 1 is its own size.
  final double scale;

  /// The point of the box that stays where it is as the box grows.
  final Alignment from;
}
