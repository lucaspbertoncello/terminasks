import 'package:flutter/animation.dart';

/// The way of a clock that runs for [delay] and then for [duration]: it stands
/// still during the first one, and follows [curve] in the other.
Curve curveAfter(Duration delay, Duration duration, Curve curve) {
  final whole = delay + duration;
  // With motion reduced both are zero, and the clock goes straight to its end.
  final start = whole == Duration.zero
      ? 0.0
      : delay.inMicroseconds / whole.inMicroseconds;
  return Interval(start, 1, curve: curve);
}
