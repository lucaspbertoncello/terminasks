import 'dart:ui';

/// The box around all the [pieces] of an area, which is where it is drawn. It
/// is empty when the area has none.
Rect boundsOf(List<Rect> pieces) {
  return pieces.isEmpty
      ? Rect.zero
      : pieces.reduce((all, piece) => all.expandToInclude(piece));
}

/// Whether [local], from the corner of the box of an area, is on one of its
/// [pieces].
bool isOnPieces(List<Rect> pieces, Offset local) {
  final at = local + boundsOf(pieces).topLeft;
  return pieces.any((piece) => piece.contains(at));
}
