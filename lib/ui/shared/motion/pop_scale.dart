import 'package:flutter/animation.dart';

const double _firstScale = 1.4;

/// How large what pops is along the time of its pop: larger at the start, and
/// back to its size by [curve].
Animatable<double> popScale(Curve curve) {
  return Tween<double>(
    begin: _firstScale,
    end: 1,
  ).chain(CurveTween(curve: curve));
}
