import 'package:flutter/rendering.dart';
import 'package:terminasks/ui/shared/single_spaces/single_spaces.dart';
import 'package:terminasks/ui/shared/title/title_lines.dart';
import 'package:terminasks/ui/shared/title/title_measures.dart';
import 'package:terminasks/ui/shared/title/title_strikes.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// Breaks a title into lines, measures it and paints it.
///
/// The letters are measured once for each text and style: another width only
/// counts the lines again, and another color only paints.
class RenderTitle extends RenderBox with RelayoutWhenSystemFontsChangeMixin {
  /// Creates the drawing of a title.
  RenderTitle({
    required this._text,
    required this._style,
    required this._maxLines,
    required this._splitsWords,
    required this._fillsLine,
    required this._textScaler,
    required this._metrics,
  });

  String _text;
  TextStyle _style;
  int? _maxLines;
  bool _splitsWords;
  bool _fillsLine;
  TextScaler _textScaler;
  TerminalMetrics _metrics;

  // Null until somebody asks for a measure, and after the text, how large it is
  // or the fonts of the system change.
  TitleMeasures? _measures;

  // Whether the last line ends in an ellipsis that the text does not have.
  bool _isCut = false;

  // It writes the lines as they were counted, with a line break between them.
  final TextPainter _painter = TextPainter(textDirection: TextDirection.ltr);

  /// What the title says, whole, even when not all of it is shown.
  String get text => _text;

  set text(String value) {
    if (value != _text) {
      _text = value;
      _measureAgain();
    }
  }

  /// How the letters look.
  TextStyle get style => _style;

  set style(TextStyle value) {
    final change = _style.compareTo(value);
    _style = value;
    if (change == RenderComparison.layout) {
      _measureAgain();
    } else if (change == RenderComparison.paint) {
      _write(_painter.plainText);
      markNeedsPaint();
    }
  }

  /// How many lines the title may have.
  set maxLines(int? value) {
    if (value != _maxLines) {
      _maxLines = value;
      markNeedsLayout();
    }
  }

  /// Whether a word that is wider than the line goes on in the next one.
  set splitsWords(bool value) {
    if (value != _splitsWords) {
      _splitsWords = value;
      markNeedsLayout();
    }
  }

  /// Whether it is one line that takes as many letters as fit.
  set fillsLine(bool value) {
    if (value != _fillsLine) {
      _fillsLine = value;
      markNeedsLayout();
    }
  }

  /// How much larger than in its style the system wants the text.
  set textScaler(TextScaler value) {
    if (value != _textScaler) {
      _textScaler = value;
      _measureAgain();
    }
  }

  /// The measures of the screen, by which the title is broken and struck.
  set metrics(TerminalMetrics value) {
    if (value.pixelRatio != _metrics.pixelRatio) {
      markNeedsLayout();
    }
    _metrics = value;
  }

  @override
  void systemFontsDidChange() {
    super.systemFontsDidChange();
    _painter.markNeedsLayout();
    _measureAgain();
  }

  @override
  double computeMinIntrinsicHeight(double width) => _heightOf(_linesIn(width));

  @override
  double computeMaxIntrinsicHeight(double width) => _heightOf(_linesIn(width));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    return _sizeOf(_linesIn(constraints.maxWidth), constraints);
  }

  @override
  void performLayout() {
    final lines = _linesIn(constraints.maxWidth);
    _isCut = lines.isCut;
    _write(lines.lines.join('\n'));
    _painter.layout();
    size = _sizeOf(lines, constraints);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_splitsWords && !_fillsLine || _painter.width <= size.width) {
      _draw(context, offset);
      return;
    }
    context.pushClipRect(needsCompositing, offset, Offset.zero & size, _draw);
  }

  void _draw(PaintingContext context, Offset offset) {
    _painter.paint(context.canvas, offset);
    paintStrikes(
      context.canvas,
      offset,
      _painter,
      style: _style,
      scaler: _textScaler,
      ascent: _known.ascent,
      ellipsis: _isCut ? _known.ellipsis : 0,
      metrics: _metrics,
    );
  }

  @override
  void dispose() {
    _painter.dispose();
    super.dispose();
  }

  void _measureAgain() {
    _measures = null;
    markNeedsLayout();
  }

  double _heightOf(TitleLines lines) => lines.lines.length * _known.line;

  Size _sizeOf(TitleLines lines, BoxConstraints constraints) {
    return constraints.constrain(Size(constraints.maxWidth, _heightOf(lines)));
  }

  TitleLines _linesIn(double width) {
    return titleLines(
      _shownText,
      edges: _known.edges,
      width: width,
      ellipsis: _known.ellipsis,
      letterSize: _known.size,
      pixelRatio: _metrics.pixelRatio,
      splitsWords: _splitsWords,
      maxLines: _maxLines,
      fillsLine: _fillsLine,
    );
  }

  String get _shownText => withSingleSpaces(_text);

  TitleMeasures get _known {
    return _measures ??= measureTitle(
      _shownText,
      style: _style,
      scaler: _textScaler,
    );
  }

  void _write(String text) {
    writeTitle(_painter, text, style: _style, scaler: _textScaler);
  }
}
