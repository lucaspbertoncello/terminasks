import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:terminasks/ui/shared/title/render_title.dart';

import '../pixels/capture_pixels.dart';
import 'written_text.dart';

// How far from where the font says the letters may stand, in pixels.
const int _reach = 2;

// Two rows that lose almost the same ink, as under a lone `/`, tell nothing.
const double _clearFall = 0.7;

/// The first row of [photo] without the ink of the letters of the first line of
/// [run], or null when no row is clearly that one.
///
/// It is where the ink falls the most from one row to the next, close to where
/// the font says: the leg of a `g` and the line across a text do not count.
/// Today's app was measured in the same way.
int? lettersBaseline(ScreenPixels photo, WrittenRun run) {
  final place = _firstLineOf(run);
  if (place == null) {
    return null;
  }
  final screen = Rect.fromLTWH(
    0,
    0,
    photo.width.toDouble(),
    photo.height.toDouble(),
  );
  final Rect(:left, :right, :top, :bottom) = _visibleOf(run.box, screen);
  final (:line, :baseline) = place;
  final columns = (
    max(line.left, left).round(),
    min(line.right, right).round(),
  );
  final first = baseline.round() - _reach - 1;
  final last = baseline.round() + _reach;
  if (columns.$2 <= columns.$1 || first < top || last >= bottom) {
    return null;
  }
  final ink = _inkOnRows(photo, columns, first, last);
  final falls = [
    for (var at = 1; at < ink.length; at++)
      (row: first + at, ink: ink[at - 1] - ink[at]),
  ]..sort((one, other) => other.ink.compareTo(one.ink));
  final [greatest, second, ...] = falls;
  final isClear = greatest.ink > 0 && second.ink < greatest.ink * _clearFall;
  return isClear ? greatest.row : null;
}

/// How far the pixels of each row from [first] to [last] are from the color
/// that most of them have.
List<int> _inkOnRows(
  ScreenPixels photo,
  (int, int) columns,
  int first,
  int last,
) {
  final rows = [
    for (var y = first; y <= last; y++)
      [for (var x = columns.$1; x < columns.$2; x++) photo.at(x, y).toARGB32()],
  ];
  final times = <int, int>{};
  for (final color in rows.expand((row) => row)) {
    times.update(color, (count) => count + 1, ifAbsent: () => 1);
  }
  final ground = times.entries
      .reduce((one, other) => other.value > one.value ? other : one)
      .key;
  return [
    for (final row in rows)
      row.fold(0, (sum, color) => sum + _distance(color, ground)),
  ];
}

int _distance(int color, int ground) {
  return [0, 8, 16].fold(0, (sum, channel) {
    return sum + ((color >> channel & 0xFF) - (ground >> channel & 0xFF)).abs();
  });
}

/// Where the first line of [run] is on the screen, and the row on which the
/// font says that its letters stand.
({Rect line, double baseline})? _firstLineOf(WrittenRun run) {
  final WrittenRun(:box, :start, :text, :style) = run;
  final selection = TextSelection(
    baseOffset: start,
    extentOffset: start + text.length,
  );
  final letters = switch (box) {
    RenderParagraph() => box.getBoxesForSelection(selection),
    RenderEditable() => box.getBoxesForSelection(selection),
    _ => const <TextBox>[],
  };
  final first = letters
      .map((box) => box.toRect())
      .where((rect) => rect.width > 0)
      .firstOrNull;
  final (line, baseline) = switch (first) {
    // A title writes its lines from the top of its box.
    null when box is RenderTitle => (
      Offset.zero & box.size,
      _baselineOf(style),
    ),
    null => (null, 0.0),
    // The boxes are as high as the letters, not as the line.
    _ => (
      first,
      first.top + _baselineOf(style.copyWith(height: kTextHeightNone)),
    ),
  };
  if (line == null) {
    return null;
  }
  final toScreen = box.getTransformTo(null);
  return (
    line: MatrixUtils.transformRect(toScreen, line),
    baseline: MatrixUtils.transformPoint(toScreen, Offset(0, baseline)).dy,
  );
}

double _baselineOf(TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: 'x', style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  final baseline = painter.computeDistanceToActualBaseline(
    TextBaseline.alphabetic,
  );
  painter.dispose();
  return baseline;
}

/// The part of [screen] that nothing around [box] hides.
Rect _visibleOf(RenderBox box, Rect screen) {
  var visible = screen;
  RenderObject child = box;
  for (var at = box.parent; at != null; at = at.parent) {
    final clip = at.describeApproximatePaintClip(child);
    if (clip != null) {
      final onScreen = MatrixUtils.transformRect(at.getTransformTo(null), clip);
      visible = visible.intersect(onScreen);
    }
    child = at;
  }
  return visible;
}
