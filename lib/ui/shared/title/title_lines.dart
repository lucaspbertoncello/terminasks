import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/title/title_pieces.dart';

/// What a title that goes on ends in.
const String titleEllipsis = '…';

// In pixels. What fits exactly may come a hair wider.
const double _slack = 0.001;

// How many lines from the end are broken again, and the fewest pieces they
// need.
const int _rebrokenLines = 4;
const int _fewestPieces = 4;

// In square pixels. The real width of a letter is never exact, and two ways of
// breaking a title that leave the same waste would differ by a hair.
const double _wasteSlack = 0.5;

// In square pixels: more than any title leaves, and so the last way to choose.
const double _shortEndWaste = 1e12;

/// The lines of a title, and whether it goes on after the last one, which then
/// ends in [titleEllipsis].
typedef TitleLines = ({List<String> lines, bool isCut});

/// The lines of the title [text], broken as today's app breaks them: a short
/// word is not left alone on the last one.
///
/// The [edges] are where each character of [text] starts, in pixels, with
/// everything on one line, plus where the last one ends. Each line is at most
/// [width] wide. A word that is wider goes on in the next line with
/// [splitsWords]; without it, the word has a line of its own, whole.
///
/// With [maxLines], a title that goes on ends in [titleEllipsis], which is
/// [ellipsis] wide. With [fillsLine], there is one line only, which takes as
/// many letters as fit before that ellipsis, and none of the rules above.
TitleLines titleLines(
  String text, {
  required List<double> edges,
  required double width,
  required double ellipsis,
  required bool splitsWords,
  int? maxLines,
  bool fillsLine = false,
}) {
  final letters = text.characters.toList();
  String written(int start, int end) => letters.sublist(start, end).join();
  final room = _Room(edges, width);
  if (fillsLine) {
    return _filledLine(letters, room, ellipsis);
  }
  final pieces = titlePieces(letters);
  if (pieces.isEmpty) {
    return const (lines: [''], isCut: false);
  }
  final all = room.fill(pieces, splitsWords: splitsWords);
  final kept = all.take(maxLines ?? all.length).toList();
  // For the last word to be short, the title ends where the lines do.
  final end = kept.last.last.end;
  final seen = pieces.takeWhile((piece) => piece.start < end);
  final lines = seen.every((piece) => room.fits([piece]))
      ? room.withoutShortEnd(kept)
      : kept;

  final last = lines.last;
  final start = last.first.start;
  final isCut = kept.length < all.length;
  return (
    lines: [
      for (final line in lines.take(lines.length - 1))
        written(line.first.start, line.last.end),
      if (isCut)
        written(start, room.lastFit(start, end, spare: ellipsis)) +
            titleEllipsis
      else
        written(start, end),
    ],
    isCut: isCut,
  );
}

/// The one line that takes as many of [letters] as fit in [room], ending in
/// the ellipsis, which is [ellipsis] wide, when the title goes on.
TitleLines _filledLine(List<String> letters, _Room room, double ellipsis) {
  final end = letters.length;
  if (room.lastFit(0, end) == end) {
    return (lines: [letters.join()], isCut: false);
  }
  final cut = room.lastFit(0, end, spare: ellipsis);
  final line = letters.sublist(0, cut).join() + titleEllipsis;
  return (lines: [line], isCut: true);
}

/// The room that a title has: how wide its characters and its lines are.
final class _Room {
  const _Room(this.edges, this.width);

  final List<double> edges;
  final double width;

  double widthOf(List<TitlePiece> line) {
    return edges[line.last.end] - edges[line.first.start];
  }

  bool fits(List<TitlePiece> line) => widthOf(line) <= width + _slack;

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
  List<List<TitlePiece>> fill(
    List<TitlePiece> pieces, {
    required bool splitsWords,
  }) {
    final lines = <List<TitlePiece>>[];
    var line = <TitlePiece>[];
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
  List<List<TitlePiece>> withoutShortEnd(List<List<TitlePiece>> lines) {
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

  bool _isShortAlone(List<TitlePiece> line) {
    return line.length == 1 && widthOf(line) < width / 3 - _slack;
  }

  /// The way of putting [pieces] on [count] lines that leaves the least
  /// [waste]: the sum of the squares of what is left on each line but the last,
  /// which only counts when a short piece is alone on it. Of two that leave the
  /// same, the one that breaks earlier: there the rounding of a browser
  /// decides. Null when they do not fit.
  ({double waste, List<List<TitlePiece>> lines})? _mostEven(
    List<TitlePiece> pieces,
    int count,
  ) {
    if (count == 1) {
      final waste = _isShortAlone(pieces) ? _shortEndWaste : 0.0;
      return fits(pieces) ? (waste: waste, lines: [pieces]) : null;
    }
    ({double waste, List<List<TitlePiece>> lines})? best;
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
