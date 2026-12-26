import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/title/title_lines.dart';

/// What was measured of a title: how large its letters are, where each one
/// starts with everything on one line, how wide the ellipsis is, how high a
/// line is and how far the font goes above the row on which its letters stand.
typedef TitleMeasures = ({
  double size,
  List<double> edges,
  double ellipsis,
  double line,
  double ascent,
});

/// Measures [text] in letters of [style], as large as [scaler] wants them.
TitleMeasures measureTitle(
  String text, {
  required TextStyle style,
  required TextScaler scaler,
}) {
  final painter = TextPainter(textDirection: TextDirection.ltr);
  writeTitle(painter, text, style: style, scaler: scaler);
  painter.layout();
  final edges = [0.0];
  var at = 0;
  for (final letter in text.characters) {
    final boxes = painter.getBoxesForSelection(
      TextSelection(baseOffset: at, extentOffset: at + letter.length),
    );
    at += letter.length;
    // Added up, since a letter of another alphabet may stand elsewhere.
    edges.add(boxes.fold(edges.last, (end, box) => end + box.right - box.left));
  }
  writeTitle(painter, titleEllipsis, style: style, scaler: scaler);
  painter.layout();
  final [line] = painter.computeLineMetrics();
  final [box] = painter.getBoxesForSelection(
    const TextSelection(baseOffset: 0, extentOffset: titleEllipsis.length),
  );
  final measures = (
    size: scaler.scale(style.fontSize ?? kDefaultFontSize),
    edges: edges,
    ellipsis: painter.width,
    line: painter.preferredLineHeight,
    ascent: line.baseline - box.top,
  );
  painter.dispose();
  return measures;
}

/// Puts [text] in [painter], in letters of [style] as large as [scaler] wants
/// them. The line across them is not a part of the letters.
void writeTitle(
  TextPainter painter,
  String text, {
  required TextStyle style,
  required TextScaler scaler,
}) {
  painter
    ..textScaler = scaler
    // The letters of another font, as an emoji, do not make a line higher.
    ..strutStyle = StrutStyle.fromTextStyle(style, forceStrutHeight: true)
    ..text = TextSpan(
      text: text,
      style: style.copyWith(decoration: TextDecoration.none),
    );
}
