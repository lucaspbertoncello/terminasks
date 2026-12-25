import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The card that the cursor is around, on the canvas, and how much of the
/// cursor is seen, from 0 to 1.
typedef CursorPlace = ({Rect card, double opacity});

/// Draws the cursor of the keyboard: a border around a card, away from it, and
/// a soft ring around the border.
class CursorPainter extends CustomPainter {
  /// Creates the cursor of [theme], which is painted again when [repaint] says
  /// so.
  CursorPainter(
    TerminalThemeData theme, {
    required this.placeIn,
    required super.repaint,
  }) : _gap = theme.metrics.snap(_todayGap),
       _borderWidth = theme.metrics.stroke(_todayBorder),
       _ringWidth = theme.metrics.stroke(_todayRing),
       _borderColor = theme.colors.accent,
       _ringColor = theme.tints.cursorRing;

  // From the card to the outside of the border.
  static const double _todayGap = 4;
  static const double _todayBorder = 1.5;
  static const double _todayRing = 3;

  /// Tells where the cursor is on a canvas of this size. It is asked at each
  /// painting; null draws nothing.
  final CursorPlace? Function(Size size) placeIn;

  final double _gap;
  final double _borderWidth;
  final double _ringWidth;
  final Color _borderColor;
  final Color _ringColor;

  @override
  void paint(Canvas canvas, Size size) {
    final place = placeIn(size);
    if (place == null) {
      return;
    }
    final (:card, :opacity) = place;
    final border = RRect.fromRectAndRadius(
      card.inflate(_gap),
      const Radius.circular(TerminalCorners.panel),
    );
    canvas
      ..drawDRRect(
        border.inflate(_ringWidth),
        border,
        Paint()..color = _seen(_ringColor, opacity),
      )
      ..drawDRRect(
        border,
        border.deflate(_borderWidth),
        Paint()..color = _seen(_borderColor, opacity),
      );
  }

  Color _seen(Color color, double opacity) {
    return color.withValues(alpha: color.a * opacity);
  }

  /// It is made again only when something of it is new.
  @override
  bool shouldRepaint(CursorPainter oldDelegate) => true;

  /// The mouse goes through to the cards.
  @override
  bool hitTest(Offset position) => false;
}
