import 'dart:math';

import 'package:flutter/widgets.dart';

// In pixels. What fits exactly may come a hair wider.
const double _slack = 0.001;

// How many lines from the end are broken again, and the fewest pieces they need.
const int _rebrokenLines = 4;
const int _fewestPieces = 4;

// In square pixels. The real width of a letter is never exact, and two ways of
// breaking a title that leave the same waste would differ by a hair.
const double _wasteSlack = 0.5;

// In square pixels: more than any title leaves, and so the last way to choose.
const double _shortEndWaste = 1e12;

const String _space = ' ';
const String _ellipsis = '…';
const String _longDash = '—';
const Set<String> _breakAfter = {'-', '?', _ellipsis, '–'};
final RegExp _wordOrDash = RegExp(r'^[\p{L}\p{N}\-–—]', unicode: true);

/// The characters of a title from [start] up to [end].
typedef _Piece = ({int start, int end});

/// The lines of the title [text], broken as today's app breaks them: a short
/// word is not left alone on the last one.
///
/// The [edges] are where each character of [text] starts, in pixels, with
/// everything on one line, plus where the last one ends. Each line is at most
/// [width] wide. A word that is wider goes on in the next line with
/// [splitsWords]; without it, the word has a line of its own, whole.
///
/// With [maxLines], a title that goes on ends in `…`, which is [ellipsis] wide.
List<String> titleLines(
  String text, {
  required List<double> edges,
  required double width,
  required double ellipsis,
  required bool splitsWords,
  int? maxLines,
}) {
  final letters = text.characters.toList();
  final pieces = _piecesOf(letters);
  if (pieces.isEmpty) {
    return const [''];
  }
  final room = _Room(edges, width);
  final all = room.fill(pieces, splitsWords: splitsWords);
  final kept = all.take(maxLines ?? all.length).toList();
  // For the last word to be short, the title ends where the lines do.
  final end = kept.last.last.end;
  final seen = pieces.takeWhile((piece) => piece.start < end);
  final lines = seen.every((piece) => room.fits([piece]))
      ? room.withoutShortEnd(kept)
      : kept;

  String written(int start, int end) => letters.sublist(start, end).join();
  final last = lines.last;
  final start = last.first.start;
  return [
    for (final line in lines.take(lines.length - 1))
      written(line.first.start, line.last.end),
    if (kept.length == all.length)
      written(start, end)
    else
      written(start, room.lastFit(start, end, spare: ellipsis)) + _ellipsis,
  ];
}

/// The stretches of [letters] that no line divides, without the spaces.
List<_Piece> _piecesOf(List<String> letters) {
  final pieces = <_Piece>[];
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
  if (at == 0) {
    return false;
  }
  final (before, after) = (letters[at - 1], letters[at]);
  return before == _longDash ||
      after == _longDash ||
      _breakAfter.contains(before) && _wordOrDash.hasMatch(after);
}

/// The room that a title has: how wide its characters and its lines are.
final class _Room {
  const _Room(this.edges, this.width);

  final List<double> edges;
  final double width;

  double widthOf(List<_Piece> line) {
    return edges[line.last.end] - edges[line.first.start];
  }

  bool fits(List<_Piece> line) => widthOf(line) <= width + _slack;

  /// Where the most characters from [start] that fit end, at most in [end],
  /// when [spare] pixels of the line are for something else.
  int lastFit(int start, int end, {double spare = 0}) {
    final limit = edges[start] + width - spare + _slack;
    var last = end;
    while (last > start && edges[last] > limit) {
      last--;
    }
    return last;
  }

  /// Puts on each line as many of [pieces] as fit.
  List<List<_Piece>> fill(List<_Piece> pieces, {required bool splitsWords}) {
    final lines = <List<_Piece>>[];
    var line = <_Piece>[];
    for (final piece in pieces) {
      if (line.isEmpty || fits([...line, piece])) {
        line.add(piece);
      } else {
        lines.add(line);
        line = [piece];
      }
      while (splitsWords && !fits(line)) {
        final (:start, :end) = line.single;
        // A letter that is wider than the line has one of its own.
        final cut = max(start + 1, lastFit(start, end));
        if (cut == end) {
          break;
        }
        lines.add([(start: start, end: cut)]);
        line = [(start: cut, end: end)];
      }
    }
    return [...lines, line];
  }

  /// The same number of [lines], with the last ones broken again when the title
  /// ends in a short piece alone. That piece only stays alone when nothing
  /// avoids it.
  List<List<_Piece>> withoutShortEnd(List<List<_Piece>> lines) {
    if (lines.length == 1 || !_isShortAlone(lines.last)) {
      return lines;
    }
    final kept = max(0, lines.length - _rebrokenLines);
    final pieces = [for (final line in lines.skip(kept)) ...line];
    if (pieces.length < _fewestPieces) {
      return lines;
    }
    final best = _mostEven(pieces, lines.length - kept);
    return best == null ? lines : [...lines.take(kept), ...best.lines];
  }

  bool _isShortAlone(List<_Piece> line) {
    return line.length == 1 && widthOf(line) < width / 3 - _slack;
  }

  /// The way of putting [pieces] on [count] lines that leaves the least [waste]:
  /// the sum of the squares of what is left on each line but the last, which
  /// only counts when a short piece is alone on it. Of two that leave the same,
  /// the one that breaks earlier, as today. Null when they do not fit.
  ({double waste, List<List<_Piece>> lines})? _mostEven(
    List<_Piece> pieces,
    int count,
  ) {
    if (count == 1) {
      final waste = _isShortAlone(pieces) ? _shortEndWaste : 0.0;
      return fits(pieces) ? (waste: waste, lines: [pieces]) : null;
    }
    ({double waste, List<List<_Piece>> lines})? best;
    for (var taken = 1; taken <= pieces.length - count + 1; taken++) {
      final line = pieces.sublist(0, taken);
      if (!fits(line)) {
        break;
      }
      final rest = _mostEven(pieces.sublist(taken), count - 1);
      if (rest == null) {
        continue;
      }
      final left = width - widthOf(line);
      final waste = left * left + rest.waste;
      if (best == null || waste < best.waste - _wasteSlack) {
        best = (waste: waste, lines: [line, ...rest.lines]);
      }
    }
    return best;
  }
}
