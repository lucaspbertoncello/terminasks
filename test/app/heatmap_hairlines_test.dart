import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../support/heatmap/cell_edges.dart';
import '../support/heatmap/shown_heatmap.dart';
import '../support/pixels/capture_pixels.dart';
import '../support/pixels/rows_of.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/heatmap_steps.dart';
import '../support/pump/pump_heatmap_tools.dart';

const double _pixelRatio = 1.25;

void main() {
  for (final tone in Tone.values) {
    final colors = clayPalette(tone);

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
    expect(rowsOf(ink, line), [first, last]);
  }
}
