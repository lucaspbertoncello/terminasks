import 'dart:math';

import 'package:flutter/foundation.dart';

/// How a card tilts in the hand: to the side it goes, the more the faster, and
/// back when it stops.
class CardTilt {
  // How much of the speed of before each move keeps.
  static const double _kept = 0.6;

  // How much of the speed is left after each of these frames.
  static const double _left = 0.86;
  static const int _framesInSecond = 60;

  static const double _degreesOfSpeed = 0.12;
  static const double _most = 5;

  // Less than this is not seen.
  static const double _least = 0.01;

  double _speed = 0;

  /// How tilted it is now, clockwise.
  double get degrees => clampDouble(_speed * _degreesOfSpeed, -_most, _most);

  /// Whether it is straight.
  bool get isStraight => degrees.abs() < _least;

  /// The mouse went [way] pixels to the right.
  void push(double way) => _speed = _speed * _kept + way * (1 - _kept);

  /// Some [time] went by: the tilt is the same whatever the rate of the screen.
  void pass(Duration time) {
    final frames =
        time.inMicroseconds * _framesInSecond / Duration.microsecondsPerSecond;
    _speed *= pow(_left, frames);
  }

  /// It is straight at once.
  void settle() => _speed = 0;
}
