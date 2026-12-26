import 'package:flutter/painting.dart';

/// The width of one character in [style], the `ch` of CSS: how far the `0`
/// pushes the next character.
///
/// Each system counts it a hair wider or narrower, and what falls in the middle
/// of two pixels would go up in one and down in another: they agree up to a
/// thousandth of a pixel.
double characterWidth(TextStyle style) => textWidth('0', style);

/// The width of [text] in [style], in one line, whatever font each of its
/// letters comes from: the systems agree on it as on [characterWidth].
double textWidth(String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return (width * 1000).round() / 1000;
}
