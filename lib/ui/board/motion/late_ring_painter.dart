import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';

/// Draws the ring around a late card that just came, outside of it.
class LateRingPainter extends CustomPainter {
  /// Creates the ring, of [_color]. Each time [clock] ticks it is drawn again,
  /// as strong as [findStrength] says.
  LateRingPainter(
    this._color, {
    required Listenable clock,
    required this.findStrength,
  }) : super(repaint: clock);

  // As the shadow of today's app, which a browser does not round to a pixel.
  static const double _width = 1.5;

  final Color _color;

  /// How much of the ring is seen now, from 0 to 1.
  final double Function() findStrength;

  @override
  void paint(Canvas canvas, Size size) {
    final strength = findStrength();
    if (strength <= 0) {
      return;
    }
    final card = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(TerminalCorners.panel),
    );
    canvas.drawDRRect(
      card.inflate(_width),
      card,
      Paint()..color = _color.withValues(alpha: strength),
    );
  }

  @override
  bool shouldRepaint(LateRingPainter oldDelegate) {
    return _color != oldDelegate._color;
  }
}
