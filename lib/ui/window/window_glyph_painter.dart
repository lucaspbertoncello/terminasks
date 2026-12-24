import 'dart:ui' show ClipOp;

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// The drawings of the window buttons.
enum WindowGlyph {
  /// A line.
  minimize,

  /// A square.
  maximize,

  /// A square with another one behind.
  restore,

  /// A cross.
  close,
}

/// Draws a [WindowGlyph] with the thinnest line of the app.
class WindowGlyphPainter extends CustomPainter {
  /// Creates the drawing of [glyph] in [color].
  const WindowGlyphPainter({
    required this.glyph,
    required this.color,
    required this.metrics,
  });

  // How far the square behind stays from the one in front, in `restore`.
  static const double _gapBehind = 2;

  /// What is drawn.
  final WindowGlyph glyph;

  /// The color of the lines.
  final Color color;

  /// The measures of the screen, which keep the lines on whole pixels.
  final TerminalMetrics metrics;

  @override
  void paint(Canvas canvas, Size size) {
    final line = metrics.hairline;
    final fill = Paint()..color = color;
    switch (glyph) {
      case WindowGlyph.minimize:
        final top = metrics.snap((size.height - line) / 2);
        canvas.drawRect(Rect.fromLTWH(0, top, size.width, line), fill);
      case WindowGlyph.maximize:
        _drawSquare(canvas, Offset.zero & size);
      case WindowGlyph.restore:
        _drawPair(canvas, size);
      case WindowGlyph.close:
        final inner = (Offset.zero & size).deflate(line / 2);
        final stroke = fill..strokeWidth = line;
        canvas
          ..drawLine(inner.topLeft, inner.bottomRight, stroke)
          ..drawLine(inner.bottomLeft, inner.topRight, stroke);
    }
  }

  void _drawPair(Canvas canvas, Size size) {
    final gap = metrics.snap(_gapBehind);
    final side = Size(size.width - gap, size.height - gap);
    final front = Offset(0, gap) & side;
    canvas
      ..save()
      ..clipRect(front, clipOp: ClipOp.difference, doAntiAlias: false);
    _drawSquare(canvas, Offset(gap, 0) & side);
    canvas.restore();
    _drawSquare(canvas, front);
  }

  /// Draws the outline of [square], inside it.
  void _drawSquare(Canvas canvas, Rect square) {
    final line = metrics.hairline;
    canvas.drawRect(
      square.deflate(line / 2),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = line,
    );
  }

  @override
  bool shouldRepaint(WindowGlyphPainter oldDelegate) {
    return glyph != oldDelegate.glyph ||
        color != oldDelegate.color ||
        metrics != oldDelegate.metrics;
  }
}
