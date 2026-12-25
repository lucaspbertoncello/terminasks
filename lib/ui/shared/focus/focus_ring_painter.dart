import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// Draws the focus ring outside a box, so that nothing moves.
class FocusRingPainter extends CustomPainter {
  /// Creates the ring of [theme] around a box with corners of [cornerRadius],
  /// [gap] away from it.
  FocusRingPainter(
    TerminalThemeData theme, {
    required this.cornerRadius,
    double gap = _todayGap,
  }) : _color = theme.colors.accent,
       _gap = theme.metrics.stroke(gap),
       _width = theme.metrics.stroke(_todayWidth);

  // The ring of today's app: its thickness and how far it stays.
  static const double _todayWidth = 1.5;
  static const double _todayGap = 2;

  /// The radius of the corners of the box, which the ring follows.
  final double cornerRadius;

  final Color _color;
  final double _gap;
  final double _width;

  @override
  void paint(Canvas canvas, Size size) {
    final inner = RRect.fromRectAndRadius(
      (Offset.zero & size).inflate(_gap),
      Radius.circular(cornerRadius + _gap),
    );
    canvas.drawDRRect(inner.inflate(_width), inner, Paint()..color = _color);
  }

  @override
  bool shouldRepaint(FocusRingPainter oldDelegate) {
    return _color != oldDelegate._color ||
        _gap != oldDelegate._gap ||
        _width != oldDelegate._width ||
        cornerRadius != oldDelegate.cornerRadius;
  }
}
