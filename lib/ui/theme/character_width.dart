import 'package:flutter/painting.dart';

/// The width of one character in [style], the `ch` of CSS: how far the `0`
/// pushes the next character.
double characterWidth(TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: '0', style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}
