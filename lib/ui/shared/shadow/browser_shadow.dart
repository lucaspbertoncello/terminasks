import 'package:flutter/painting.dart';

// How Flutter turns the radius of a blur into the spread of its ink.
const double _sigmaPerRadius = 0.57735;
const double _leastSigma = 0.5;

/// The shadow `0 [down] [blur] [spread] [color]` of a style sheet, as soft as a
/// browser draws it.
///
/// A browser spreads the ink by half of the blur, and Flutter by a little more.
BoxShadow browserShadow({
  required Color color,
  required double down,
  required double blur,
  required double spread,
}) {
  return BoxShadow(
    color: color,
    offset: Offset(0, down),
    blurRadius: (blur / 2 - _leastSigma) / _sigmaPerRadius,
    spreadRadius: spread,
  );
}
