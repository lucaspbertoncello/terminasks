import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// The glyphs that the font of the app does not have.
enum TerminalGlyphShape {
  /// A triangle that points down: there is a list below.
  expand,

  /// A check mark.
  check,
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
  static const Size _check = Size(8, 10);

  // As heavy as the letters beside it, which no whole pixel is.
  static const double _checkLine = 1.2;

  // The ends of the check, from 0 to 1 of the room it takes: the drawing
  // `M5 12.5l4.2 4.2L19 7` of today's app.
  static const List<Offset> _checkEnds = [
    Offset(0, 5.5 / 9.7),
    Offset(4.2 / 14, 1),
    Offset(1, 0),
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
    final room = _snapped(_check);
    // The line goes half of its thickness beyond its ends.
    final ends = (Offset(0, _middleOf(size, room)) & room).deflate(
      _checkLine / 2,
    );
    canvas.drawPath(
      Path()..addPolygon([
        for (final end in _checkEnds)
          ends.topLeft + end.scale(ends.width, ends.height),
      ], false),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = _checkLine
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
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
