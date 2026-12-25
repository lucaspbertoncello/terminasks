/// The 6,400 characters that a mark may be: with them in a note, no address of
/// it can be put away.
final String allMarks = String.fromCharCodes([
  for (var code = 0xE000; code <= 0xF8FF; code++) code,
]);
