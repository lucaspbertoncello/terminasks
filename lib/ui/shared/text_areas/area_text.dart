import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:terminasks/ui/shared/text_areas/letter_measures.dart';
import 'package:terminasks/ui/shared/text_areas/struck_stretches.dart';
import 'package:terminasks/ui/shared/text_areas/text_area.dart';
import 'package:terminasks/ui/shared/title/title_strikes.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// A text broken into lines: how large it is, where each stretch of it is, and
/// its letters.
///
/// It is laid out again for each question, which costs nothing when the width is
/// the one of the last.
final class AreaText {
  /// Creates the text [_text], on lines as high as [_strut] says.
  AreaText(this._text, {required this._strut})
    : _painter = TextPainter(
        text: withoutLines(_text),
        strutStyle: _strut,
        textDirection: TextDirection.ltr,
      );

  final TextPainter _painter;
  TextSpan _text;
  StrutStyle _strut;

  // Null until somebody asks where the letters are.
  LetterMeasures? _letters;

  /// What is written, with the lines across it.
  TextSpan get text => _text;

  /// Takes what is written now, and says how much of it is another.
  RenderComparison update(TextSpan text, {required StrutStyle strut}) {
    final change = strut == _strut
        ? _text.compareTo(text)
        : RenderComparison.layout;
    _text = text;
    _strut = strut;
    if (change != RenderComparison.identical) {
      _painter
        ..text = withoutLines(text)
        ..strutStyle = strut;
    }
    if (change == RenderComparison.layout) {
      _letters = null;
    }
    return change;
  }

  /// Measures everything again, with the fonts that there are now.
  void forgetFonts() {
    _painter.markNeedsLayout();
    _letters = null;
  }

  /// The text as it is written in a room of [width].
  TextPainter laidIn(double width) => _painter..layout(maxWidth: width);

  /// Where [area] is in a room of [width]: one rectangle for each line, on the
  /// whole pixels of [metrics].
  List<Rect> piecesOf(
    TextArea area, {
    required double width,
    required TerminalMetrics metrics,
  }) {
    final (:line, :foot, :ascent, :descent) = _known;
    // As in a browser, which rounds the font.
    final (top, bottom) = area.takesLine
        ? (0.0, line)
        : (foot - ascent.round(), foot + descent.round());
    return [
      for (final (:row, :left, :right) in _linesOf(area.start, area.end, width))
        _onPixels(
          area.reach.inflateRect(
            Rect.fromLTRB(left, row * line + top, right, row * line + bottom),
          ),
          metrics,
        ),
    ];
  }

  /// Paints the letters of a room of [width] at [offset], and the lines across
  /// them.
  void paint(
    Canvas canvas,
    Offset offset, {
    required double width,
    required TerminalMetrics metrics,
  }) {
    laidIn(width).paint(canvas, offset);
    // One line goes across all of it, whatever the size of a stretch.
    final size = _text.style?.fontSize ?? kDefaultFontSize;
    for (final (:start, :end, :color) in struckStretches(_text)) {
      if (color == null) {
        continue;
      }
      final (:line, :foot, :ascent, descent: _) = _known;
      for (final (:row, :left, :right) in _linesOf(start, end, width)) {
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

  /// Lets the engine have the letters back.
  void dispose() => _painter.dispose();

  /// The lines in which the units from [start] up to [end] are, in a room of
  /// [width], and from where to where in each one.
  Iterable<({int row, double left, double right})> _linesOf(
    int start,
    int end,
    double width,
  ) {
    final boxes = laidIn(
      width,
    ).getBoxesForSelection(TextSelection(baseOffset: start, extentOffset: end));
    final sides = <int, ({double left, double right})>{};
    for (final box in boxes) {
      final row = (box.top + box.bottom) ~/ 2 ~/ _known.line;
      final before = sides[row];
      // The spaces where a line breaks may go beyond the room.
      final right = math.min(box.right, width);
      sides[row] = (
        left: math.min(before?.left ?? box.left, box.left),
        right: math.max(before?.right ?? right, right),
      );
    }
    return [
      for (final MapEntry(key: row, value: (:left, :right)) in sides.entries)
        if (right > left) (row: row, left: left, right: right),
    ];
  }

  static Rect _onPixels(Rect rect, TerminalMetrics metrics) {
    return Rect.fromLTRB(
      metrics.snap(rect.left),
      metrics.snap(rect.top),
      metrics.snap(rect.right),
      metrics.snap(rect.bottom),
    );
  }

  LetterMeasures get _known {
    return _letters ??= measureLetters(
      _text.style ?? const TextStyle(),
      strut: _strut,
    );
  }
}
