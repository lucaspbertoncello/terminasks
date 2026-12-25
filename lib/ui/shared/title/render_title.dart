import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/title/title_lines.dart';

// What a browser takes for a space: not the one that keeps two words together.
final RegExp _spaces = RegExp(r'[ \t\n\r\f]+');

/// What was measured of a title: where each letter starts with everything on
/// one line, how wide the ellipsis is and how high a line is.
typedef _Measures = ({List<double> edges, double ellipsis, double line});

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
    required this._textScaler,
  });

  String _text;
  TextStyle _style;
  int? _maxLines;
  bool _splitsWords;
  TextScaler _textScaler;

  // Null until somebody asks for a measure, and after the text, how large it is
  // or the fonts of the system change.
  _Measures? _measures;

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
      _write(_painter, _painter.plainText);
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

  /// How much larger than in its style the system wants the text.
  set textScaler(TextScaler value) {
    if (value != _textScaler) {
      _textScaler = value;
      _measureAgain();
    }
  }

  @override
  void systemFontsDidChange() {
    super.systemFontsDidChange();
    _painter.markNeedsLayout();
    _measureAgain();
  }

  @override
  double computeMinIntrinsicHeight(double width) => _heightIn(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightIn(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    return _sizeOf(_linesIn(constraints.maxWidth), constraints);
  }

  @override
  void performLayout() {
    final lines = _linesIn(constraints.maxWidth);
    _write(_painter, lines.join('\n'));
    _painter.layout();
    size = _sizeOf(lines, constraints);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_splitsWords || _painter.width <= size.width) {
      _painter.paint(context.canvas, offset);
      return;
    }
    context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      (context, offset) => _painter.paint(context.canvas, offset),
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

  double _heightIn(double width) => _heightOf(_linesIn(width));

  double _heightOf(List<String> lines) => lines.length * _known.line;

  Size _sizeOf(List<String> lines, BoxConstraints constraints) {
    return constraints.constrain(Size(constraints.maxWidth, _heightOf(lines)));
  }

  List<String> _linesIn(double width) {
    final measures = _known;
    return titleLines(
      _shownText,
      edges: measures.edges,
      width: width,
      ellipsis: measures.ellipsis,
      splitsWords: _splitsWords,
      maxLines: _maxLines,
    );
  }

  String get _shownText => _text.replaceAll(_spaces, ' ');

  _Measures get _known => _measures ??= _measure();

  _Measures _measure() {
    final text = _shownText;
    final painter = TextPainter(textDirection: TextDirection.ltr);
    _write(painter, text);
    painter.layout();
    final edges = [0.0];
    var at = 0;
    for (final letter in text.characters) {
      final boxes = painter.getBoxesForSelection(
        TextSelection(baseOffset: at, extentOffset: at + letter.length),
      );
      at += letter.length;
      // Added up, since a letter of another alphabet may stand elsewhere.
      edges.add(
        boxes.fold(edges.last, (end, box) => end + box.right - box.left),
      );
    }
    _write(painter, titleEllipsis);
    painter.layout();
    final measures = (
      edges: edges,
      ellipsis: painter.width,
      line: painter.preferredLineHeight,
    );
    painter.dispose();
    return measures;
  }

  void _write(TextPainter painter, String text) {
    painter
      ..textScaler = _textScaler
      // The letters of another font, as an emoji, do not make a line higher.
      ..strutStyle = StrutStyle.fromTextStyle(_style, forceStrutHeight: true)
      ..text = TextSpan(text: text, style: _style);
  }
}
