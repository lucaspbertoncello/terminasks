import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:terminasks/ui/theme/character_width.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The measures that depend on the scale of the screen and on the font.
final class TerminalMetrics {
  /// Measures for a screen with [pixelRatio] physical pixels in each logical
  /// one, and for the font of [typography].
  factory TerminalMetrics({
    required double pixelRatio,
    required TerminalTypography typography,
  }) {
    return TerminalMetrics._(
      pixelRatio,
      bodyCharacter: characterWidth(typography.body),
      smallCharacter: characterWidth(typography.small),
    );
  }

  const TerminalMetrics._(
    this.pixelRatio, {
    required this.bodyCharacter,
    required this.smallCharacter,
  });

  static const double _titleBar = 40;

  /// The least that stays between what floats over the app and each side of the
  /// window.
  static const double floatingEdge = 8;

  /// How many pixels of the screen are in one of the app.
  final double pixelRatio;

  /// The width of one character of the body text.
  final double bodyCharacter;

  /// The width of one character of the small text.
  final double smallCharacter;

  /// The thinnest line of the app.
  double get hairline => stroke(1);

  /// The height of the bar at the top, without its line, and of the buttons
  /// that fill it.
  double get titleBar => snap(_titleBar);

  /// The thickness of a border of [width], or of the gap around it, as a
  /// browser draws it: whole physical pixels, rounded down, never less than
  /// one.
  double stroke(double width) {
    return max(1, (width * pixelRatio).floor()) / pixelRatio;
  }

  /// Moves [value] to the nearest whole physical pixel.
  double snap(double value) => (value * pixelRatio).round() / pixelRatio;

  /// The room that is left above what is [size] high in the middle of a box
  /// [height] high, inside its border and on a whole pixel.
  double insetIn(double height, {required double size}) {
    return snap((snap(height) - snap(size)) / 2) - hairline;
  }

  /// The most whole physical pixels that fit in [room]. One without an end
  /// stays as it is.
  double wholeWithin(double room) {
    if (room.isInfinite) {
      return room;
    }
    final nearest = snap(room);
    // A room of whole pixels may come a hair short of them.
    if (nearest <= room + precisionErrorTolerance) {
      return nearest;
    }
    // It rounds down, but never to nothing.
    final under = stroke(room);
    return under <= room ? under : 0;
  }
}
