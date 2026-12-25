/// A way to go from the card, or from the block of the agenda, that is selected.
enum CursorMove {
  /// To the one above.
  up,

  /// To the one below.
  down,

  /// To the column, or to the day, at the left.
  left,

  /// To the column, or to the day, at the right.
  right,

  /// To the first one of the column, or of the day.
  first,

  /// To the last one of the column, or of the day.
  last,
}
