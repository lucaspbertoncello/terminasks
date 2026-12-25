import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/glyph/line_drawings.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// The glyphs that the font of the app does not have, or that it draws in
/// another way.
enum TerminalGlyphShape {
  /// A triangle that points down: there is a list below.
  expand,

  /// A check mark.
  check,

  /// An arrow to the right: this goes on.
  forward,

  /// A cross: this closes.
  close,

  /// An arrow that turns: this repeats itself.
  loop,

  /// A check drawn by hand: what was done, on a day that is over.
  doneMark,

  /// A clock drawn by hand: what is still owed, on a day that is over.
  lateClock,

  /// A dash drawn by hand: what was skipped, on a day that is over.
  skippedDash,
}

/// Draws a [TerminalGlyphShape] as today's app shows it, where it comes from
/// another font.
class GlyphPainter extends CustomPainter {
  /// Creates the drawing of [shape] in [color].
  const GlyphPainter({
    required this.shape,
    required this.color,
    required this.metrics,
  });

  // The room that the ink of each one takes.
  static const Size _triangle = Size(5, 4);
  static const double _arrowWidth = 7;

  // How far the head of the arrow goes above its line, and below it.
  static const double _wing = 2;

  // Where the line of the check goes through, in a box of 10 x 18, and how
  // thick it is: measured in the photo of today's app.
  static const Size _checkBox = Size(10, 18);
  static const double _checkLine = 1.3;
  static const List<Offset> _checkEnds = [
    Offset(1.3, 9.2),
    Offset(3.9, 12.2),
    Offset(8.9, 3.7),
  ];

  /// What is drawn.
  final TerminalGlyphShape shape;

  /// The color of the drawing.
  final Color color;

  /// The measures of the screen, which keep the drawing on whole pixels.
  final TerminalMetrics metrics;

  @override
  void paint(Canvas canvas, Size size) {
    switch (shape) {
      case TerminalGlyphShape.expand:
        _drawTriangle(canvas, size);
      case TerminalGlyphShape.check:
        _drawCheck(canvas, size);
      case TerminalGlyphShape.forward:
        _drawArrow(canvas, size);
      case TerminalGlyphShape.close:
        _drawLines(canvas, size, crossDrawing());
      case TerminalGlyphShape.loop:
        _drawLines(canvas, size, loopDrawing());
      case TerminalGlyphShape.doneMark:
        _drawLines(canvas, size, doneDrawing());
      case TerminalGlyphShape.lateClock:
        _drawLines(canvas, size, lateDrawing());
      case TerminalGlyphShape.skippedDash:
        _drawLines(canvas, size, skippedDrawing());
    }
  }

  void _drawTriangle(Canvas canvas, Size size) {
    final room = _snapped(_triangle);
    final left = metrics.snap((size.width - room.width) / 2);
    final at = Offset(left, _middleOf(size, room)) & room;
    canvas.drawPath(
      Path()..addPolygon([at.topLeft, at.topRight, at.bottomCenter], true),
      Paint()..color = color,
    );
  }

  void _drawCheck(Canvas canvas, Size size) {
    final scale = Offset(
      size.width / _checkBox.width,
      size.height / _checkBox.height,
    );
    canvas.drawPath(
      Path()..addPolygon([
        for (final end in _checkEnds) end.scale(scale.dx, scale.dy),
      ], false),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = _checkLine
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _drawLines(Canvas canvas, Size size, LineDrawing drawing) {
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = drawing.line
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..save()
      ..scale(size.width / drawing.box);
    for (final path in drawing.paths) {
      canvas.drawPath(path, line);
    }
    canvas.restore();
  }

  void _drawArrow(Canvas canvas, Size size) {
    final line = metrics.hairline;
    final wing = metrics.snap(_wing);
    final room = Size(metrics.snap(_arrowWidth), wing + line + wing);
    final at = Offset(0, _middleOf(size, room)) & room;
    // The two arms go at 45 degrees and end flat: this is their width in a row.
    final arm = line * sqrt2;
    final tip = at.right - line + arm / 2;
    final end = tip - at.height / 2;
    canvas.drawPath(
      Path()
        ..addRect(Rect.fromLTWH(at.left, at.top + wing, at.width, line))
        ..addPolygon([
          Offset(end - arm, at.top),
          Offset(end, at.top),
          Offset(tip, at.center.dy),
          Offset(end, at.bottom),
          Offset(end - arm, at.bottom),
          Offset(tip - arm, at.center.dy),
        ], true),
      Paint()..color = color,
    );
  }

  Size _snapped(Size size) {
    return Size(metrics.snap(size.width), metrics.snap(size.height));
  }

  /// Where [room] starts to be in the middle of the height of [size].
  double _middleOf(Size size, Size room) {
    return metrics.snap((size.height - room.height) / 2);
  }

  @override
  bool shouldRepaint(GlyphPainter oldDelegate) {
    return shape != oldDelegate.shape ||
        color != oldDelegate.color ||
        metrics != oldDelegate.metrics;
  }
}
