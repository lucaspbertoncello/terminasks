import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/scroll/scrollbar_thumb.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// Draws a scrollbar as a terminal would: a thin rail and a square block.
///
/// It reads the place of the block as it paints, since the size of the content
/// is only known after the layout.
class TerminalScrollbarPainter extends CustomPainter {
  /// Creates the drawing for what [controller] scrolls along [axis].
  TerminalScrollbarPainter(
    TerminalThemeData theme, {
    required this.controller,
    required this.axis,
    required this.mouseAt,
    required this.isDragged,
  }) : _metrics = theme.metrics,
       _rail = theme.colors.line2,
       _still = theme.colors.fg3,
       _hovered = theme.colors.fg2,
       _dragged = theme.colors.accent,
       super(repaint: controller);

  static const double _breadth = 5;

  // From each end of the block to what is drawn of it.
  static const double _gap = 3;

  /// Who knows how far the content is.
  final ScrollController controller;

  /// The way in which the bar goes.
  final Axis axis;

  /// Where on the bar the mouse is; null when it is elsewhere.
  final double? mouseAt;

  /// Whether the block is being dragged.
  final bool isDragged;

  final TerminalMetrics _metrics;
  final Color _rail;
  final Color _still;
  final Color _hovered;
  final Color _dragged;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }
    final thumb = ScrollbarThumb.of(controller.position);
    final (bar, across) = switch (axis) {
      Axis.vertical => (size.height, size.width),
      Axis.horizontal => (size.width, size.height),
    };
    final gap = _metrics.snap(_gap);
    _draw(canvas, 0, bar, across, _metrics.hairline, _rail);
    _draw(
      canvas,
      _metrics.snap(thumb.start) + gap,
      _metrics.snap(thumb.start + thumb.length) - gap,
      across,
      _metrics.snap(_breadth),
      _colorOf(thumb),
    );
  }

  Color _colorOf(ScrollbarThumb thumb) {
    if (isDragged) {
      return _dragged;
    }
    final mouseAt = this.mouseAt;
    return mouseAt != null && thumb.holds(mouseAt) ? _hovered : _still;
  }

  /// Fills the bar from [start] to [end], [breadth] wide in the middle of its
  /// width [across].
  void _draw(
    Canvas canvas,
    double start,
    double end,
    double across,
    double breadth,
    Color color,
  ) {
    final side = _metrics.snap((across - breadth) / 2);
    canvas.drawRect(switch (axis) {
      Axis.vertical => Rect.fromLTRB(side, start, side + breadth, end),
      Axis.horizontal => Rect.fromLTRB(start, side, end, side + breadth),
    }, Paint()..color = color);
  }

  @override
  bool shouldRepaint(TerminalScrollbarPainter oldDelegate) {
    return controller != oldDelegate.controller ||
        axis != oldDelegate.axis ||
        mouseAt != oldDelegate.mouseAt ||
        isDragged != oldDelegate.isDragged ||
        _metrics != oldDelegate._metrics ||
        _still != oldDelegate._still;
  }
}
