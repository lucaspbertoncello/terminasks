import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/text/note_text_style.dart';
import 'package:terminasks/ui/shared/focus/focus_ring_painter.dart';
import 'package:terminasks/ui/shared/text_areas/area_pieces.dart';
import 'package:terminasks/ui/theme/mix_colors.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// Draws each piece of a link under its letters: the ground, the line under them
/// and the focus ring.
class NoteLinkPainter extends CustomPainter {
  /// Creates the drawing of the link on [pieces].
  NoteLinkPainter(
    this._theme, {
    required this.pieces,
    required this.underline,
    required this.light,
    required this.hasRing,
  }) : super(repaint: pieces);

  /// How far beyond its letters each piece goes.
  static const EdgeInsets reach = EdgeInsets.symmetric(
    horizontal: 4,
    vertical: 1,
  );

  final TerminalThemeData _theme;

  /// Where the link is, from the corner of the text.
  final ValueListenable<List<Rect>> pieces;

  /// See [NoteTextStyle.underline].
  final double underline;

  /// How much it is lit by the mouse, from 0 to 1.
  final double light;

  /// Whether the ring is around each piece.
  final bool hasRing;

  @override
  void paint(Canvas canvas, Size size) {
    final TerminalThemeData(:tints, :colors, :metrics) = _theme;
    final ground = Paint()..color = fadeColor(tints.linkGround, light);
    final line = Paint()
      ..color =
          Color.lerp(tints.linkLine, colors.accent, light) ?? colors.accent;
    final corner = boundsOf(pieces.value).topLeft;
    canvas.translate(-corner.dx, -corner.dy);
    for (final piece in pieces.value) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          piece,
          const Radius.circular(TerminalCorners.control),
        ),
        ground,
      );
      final row = piece.center.dy ~/ TerminalTypography.bodyLine;
      final letters = reach.deflateRect(piece);
      canvas.drawRect(
        Rect.fromLTWH(
          letters.left,
          metrics.snap(row * TerminalTypography.bodyLine + underline),
          letters.width,
          metrics.hairline,
        ),
        line,
      );
      if (hasRing) {
        canvas
          ..save()
          ..translate(piece.left, piece.top);
        FocusRingPainter(
          _theme,
          cornerRadius: TerminalCorners.control,
        ).paint(canvas, piece.size);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(NoteLinkPainter oldDelegate) {
    return _theme != oldDelegate._theme ||
        pieces != oldDelegate.pieces ||
        underline != oldDelegate.underline ||
        light != oldDelegate.light ||
        hasRing != oldDelegate.hasRing;
  }
}
