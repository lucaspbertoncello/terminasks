import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../support/heatmap/cell_edges.dart';
import '../support/heatmap/shown_heatmap.dart';
import '../support/pixels/capture_pixels.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/heatmap_steps.dart';
import '../support/pump/pump_board.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_heatmap_tools.dart';
import '../support/pump/pump_shell.dart';

const double _pixelRatio = 1.25;

void main() {
  for (final tone in Tone.values) {
    final colors = clayPalette(tone);

    testWidgets('at 125% each line is one clean pixel, in ${tone.code}', (
      tester,
    ) async {
      await pumpShell(tester, tone: tone, pixelRatio: _pixelRatio);

      final pixels = await capturePixels(tester);

      expect((pixels.width, pixels.height), (1920, 1080));
      final column = pixels.column(5);
      expect(column.toSet(), {colors.bg1, colors.line, colors.bg});
      expect(_rowsOf(colors.line, column), [50, 1037]);
      expect(column[49], colors.bg1);
      expect(column[51], colors.bg);
      expect(column[1036], colors.bg);
      expect(column[1038], colors.bg1);
    });

    testWidgets('at 125% the borders of the columns and of the cards are one '
        'clean pixel, in ${tone.code}', (tester) async {
      await pumpBoard(tester, 'board', tone: tone, pixelRatio: _pixelRatio);

      final pixels = await capturePixels(tester);

      for (final (column, card) in [
        ('late', 'books'),
        ('todo', 'essay'),
        ('doing', 'letter'),
        ('done', 'run'),
      ]) {
        final cardBox = tester.getRect(cardPart(card));
        final y = (cardBox.center.dy * _pixelRatio).round();
        _expectCleanSides(
          pixels,
          tester.getRect(find.byKey(ValueKey('column:$column'))),
          y: y,
          colors: (outside: colors.bg, border: colors.line2, inside: colors.bg),
        );
        _expectCleanSides(
          pixels,
          cardBox,
          y: y,
          colors: (outside: colors.bg, border: colors.line, inside: colors.bg2),
        );
      }
    }, variant: onWindows);

    testWidgets('at 125% the lines of the heatmap are one clean pixel, in '
        '${tone.code}', (tester) async {
      await pumpHeatmapState(
        tester,
        'heatmap',
        tone: tone,
        pixelRatio: _pixelRatio,
      );

      final pixels = await capturePixels(tester);

      for (final part in ['tools', 'map']) {
        final box = tester.getRect(toolsPart(part));
        final foot = (box.bottom * _pixelRatio).round();
        // Beside the names of the weekdays, where nothing else is.
        final column = pixels.column((box.left * _pixelRatio).round() + 5);
        expect(column.sublist(foot - 3, foot + 2), [
          colors.bg,
          colors.bg,
          colors.line,
          colors.bg,
          colors.bg,
        ], reason: part);
      }
      final toCome = physicalCellOf(
        tester,
        Day(2026, 12, 30),
        pixelRatio: _pixelRatio,
      );
      for (final side in edgesOf(pixels, toCome)) {
        expect(side, (colors.line, colors.bg));
      }
      _expectCleanBrackets(
        pixels,
        physicalCellOf(tester, Day(2026, 12, 24), pixelRatio: _pixelRatio),
        ink: colors.fg,
        ground: colors.bg,
      );
    }, variant: onWindows);

    testWidgets('at 125% the mode block has clean edges, in ${tone.code}', (
      tester,
    ) async {
      await pumpShell(tester, tone: tone, pixelRatio: _pixelRatio);

      final column = (await capturePixels(tester)).column(24);

      // Under the line of the status bar: the mark of the app is above it, in
      // the same color.
      final bar = column.sublist(1038);
      expect(bar.toSet(), {colors.bg1, colors.accent});
      final block = _rowsOf(colors.accent, bar);
      expect(block, hasLength(25));
      expect(block.last - block.first, 24);
    });
  }
}

/// Expects the brackets around [cell] to have one pixel of [ink] at each side,
/// above and below. Between two cells, where they are looked at, there is
/// nothing else but the [ground].
void _expectCleanBrackets(
  ScreenPixels pixels,
  PhysicalCell cell, {
  required Color ink,
  required Color ground,
}) {
  final (:left, :top, :right, :bottom) = cell;
  final row = [
    for (var x = left - 8; x < right + 8; x++) pixels.at(x, top - 2),
  ];
  final column = pixels.column(left - 2).sublist(top - 6, bottom + 6);
  final (width, height) = (right - left, bottom - top);
  for (final (line, first, last) in [
    (row, 2, width + 13),
    (column, 2, height + 9),
  ]) {
    expect(line.toSet(), {ink, ground});
    expect(_rowsOf(ink, line), [first, last]);
  }
}

/// The rows of [column] that have exactly [color].
List<int> _rowsOf(Color color, List<Color> column) {
  return [
    for (final (row, found) in column.indexed)
      if (found == color) row,
  ];
}

/// Expects the border of [box] to be one pixel at each side, in the row [y],
/// between what is outside and what is inside.
void _expectCleanSides(
  ScreenPixels pixels,
  Rect box, {
  required int y,
  required ({Color outside, Color border, Color inside}) colors,
}) {
  final left = (box.left * _pixelRatio).round();
  final right = (box.right * _pixelRatio).round();
  final (:outside, :border, :inside) = colors;
  expect(
    [for (var x = left - 1; x <= left + 1; x++) pixels.at(x, y)],
    [outside, border, inside],
    reason: 'left of $box',
  );
  expect(
    [for (var x = right - 2; x <= right; x++) pixels.at(x, y)],
    [inside, border, outside],
    reason: 'right of $box',
  );
}
