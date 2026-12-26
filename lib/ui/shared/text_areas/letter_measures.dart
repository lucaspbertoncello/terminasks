import 'package:flutter/widgets.dart';

/// What a line of a paragraph is: how high it is, and from its top the row on
/// which its letters stand; and how far the font goes above and below that row.
typedef LetterMeasures = ({
  double line,
  double foot,
  double ascent,
  double descent,
});

/// Measures the lines of letters of [style], with the height of [strut]. They
/// are measured apart from any text: a letter of another font, as an emoji,
/// would bring its own.
LetterMeasures measureLetters(TextStyle style, {required StrutStyle strut}) {
  final painter = TextPainter(
    text: TextSpan(text: 'x', style: style),
    strutStyle: strut,
    textDirection: TextDirection.ltr,
  )..layout();
  final [line] = painter.computeLineMetrics();
  final [box] = painter.getBoxesForSelection(
    const TextSelection(baseOffset: 0, extentOffset: 1),
  );
  final measures = (
    line: painter.height,
    // The engine paints the letters on a whole pixel.
    foot: line.ascent.roundToDouble(),
    ascent: line.baseline - box.top,
    descent: box.bottom - line.baseline,
  );
  painter.dispose();
  return measures;
}

/// From where to where the letters of [measures] go in their line, from its
/// top, as in a browser, which rounds the font.
({double top, double bottom}) letterRows(LetterMeasures measures) {
  final (:foot, :ascent, :descent, line: _) = measures;
  return (top: foot - ascent.round(), bottom: foot + descent.round());
}
