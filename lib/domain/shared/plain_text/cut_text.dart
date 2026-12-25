/// At most [length] units of [text], never half of a character that takes two.
/// Nothing when [length] is zero or less.
String cutText(String text, int length) {
  if (length >= text.length) {
    return text;
  }
  if (length <= 0) {
    return '';
  }
  // The first half of a pair, whose second one would be left out.
  final isInHalf =
      _isBetween(text.codeUnitAt(length - 1), 0xD800, 0xDBFF) &&
      _isBetween(text.codeUnitAt(length), 0xDC00, 0xDFFF);
  return text.substring(0, isInHalf ? length - 1 : length);
}

bool _isBetween(int unit, int first, int last) => unit >= first && unit <= last;
