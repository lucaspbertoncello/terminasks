/// A text after a change, and where the caret goes.
typedef NoteEdit = ({String text, int caret});

/// Where the line of [caret] starts and ends in [text], its break left out.
({int start, int end}) lineAround(String text, int caret) {
  // A search from before the start is a range error.
  final start = caret == 0 ? 0 : text.lastIndexOf('\n', caret - 1) + 1;
  final lineBreak = text.indexOf('\n', caret);
  return (start: start, end: lineBreak < 0 ? text.length : lineBreak);
}
