import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/title/even_lines.dart';
import 'package:terminasks/ui/shared/title/title_pieces.dart';
import 'package:terminasks/ui/shared/title/title_wrap.dart';

/// What a title that goes on ends in.
const String titleEllipsis = '…';

// In pixels. What fits exactly may come a hair wider.
const double _slack = 0.001;

// How many lines from the end are broken again, and the fewest pieces they
// need.
const int _rebrokenLines = 4;
const int _fewestPieces = 4;

/// The lines of a title, and whether it goes on after the last one, which then
/// ends in [titleEllipsis].
typedef TitleLines = ({List<String> lines, bool isCut});

/// The lines of the title [text], broken as today's app breaks them: a short
/// word is not left alone on the last one, unless [wrap] does not even the end.
///
/// The [edges] are where each character of [text] starts, in pixels, with
/// everything on one line, plus where the last one ends. Each line is at most
/// [width] wide. A word that is wider goes on in the next line with
/// [TitleWrap.splitsWords]; without it, the word has a line of its own, whole.
///
/// The letters are [letterSize] high, on a screen with [pixelRatio] pixels in
/// each one of the app: when two ways of breaking the title are as good, the
/// rounding decides.
///
/// With [TitleWrap.maxLines], a title that goes on ends in [titleEllipsis],
/// which is [ellipsis] wide. With [TitleWrap.fillsLine], there is one line only,
/// which takes as many letters as fit before that ellipsis, and none of the
/// rules above.
TitleLines titleLines(
  String text, {
  required List<double> edges,
  required double width,
  required double ellipsis,
  required double letterSize,
  required double pixelRatio,
  TitleWrap wrap = const TitleWrap(),
}) {
  final letters = text.characters.toList();
  String written(int start, int end) => letters.sublist(start, end).join();
  final room = _Room(edges, width);
  if (wrap.fillsLine) {
    return _filledLine(letters, room, ellipsis);
  }
  final pieces = titlePieces(letters);
  if (pieces.isEmpty) {
    return const (lines: [''], isCut: false);
  }
  final all = room.fill(pieces, splitsWords: wrap.splitsWords);
  final kept = all.take(wrap.maxLines ?? all.length).toList();
  // For the last word to be short, the title ends where the lines do.
  final end = kept.last.last.end;
  final seen = pieces.takeWhile((piece) => piece.start < end);
  final again = wrap.evensEnd && seen.every((piece) => room.fits([piece]))
      ? room.linesToEven(kept)
      : 0;
  final lines = [
    ...kept.take(kept.length - again),
    if (again > 0)
      ...evenLines(
        kept.sublist(kept.length - again),
        edges: edges,
        width: width,
        letterSize: letterSize,
        pixelRatio: pixelRatio,
      ),
  ];

  final start = lines.last.first.start;
  final isCut = kept.length < all.length;
  final cut = isCut ? room.lastFit(start, end, spare: ellipsis) : end;
  return (
    lines: [
      for (final line in lines.take(lines.length - 1))
        written(line.first.start, line.last.end),
      written(start, cut) + (isCut ? titleEllipsis : ''),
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

  /// How many of the last [lines] are broken again: none, unless the title ends
  /// in a short piece alone and there are enough pieces to choose from.
  int linesToEven(List<List<TitlePiece>> lines) {
    if (lines.length == 1 || !_isShortAlone(lines.last)) {
      return 0;
    }
    final again = min(lines.length, _rebrokenLines);
    final pieces = lines
        .skip(lines.length - again)
        .fold(0, (count, line) => count + line.length);
    return pieces < _fewestPieces ? 0 : again;
  }

  bool _isShortAlone(List<TitlePiece> line) {
    return line.length == 1 && widthOf(line) < width / 3 - _slack;
  }
}
