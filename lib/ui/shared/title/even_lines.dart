import 'dart:typed_data';

import 'package:terminasks/ui/shared/title/title_pieces.dart';

// What it costs to break a title before its last piece, which stays alone, and
// how many times that costs again for the line it is on.
const double _alone = 10000;
const int _aloneOnLine = 4;

// How many times its width and the size of the letters a line costs.
const int _line = 4;

/// The [lines] of the end of a title broken again, as many as they are, so that
/// they are even and the last piece is not alone.
///
/// It is the sum that Chrome does for `text-wrap: pretty`, step by step. Two
/// ways of breaking a title often leave the same room, and there what decides
/// is how Chrome rounds: where a letter starts, to a 64th of a pixel of the
/// screen, and what each way costs, to 32 bits.
///
/// The [edges] are where each character of the title starts, in pixels, with
/// everything on one line, plus where the last one ends. The letters are
/// [letterSize] high, each line is at most [width] wide and the screen has
/// [pixelRatio] pixels in each one of the app. Every piece fits on a line.
List<List<TitlePiece>> evenLines(
  List<List<TitlePiece>> lines, {
  required List<double> edges,
  required double width,
  required double letterSize,
  required double pixelRatio,
}) {
  final pieces = [for (final line in lines) ...line];
  final screenEdges = _screenEdges(
    edges,
    letterSize: letterSize,
    pixelRatio: pixelRatio,
  );
  final starts = _Costs(
    [
      for (final (:start, :end) in pieces)
        (start: screenEdges[start], end: screenEdges[end]),
    ],
    width: (width * pixelRatio * 64).floor() / 64,
    letterSize: letterSize * pixelRatio,
    pixelRatio: pixelRatio,
  ).starts;
  final broken = <List<TitlePiece>>[];
  for (var end = pieces.length; end > 0; end = starts[end]) {
    broken.insert(0, pieces.sublist(starts[end], end));
  }
  return broken.length == lines.length ? broken : lines;
}

/// What each way of putting pieces on lines costs, in pixels of the screen.
final class _Costs {
  const _Costs(
    this.pieces, {
    required this.width,
    required this.letterSize,
    required this.pixelRatio,
  });

  final List<({double start, double end})> pieces;
  final double width;
  final double letterSize;
  final double pixelRatio;

  /// For each number of pieces from the first, the piece that starts the last
  /// line of the way of breaking them that costs the least.
  List<int> get starts {
    final line = _line * _in32Bits(_in32Bits(width * letterSize) / pixelRatio);
    final costs = [0.0];
    final starts = [0];
    for (var end = 1; end <= pieces.length; end++) {
      final (:cost, :start) = _cheapest(costs, end);
      final alone = end == pieces.length - 1 ? _alone * pixelRatio : 0;
      costs.add(_in32Bits(_in32Bits(cost + alone) + line));
      starts.add(start);
    }
    return starts;
  }

  /// The cheapest line that ends before the piece [end], added to what comes
  /// before it. Of two that cost the same, the shortest.
  ({double cost, int start}) _cheapest(List<double> costs, int end) {
    var best = (cost: double.infinity, start: 0);
    for (var start = 0; start < end; start++) {
      final taken = pieces[end - 1].end - pieces[start].start;
      // A browser lets a line go over by a 64th.
      final left = width + 1 / 64 - taken;
      if (left < 0) {
        continue;
      }
      final cost = _in32Bits(
        costs[start] + (end == pieces.length ? _lastLine(start) : _waste(left)),
      );
      if (cost <= best.cost) {
        best = (cost: cost, start: start);
      }
    }
    return best;
  }

  /// What the last line costs when it starts at the piece [start]: nothing,
  /// unless that piece is alone.
  double _lastLine(int start) {
    return start == pieces.length - 1 ? _aloneOnLine * _alone * pixelRatio : 0;
  }

  /// What it costs to leave the room [left] at the end of a line.
  double _waste(double left) => _in32Bits(_in32Bits(left * left) / pixelRatio);
}

/// The [edges] in pixels of the screen, as Chrome counts them: how wide each
/// letter is in 65536ths, rounded down, and where it starts in 64ths, rounded
/// up.
List<double> _screenEdges(
  List<double> edges, {
  required double letterSize,
  required double pixelRatio,
}) {
  final starts = [0.0];
  var sum = 0;
  for (var letter = 1; letter < edges.length; letter++) {
    final width = _asInFont(edges[letter] - edges[letter - 1], letterSize);
    sum += (_in32Bits(width * pixelRatio) * 65536).floor();
    starts.add((sum / 1024).ceil() / 64);
  }
  return starts;
}

/// The [width] of a letter as its font has it, in thousandths or in 2048ths of
/// its [size]: each system measures it a hair wider or narrower.
double _asInFont(double width, double size) {
  double nearest(int parts) => (width / size * parts).round() / parts * size;

  final (thousandths, others) = (nearest(1000), nearest(2048));
  return (width - thousandths).abs() <= (width - others).abs()
      ? thousandths
      : others;
}

/// The [value] as a number of 32 bits.
double _in32Bits(double value) => (Float32List(1)..[0] = value)[0];
