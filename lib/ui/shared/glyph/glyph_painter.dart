import 'dart:math';

import 'package:flutter/widgets.dart';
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

  // The cross of today's icon: two lines of a box of 24, with round ends. It
  // says no color of its own there, so its thickness is that of the other
  // icons drawn by hand.
  static const double _crossBox = 24;
  static const double _crossLine = 1.6;
  static const List<(Offset, Offset)> _crossArms = [
    (Offset(6.5, 6.5), Offset(17.5, 17.5)),
    (Offset(17.5, 6.5), Offset(6.5, 17.5)),
  ];

  // The loop of today's icon, in a box of 16.
  static const double _loopBox = 16;
  static const double _loopLine = 1.6;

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
        _drawCross(canvas, size);
      case TerminalGlyphShape.loop:
        _drawLoop(canvas, size);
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

  void _drawCross(Canvas canvas, Size size) {
    final scale = size.width / _crossBox;
    final line = Paint()
      ..color = color
      ..strokeWidth = _crossLine
      ..strokeCap = StrokeCap.round;
    for (final (from, to) in _crossArms) {
      canvas.drawLine(from * scale, to * scale, line);
    }
  }

  void _drawLoop(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(12.7, 7.3)
      ..relativeCubicTo(-0.3, -2.6, -2.5, -4.5, -5.1, -4.4)
      ..cubicTo(4.9, 3, 2.9, 5.3, 3, 8)
      ..relativeCubicTo(0.1, 2.8, 2.4, 4.9, 5.1, 4.8)
      ..relativeCubicTo(1.7, 0, 3.2, -0.9, 4.1, -2.3)
      // The head of the arrow.
      ..moveTo(13.3, 3.5)
      ..relativeLineTo(-0.5, 3.8)
      ..relativeLineTo(-3.6, -0.7);
    canvas
      ..save()
      ..scale(size.width / _loopBox)
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = _loopLine
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      )
      ..restore();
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
