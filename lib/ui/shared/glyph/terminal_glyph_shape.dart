/// The glyphs that the font of the app does not have, or that it draws in
/// another way.
enum TerminalGlyphShape {
  /// A triangle that points down: there is a list below.
  expand,

  /// The same, as high as the text of the app: the one of a field of a form.
  expandBody,

  /// A check mark.
  check,

  /// An arrow to the right: this goes on.
  forward,

  /// A cross: this closes.
  close,

  /// An arrow that turns: this repeats itself.
  loop,

  /// A folder.
  folder,

  /// A sheet with its corner folded: a note.
  note,

  /// A check drawn by hand: what was done, on a day that is over.
  doneMark,

  /// A clock drawn by hand: what is still owed, on a day that is over.
  lateClock,

  /// A dash drawn by hand: what was skipped, on a day that is over.
  skippedDash,

  /// A full triangle that points to the left: the month before.
  previous,

  /// A full triangle that points to the right: the month after.
  next,
}
