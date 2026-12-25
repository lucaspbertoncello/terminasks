/// The characters of a title from [start] up to [end].
typedef TitlePiece = ({int start, int end});

const String _space = ' ';
const String _longDash = '—';

// After one of these the line may break, and before the long dash too.
const String _breakAfter = '-?…–$_longDash';

// None of these starts a line, unless a space comes before it.
const String _neverFirst = '!"\'),./:;?]}“”‘’«»…–';

final RegExp _digit = RegExp(r'^\d$');
final RegExp _plainLetterOrDigit = RegExp(r'^[0-9A-Za-z]$');
final RegExp _accentedLetter = RegExp(r'^(?![A-Za-z])\p{L}', unicode: true);

/// The stretches of [letters] that no line divides, without the spaces, as in
/// today's app: a browser has a rule of its own for what comes after `/` and
/// after `-`.
List<TitlePiece> titlePieces(List<String> letters) {
  final pieces = <TitlePiece>[];
  var start = 0;
  for (var at = 0; at <= letters.length; at++) {
    final isSpace = at < letters.length && letters[at] == _space;
    if (at < letters.length && !isSpace && !_mayBreakBefore(letters, at)) {
      continue;
    }
    if (at > start) {
      pieces.add((start: start, end: at));
    }
    start = isSpace ? at + 1 : at;
  }
  return pieces;
}

bool _mayBreakBefore(List<String> letters, int at) {
  if (at == 0 || _neverFirst.contains(letters[at])) {
    return false;
  }
  final (before, after) = (letters[at - 1], letters[at]);
  return switch (before) {
    // `e/ou` and `24/12` are whole, and `café/água` is not.
    '/' => _accentedLetter.hasMatch(after),
    // In `R$-5` it is a minus sign, and in `2026-12` it is not.
    '-' when _digit.hasMatch(after) =>
      at > 1 && _plainLetterOrDigit.hasMatch(letters[at - 2]),
    _ => after == _longDash || _breakAfter.contains(before),
  };
}
