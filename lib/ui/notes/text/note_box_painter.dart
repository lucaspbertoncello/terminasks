import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/text_areas/area_pieces.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';

/// Draws the ground of a box under its letters: a piece for each line, with
/// corners only where the first one starts and where the last one ends.
class NoteBoxPainter extends CustomPainter {
  /// Creates the ground on [pieces].
  NoteBoxPainter({required this.pieces, required this.ground})
    : super(repaint: pieces);

  /// Where the box is, from the corner of the text.
  final ValueListenable<List<Rect>> pieces;

  /// The color of it now.
  final Color ground;

  @override
  void paint(Canvas canvas, Size size) {
    const round = Radius.circular(TerminalCorners.block);
    final all = pieces.value;
    final corner = boundsOf(all).topLeft;
    for (final (index, piece) in all.indexed) {
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          piece.shift(-corner),
          topLeft: index == 0 ? round : Radius.zero,
          bottomLeft: index == 0 ? round : Radius.zero,
          topRight: index == all.length - 1 ? round : Radius.zero,
          bottomRight: index == all.length - 1 ? round : Radius.zero,
        ),
        Paint()..color = ground,
      );
    }
  }

  @override
  bool shouldRepaint(NoteBoxPainter oldDelegate) {
    return pieces != oldDelegate.pieces || ground != oldDelegate.ground;
  }
}
