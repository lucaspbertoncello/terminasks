import 'package:flutter/painting.dart';
import 'package:terminasks/ui/shared/text_areas/letter_measures.dart';
import 'package:terminasks/ui/shared/text_areas/line_stretches.dart';
import 'package:terminasks/ui/shared/text_areas/struck_stretches.dart';
import 'package:terminasks/ui/shared/title/title_strikes.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// Paints the lines across the stretches of [text] whose style asks for one,
/// over its letters, which are at [offset] of the [canvas].
///
/// Who wrote the text tells where the units from `start` up to `end` are with
/// [stretchesOf], and how its lines are with [letters].
void paintStruck(
  Canvas canvas,
  Offset offset,
  TextSpan text, {
  required LetterMeasures letters,
  required TerminalMetrics metrics,
  required Iterable<LineStretch> Function(int start, int end) stretchesOf,
}) {
  final (:line, :foot, :ascent, descent: _) = letters;
  // One line goes across all of it, whatever the size of a stretch.
  final size = text.style?.fontSize ?? kDefaultFontSize;
  for (final (:start, :end, :color) in struckStretches(text)) {
    if (color == null) {
      continue;
    }
    for (final (:row, :left, :right) in stretchesOf(start, end)) {
      final strike = strikeAcross(
        (left: left, width: right - left, foot: row * line + foot),
        size: size,
        ascent: ascent,
        metrics: metrics,
      );
      canvas.drawRect(strike.shift(offset), Paint()..color = color);
    }
  }
}
