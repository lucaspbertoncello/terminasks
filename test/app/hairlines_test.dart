import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

import '../support/cursor/drawn_cursor.dart';
import '../support/pixels/capture_pixels.dart';
import '../support/pixels/compare_colors.dart';
import '../support/pixels/with_shadows.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_board.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_shell.dart';

const double _pixelRatio = 1.25;

// Of the 255 of each channel: the ring is a color over another one.
const int _ringSlack = 2;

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

    testWidgets('at 125% the border of the form is one clean pixel, in '
        '${tone.code}', (tester) async {
      await withShadows(
        () => pumpBoard(tester, 'formNew', tone: tone, pixelRatio: _pixelRatio),
      );

      _expectCleanBorder(
        await capturePixels(tester),
        tester.getRect(formBox),
        colors: (
          outside: isNot(anyOf(colors.line2, colors.bg1)),
          border: colors.line2,
          inside: colors.bg1,
        ),
      );
    }, variant: onWindows);

    testWidgets('at 125% the border of the cursor is one clean pixel, in '
        '${tone.code}', (tester) async {
      await pumpBoard(tester, 'cursor', tone: tone, pixelRatio: _pixelRatio);

      final ring = Color.alphaBlend(
        TerminalTints(colors, tone).cursorRing,
        colors.bg,
      );
      _expectCleanBorder(
        await capturePixels(tester),
        drawnCursor(tester)!.border,
        colors: (
          outside: predicate<Color>(
            (found) => isCloseColor(found, ring, _ringSlack),
            'is close to ${colorCode(ring)}',
          ),
          border: colors.accent,
          inside: colors.bg,
        ),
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

/// The rows of [column] that have exactly [color].
List<int> _rowsOf(Color color, List<Color> column) {
  return [
    for (final (row, found) in column.indexed)
      if (found == color) row,
  ];
}

/// What is outside of a border, the border and what is inside: colors, or what
/// says of one whether it is right.
typedef _BorderColors = ({Object outside, Object border, Object inside});

/// Expects the border of [box] to be one pixel at its four sides, in the middle
/// of each one.
void _expectCleanBorder(
  ScreenPixels pixels,
  Rect box, {
  required _BorderColors colors,
}) {
  final Offset(:dx, :dy) = box.center * _pixelRatio;
  _expectCleanSides(pixels, box, y: dy.round(), colors: colors);
  _expectCleanEnds(
    pixels.column(dx.round()),
    (from: box.top, to: box.bottom),
    colors: colors,
    reason: 'top and bottom of $box',
  );
}

/// Expects the border of [box] to be one pixel at the left and at the right, in
/// the row [y].
void _expectCleanSides(
  ScreenPixels pixels,
  Rect box, {
  required int y,
  required _BorderColors colors,
}) {
  _expectCleanEnds(
    [for (var x = 0; x < pixels.width; x++) pixels.at(x, y)],
    (from: box.left, to: box.right),
    colors: colors,
    reason: 'left and right of $box',
  );
}

/// Expects one pixel of border at each end of [box] in [line], a row or a
/// column of the screen.
void _expectCleanEnds(
  List<Color> line,
  ({double from, double to}) box, {
  required _BorderColors colors,
  required String reason,
}) {
  final first = (box.from * _pixelRatio).round();
  final end = (box.to * _pixelRatio).round();
  final (:outside, :border, :inside) = colors;
  expect(line.sublist(first - 1, first + 2), [
    outside,
    border,
    inside,
  ], reason: reason);
  expect(line.sublist(end - 2, end + 1), [
    inside,
    border,
    outside,
  ], reason: reason);
}
