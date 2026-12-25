/// What a line of a note is, told by the mark that it begins with.
enum NoteLineKind {
  /// A line with no mark.
  text,

  /// A heading, marked with `$`.
  topic,

  /// An item of a list, marked with `-`.
  item,

  /// An open box, marked with `[ ]`.
  box,

  /// A done box, marked with `[x]`.
  done,

  /// A comment, marked with `#` or `//`.
  aside,
}
